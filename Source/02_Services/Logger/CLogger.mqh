//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : CLogger.mqh                                                  |
//| Module   : 02_Services/Logger                                           |
//| Task     : 107 - Logger (Async Queue Logger)                            |
//| Purpose  : Implementasi ILogger -- Async Queue Logger (LOGGING_SPEC.md  |
//|            Section 18): seluruh Log() method HANYA meng-enqueue ke Ring |
//|            Buffer in-memory (operasi murah, aman dipanggil dari OnTick),|
//|            sedangkan Flush() (WAJIB dipanggil di luar OnTick/OnTimer    |
//|            frekuensi tinggi -- mis. via Scheduler Service Task 2xx)     |
//|            yang melakukan File I/O sesungguhnya ke Logs/<Category>/     |
//|            <YYYYMMDD>.log (Daily Rotation, LoggerConstants.mqh).        |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| Depends On (Spec) :                                                     |
//|     LOGGING_SPEC.md v1.2  Section 4  (LOG CATEGORY)                     |
//|     LOGGING_SPEC.md v1.2  Section 5  (LOG LEVEL)                        |
//|     LOGGING_SPEC.md v1.2  Section 6  (LOG MESSAGE FORMAT)                |
//|     LOGGING_SPEC.md v1.2  Section 14 (LOG STORAGE)                      |
//|     LOGGING_SPEC.md v1.2  Section 15 (LOG ROTATION)                     |
//|     LOGGING_SPEC.md v1.2  Section 18 (LOG PERFORMANCE)                  |
//|     LOGGING_SPEC.md v1.2  Section 21 (LOG RULES, terutama Rule 4 & 8)   |
//|     CONFIGURATION_SPEC.md Section 11 (DEVELOPER MODE - gerbang tunggal) |
//|                                                                         |
//| Depends On (Code) :                                                     |
//|     Source/00_Foundation/Common/TA_Namespace.mqh    (Task 102)          |
//|     Source/00_Foundation/Types/TA_GlobalEnum.mqh     (Task 103)         |
//|     Source/00_Foundation/Error/TA_ErrorContract.mqh  (Task 106)         |
//|     ILogger.mqh / LoggerTypes.mqh / LoggerConfiguration.mqh /           |
//|     LoggerConstants.mqh (Task 107)                                      |
//|                                                                         |
//| Catatan Cakupan -- "ASYNC" PADA RUNTIME MQL5 :                          |
//|     MQL5 (EA/Indicator) berjalan single-thread kooperatif per Chart --  |
//|     TIDAK ada Thread OS terpisah untuk Flush() sungguhan berjalan       |
//|     paralel. "Async Queue" pada Task 107 berarti PENUNDAAN (deferred    |
//|     write), BUKAN konkurensi: Log() mencatat ke memory secara instan    |
//|     (< 1 ms, Section 18), lalu Flush() -- dipanggil terpisah, tidak     |
//|     sinkron dengan Log() -- yang melakukan File I/O sesungguhnya.       |
//|     Tanggung jawab MEMANGGIL Flush() secara berkala (mis. tiap 1 Detik  |
//|     via Scheduler Service, Task 2xx) BUKAN milik CLogger sendiri --     |
//|     CLogger tidak boleh men-schedule dirinya sendiri (Scheduler belum   |
//|     ada saat Task 107, dan akan melanggar D13/Service Container Access  |
//|     Rule 3 bila Logger memanggil Service lain yang lebih tinggi         |
//|     Startup Order-nya saat inisialisasi -- SERVICE_CONTAINER_SPEC       |
//|     Section 15). Pemanggilan Flush() berkala didelegasikan ke Bootstrap |
//|     /Application Layer (Task 112/301 lanjutan).                        |
//|                                                                         |
//| Catatan Cakupan -- FILE I/O TARGET :                                    |
//|     FileOpen() TANPA flag FILE_COMMON -> menulis ke                     |
//|     <Data Folder Terminal>/MQL5/Files/Logs/... (per Terminal/Account),  |
//|     BUKAN Common/Files (lintas-Terminal). Lih. Catatan Cakupan          |
//|     LoggerConstants.mqh Section 3 untuk alasan.                         |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_LOGGER_CLOGGER_MQH
#define TA_LOGGER_CLOGGER_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"
#include "../../00_Foundation/Types/TA_GlobalEnum.mqh"
#include "../../00_Foundation/Error/TA_ErrorContract.mqh"
#include "ILogger.mqh"
#include "LoggerTypes.mqh"
#include "LoggerConfiguration.mqh"
#include "LoggerConstants.mqh"

class CLogger : public CBaseObject, public ILogger
{
private:
   bool           m_ready;
   SLoggerConfig  m_config;
   int            m_capacity;

   SLogEntry      m_queue[];     // Ring Buffer, ArrayResize sesuai m_config.queue_capacity saat Init().
   int            m_head;        // Index slot kosong berikutnya untuk ditulis (push).
   int            m_tail;        // Index Entry tertua yang belum di-Flush (pop).
   int            m_count;       // Jumlah Entry aktif dalam Ring Buffer saat ini.

   ulong          m_dropped_count;
   ulong          m_next_log_id;
   string         m_session_id;

   //+------------------------------------------------------------------+
   //| NextLogId() : counter internal sederhana, cukup unik dalam satu   |
   //| sesi Framework (BUKAN diklaim unik lintas-sesi/lintas-Terminal).  |
   //+------------------------------------------------------------------+
   ulong NextLogId()
   {
      return m_next_log_id++;
   }

   //+------------------------------------------------------------------+
   //| BuildSessionId() : lih. LoggerConstants.mqh Section 6.             |
   //+------------------------------------------------------------------+
   string BuildSessionId() const
   {
      return TA_LOGGER_SESSION_ID_PREFIX + (string)(long)TimeCurrent() + "-" + (string)ChartID();
   }

   //+------------------------------------------------------------------+
   //| ShouldDiscard() : SATU titik kontrol Dev Mode (CONFIGURATION_SPEC  |
   //| Section 11) + Min Level filter -- Module pemanggil TIDAK perlu     |
   //| memeriksa Dev Mode sendiri sebelum memanggil Logger.               |
   //+------------------------------------------------------------------+
   bool ShouldDiscard(const ENUM_TA_LOG_LEVEL level) const
   {
      if(!m_config.dev_mode && (level == TA_LOG_LEVEL_TRACE || level == TA_LOG_LEVEL_DEBUG))
         return true;
      if((int)level < (int)m_config.min_level)
         return true;
      return false;
   }

   //+------------------------------------------------------------------+
   //| SanitizeMessage() : Rule 4 (LOGGING_SPEC Section 21) -- dilarang   |
   //| mencatat Password/Data Sensitif. Ini LAPISAN PERTAHANAN TAMBAHAN   |
   //| (best-effort, mendeteksi pola "key=value" umum), BUKAN pengganti   |
   //| disiplin pemanggil untuk tidak mengirim data sensitif ke Logger.   |
   //+------------------------------------------------------------------+
   string SanitizeMessage(const string message) const
   {
      string sensitive_keys[4] = {"password=", "pwd=", "secret=", "apikey="};
      string result = message;

      for(int k = 0; k < 4; k++)
      {
         string lower = result;
         StringToLower(lower);
         int key_len = StringLen(sensitive_keys[k]);
         int pos = StringFind(lower, sensitive_keys[k]);

         while(pos >= 0)
         {
            int value_start = pos + key_len;
            int value_end   = value_start;
            int len         = StringLen(result);

            while(value_end < len)
            {
               ushort ch = StringGetCharacter(result, value_end);
               if(ch == ' ' || ch == '|' || ch == ',')
                  break;
               value_end++;
            }

            string before = StringSubstr(result, 0, value_start);
            string after  = StringSubstr(result, value_end);
            result = before + "***" + after;

            lower = result;
            StringToLower(lower);
            pos = StringFind(lower, sensitive_keys[k], value_start + 3);
         }
      }
      return result;
   }

   //+------------------------------------------------------------------+
   //| Enqueue() : operasi Ring Buffer inti. Drop-Oldest saat penuh       |
   //| (LoggerConstants.mqh Section 2) -- TIDAK PERNAH memblokir caller.  |
   //+------------------------------------------------------------------+
   void Enqueue(const SLogEntry &entry)
   {
      if(m_count == m_capacity)
      {
         m_tail = (m_tail + 1) % m_capacity;
         m_count--;
         m_dropped_count++;
      }
      m_queue[m_head] = entry;
      m_head = (m_head + 1) % m_capacity;
      m_count++;
   }

   //+------------------------------------------------------------------+
   //| BuildAndEnqueue() : jalur bersama 8 method convenience per-Level.  |
   //+------------------------------------------------------------------+
   void BuildAndEnqueue(const ENUM_TA_LOG_LEVEL level, const ENUM_TA_LOG_CATEGORY category,
                        const string module, const string function,
                        const string message, const string context)
   {
      if(!m_ready)
         return;
      if(ShouldDiscard(level))
         return;

      SLogEntry e;
      e.Reset();
      e.log_id             = NextLogId();
      e.timestamp          = TimeCurrent();
      e.level              = level;
      e.category           = category;
      e.module             = module;
      e.function           = function;
      e.message            = SanitizeMessage(message);
      e.context            = context;
      e.thread             = (ulong)ChartID();
      e.execution_time_ms  = 0.0;
      e.memory_usage_kb    = 0;
      e.cpu_usage_percent  = 0.0;
      e.version            = m_config.framework_version;
      e.session_id         = m_session_id;

      Enqueue(e);
   }

   //+------------------------------------------------------------------+
   //| CategoryToFolder() : lih. Catatan Cakupan LoggerConstants.mqh      |
   //| Section 3 (Pemetaan Category -> Storage Folder).                  |
   //+------------------------------------------------------------------+
   string CategoryToFolder(const ENUM_TA_LOG_CATEGORY category) const
   {
      switch(category)
      {
         case TA_LOG_CATEGORY_APPLICATION:  return TA_LOGGER_FOLDER_APPLICATION;
         case TA_LOG_CATEGORY_WORKSPACE:    return TA_LOGGER_FOLDER_WORKSPACE;
         case TA_LOG_CATEGORY_TRADING:      return TA_LOGGER_FOLDER_TRADING;
         case TA_LOG_CATEGORY_PLUGIN:       return TA_LOGGER_FOLDER_PLUGIN;
         case TA_LOG_CATEGORY_PERFORMANCE:  return TA_LOGGER_FOLDER_PERFORMANCE;
         case TA_LOG_CATEGORY_AUDIT:        return TA_LOGGER_FOLDER_AUDIT;
         default:                           return TA_LOGGER_FOLDER_FRAMEWORK; // fallback aman, lih. Catatan Cakupan.
      }
   }

   //+------------------------------------------------------------------+
   //| CategoryToLabel() / LevelToLabel() : representasi teks untuk baris |
   //| Log (Section 6) dan Export (Section 19).                          |
   //+------------------------------------------------------------------+
   string CategoryToLabel(const ENUM_TA_LOG_CATEGORY category) const
   {
      switch(category)
      {
         case TA_LOG_CATEGORY_APPLICATION:   return "APPLICATION";
         case TA_LOG_CATEGORY_FRAMEWORK:     return "FRAMEWORK";
         case TA_LOG_CATEGORY_SERVICE:       return "SERVICE";
         case TA_LOG_CATEGORY_WORKSPACE:     return "WORKSPACE";
         case TA_LOG_CATEGORY_CONFIGURATION: return "CONFIGURATION";
         case TA_LOG_CATEGORY_GUI:           return "GUI";
         case TA_LOG_CATEGORY_DRAWING:       return "DRAWING";
         case TA_LOG_CATEGORY_CHART:         return "CHART";
         case TA_LOG_CATEGORY_MARKET:        return "MARKET";
         case TA_LOG_CATEGORY_DOMAIN:        return "DOMAIN";
         case TA_LOG_CATEGORY_TRADING:       return "TRADING";
         case TA_LOG_CATEGORY_DASHBOARD:     return "DASHBOARD";
         case TA_LOG_CATEGORY_PLUGIN:        return "PLUGIN";
         case TA_LOG_CATEGORY_AI:            return "AI";
         case TA_LOG_CATEGORY_PERFORMANCE:   return "PERFORMANCE";
         case TA_LOG_CATEGORY_SECURITY:      return "SECURITY";
         case TA_LOG_CATEGORY_TESTING:       return "TESTING";
         case TA_LOG_CATEGORY_AUDIT:         return "AUDIT";
         case TA_LOG_CATEGORY_SYSTEM:        return "SYSTEM";
         default:                            return "UNKNOWN";
      }
   }

   string LevelToLabel(const ENUM_TA_LOG_LEVEL level) const
   {
      switch(level)
      {
         case TA_LOG_LEVEL_TRACE:    return "TRACE";
         case TA_LOG_LEVEL_DEBUG:    return "DEBUG";
         case TA_LOG_LEVEL_INFO:     return "INFO";
         case TA_LOG_LEVEL_NOTICE:   return "NOTICE";
         case TA_LOG_LEVEL_WARNING:  return "WARNING";
         case TA_LOG_LEVEL_ERROR:    return "ERROR";
         case TA_LOG_LEVEL_CRITICAL: return "CRITICAL";
         case TA_LOG_LEVEL_FATAL:    return "FATAL";
         default:                    return "UNKNOWN";
      }
   }

   //+------------------------------------------------------------------+
   //| EnsureDirectory() : Section 14 -- "Folder wajib dibuat otomatis". |
   //| Catatan Cakupan: FolderCreate() MQL5 pada beberapa build dapat     |
   //| mengembalikan false walau folder sudah ada sebelumnya (bukan Error |
   //| sesungguhnya) -- perilaku platform ini WAJIB diverifikasi ulang    |
   //| saat Testing (Task 1101 dst). Kegagalan di sini TIDAK menghentikan |
   //| Flush(); WriteLine() akan gagal sendiri dan dilaporkan via return  |
   //| value bila folder benar-benar tidak dapat dibuat/diakses.          |
   //+------------------------------------------------------------------+
   bool EnsureDirectory(const string folder) const
   {
      ResetLastError();
      if(FolderCreate(folder, 0))
         return true;
      return (GetLastError() == 0);
   }

   //+------------------------------------------------------------------+
   //| BuildFilePath() : Daily Rotation (Section 15) -- nama file         |
   //| "YYYYMMDD.log" per Category Folder, berbasis waktu SERVER.         |
   //+------------------------------------------------------------------+
   string BuildFilePath(const ENUM_TA_LOG_CATEGORY category, const TATime timestamp) const
   {
      string folder = TA_LOGGER_ROOT_FOLDER + "\\" + CategoryToFolder(category);
      EnsureDirectory(folder);

      MqlDateTime dt;
      TimeToStruct(timestamp, dt);
      string date_str = StringFormat("%04d%02d%02d", dt.year, dt.mon, dt.day);

      return folder + "\\" + date_str + TA_LOGGER_FILE_EXTENSION;
   }

   //+------------------------------------------------------------------+
   //| FormatLine() : LOG MESSAGE FORMAT (Section 6), urutan field sama   |
   //| dengan SLogEntry (LoggerTypes.mqh Section 3).                     |
   //+------------------------------------------------------------------+
   string FormatLine(const SLogEntry &e) const
   {
      string ts = TimeToString(e.timestamp, TIME_DATE | TIME_SECONDS);

      return "[" + (string)e.log_id + "] " + ts +
             " | " + LevelToLabel(e.level) +
             " | " + CategoryToLabel(e.category) +
             " | " + e.module +
             " | " + e.function +
             " | " + e.message +
             " | ctx="      + e.context +
             " | exec_ms="  + DoubleToString(e.execution_time_ms, 3) +
             " | mem_kb="   + (string)e.memory_usage_kb +
             " | cpu_pct="  + DoubleToString(e.cpu_usage_percent, 1) +
             " | v="        + e.version +
             " | sess="     + e.session_id +
             " | thr="      + (string)e.thread;
   }

   //+------------------------------------------------------------------+
   //| WriteLine() : File I/O sesungguhnya, HANYA dipanggil dari Flush()  |
   //| (di luar OnTick/OnTimer frekuensi tinggi, lih. Catatan Cakupan     |
   //| header file). Membuka di akhir file (append) via FileSeek(SEEK_END)|
   //| karena FILE_WRITE murni akan meng-overwrite dari awal.             |
   //+------------------------------------------------------------------+
   bool WriteLine(const string file_path, const string line) const
   {
      int handle = FileOpen(file_path, FILE_READ | FILE_WRITE | FILE_TXT | FILE_ANSI |
                                        FILE_SHARE_READ | FILE_SHARE_WRITE);
      if(handle == INVALID_HANDLE)
         return false;

      FileSeek(handle, 0, SEEK_END);
      FileWriteString(handle, line + "\r\n");
      FileClose(handle);
      return true;
   }

public:
   CLogger()
   {
      m_ready          = false;
      m_capacity       = 0;
      m_head           = 0;
      m_tail           = 0;
      m_count          = 0;
      m_dropped_count  = 0;
      m_next_log_id    = 1;
      m_session_id     = "";
      m_config.Reset();
   }

   //+------------------------------------------------------------------+
   //| Init() : SERVICE_CONTAINER_SPEC Section 8 - Initialize.            |
   //+------------------------------------------------------------------+
   bool Init(const SLoggerConfig &config)
   {
      if(m_ready)
      {
         Print(TA_FRAMEWORK_PREFIX, "CLogger::Init - sudah Ready, Init ganda diabaikan "
                                     "(SERVICE_CONTAINER_SPEC Section 8/17).");
         return false;
      }
      if(!config.IsValid())
      {
         Print(TA_FRAMEWORK_PREFIX, "CLogger::Init GAGAL - SLoggerConfig tidak valid.");
         return false;
      }

      m_config = config;

      if(m_config.rotation_policy != TA_LOG_ROTATION_DAILY)
      {
         Print(TA_FRAMEWORK_PREFIX, "CLogger::Init - rotation_policy belum didukung penuh "
                                     "(hanya DAILY, lih. LoggerTypes.mqh Section 2), fallback ke DAILY.");
         m_config.rotation_policy = TA_LOG_ROTATION_DAILY;
      }

      m_capacity = m_config.queue_capacity;
      ArrayResize(m_queue, m_capacity);

      m_head          = 0;
      m_tail          = 0;
      m_count         = 0;
      m_dropped_count = 0;
      m_next_log_id   = 1;
      m_session_id    = BuildSessionId();
      m_ready         = true;

      return true;
   }

   //+------------------------------------------------------------------+
   //| Shutdown() : Flush sisa Queue sebelum berhenti (mencegah Log        |
   //| hilang saat Shutdown, selaras Rule 1/8 LOGGING_SPEC Section 21).   |
   //+------------------------------------------------------------------+
   void Shutdown()
   {
      if(!m_ready)
         return;
      Flush();
      m_ready = false;
   }

   bool IsReady() const { return m_ready; }

   void UpdateFromConfig(IConfiguration *config)
   {
      if(config == NULL)
         return;
      SConfigEntry e;
      if(config->Get("CONFIG_FRAMEWORK_DEV_MODE", e))
      {
         m_config.dev_mode = (e.value == "true" || e.value == "1");
      }
      if(config->Get("CONFIG_LOG_LEVEL", e))
      {
         m_config.min_level = (ENUM_TA_LOG_LEVEL)StringToInteger(e.value);
      }
   }

   void SetMinLevel(const ENUM_TA_LOG_LEVEL level) { m_config.min_level = level; }
   ENUM_TA_LOG_LEVEL MinLevel() const              { return m_config.min_level; }

   void SetDevMode(const bool enabled) { m_config.dev_mode = enabled; }
   bool IsDevMode() const              { return m_config.dev_mode; }

   //-- Convenience method per-Level (LOGGING_SPEC Section 5).
   void Trace(const ENUM_TA_LOG_CATEGORY category, const string module, const string function,
              const string message, const string context = "")
   {
      BuildAndEnqueue(TA_LOG_LEVEL_TRACE, category, module, function, message, context);
   }

   void Debug(const ENUM_TA_LOG_CATEGORY category, const string module, const string function,
              const string message, const string context = "")
   {
      BuildAndEnqueue(TA_LOG_LEVEL_DEBUG, category, module, function, message, context);
   }

   void Info(const ENUM_TA_LOG_CATEGORY category, const string module, const string function,
             const string message, const string context = "")
   {
      BuildAndEnqueue(TA_LOG_LEVEL_INFO, category, module, function, message, context);
   }

   void Notice(const ENUM_TA_LOG_CATEGORY category, const string module, const string function,
               const string message, const string context = "")
   {
      BuildAndEnqueue(TA_LOG_LEVEL_NOTICE, category, module, function, message, context);
   }

   void Warning(const ENUM_TA_LOG_CATEGORY category, const string module, const string function,
                const string message, const string context = "")
   {
      BuildAndEnqueue(TA_LOG_LEVEL_WARNING, category, module, function, message, context);
   }

   void Error(const ENUM_TA_LOG_CATEGORY category, const string module, const string function,
              const string message, const string context = "")
   {
      BuildAndEnqueue(TA_LOG_LEVEL_ERROR, category, module, function, message, context);
   }

   void Critical(const ENUM_TA_LOG_CATEGORY category, const string module, const string function,
                 const string message, const string context = "")
   {
      BuildAndEnqueue(TA_LOG_LEVEL_CRITICAL, category, module, function, message, context);
   }

   void Fatal(const ENUM_TA_LOG_CATEGORY category, const string module, const string function,
              const string message, const string context = "")
   {
      BuildAndEnqueue(TA_LOG_LEVEL_FATAL, category, module, function, message, context);
   }

   //+------------------------------------------------------------------+
   //| LogError() : Jembatan Error System (ERROR_HANDLING_SPEC Section 15 |
   //| - "Semua Error wajib dicatat ke Logger"). Rule 1 (Section 21).      |
   //+------------------------------------------------------------------+
   void LogError(const ENUM_TA_LOG_CATEGORY category, const SError &error)
   {
      if(!m_ready)
         return;
      if(ShouldDiscard(error.severity))
         return;

      SLogEntry e;
      e.Reset();
      e.log_id             = NextLogId();
      e.timestamp          = (error.timestamp > 0) ? error.timestamp : TimeCurrent();
      e.level              = error.severity;
      e.category           = category;
      e.module             = error.module;
      e.function           = error.source;
      e.message            = SanitizeMessage(error.message);
      e.context            = "code=" + error.code +
                              " status=" + (string)(int)error.status +
                              " recovery=" + (string)(int)error.recovery_action +
                              " desc=" + error.description +
                              " stack=" + error.stack_context;
      e.thread             = (ulong)ChartID();
      e.version            = (StringLen(error.version) > 0) ? error.version : m_config.framework_version;
      e.session_id         = m_session_id;

      Enqueue(e);
   }

   //+------------------------------------------------------------------+
   //| LogEntry() : jalur raw/generik, dipakai flush Bootstrap Log Buffer |
   //| (Task 112 lanjutan, STATE_MACHINE_SPEC Section 12 Rule 5).          |
   //+------------------------------------------------------------------+
   void LogEntry(const SLogEntry &entry)
   {
      if(!m_ready)
         return;
      if(!entry.IsValid())
         return;
      if(ShouldDiscard(entry.level))
         return;

      SLogEntry e = entry;
      if(e.log_id == 0)
         e.log_id = NextLogId();
      if(StringLen(e.session_id) == 0)
         e.session_id = m_session_id;
      e.message = SanitizeMessage(e.message);

      Enqueue(e);
   }

   //+------------------------------------------------------------------+
   //| Flush() : SATU-SATUNYA titik File I/O sesungguhnya. Lih. Catatan   |
   //| Cakupan header file -- WAJIB dipanggil di luar OnTick/OnTimer      |
   //| frekuensi tinggi.                                                  |
   //+------------------------------------------------------------------+
   bool Flush()
   {
      if(!m_ready)
         return false;
      if(m_count == 0)
         return true;

      bool all_ok = true;
      int  idx     = m_tail;
      int  n        = m_count;

      for(int i = 0; i < n; i++)
      {
         SLogEntry e = m_queue[idx];
         string line = FormatLine(e);

         if(m_config.file_output_enabled)
         {
            string path = BuildFilePath(e.category, e.timestamp);
            if(!WriteLine(path, line))
               all_ok = false;
         }

         if(m_config.dev_mode)
            Print(line);

         idx = (idx + 1) % m_capacity;
      }

      m_head  = 0;
      m_tail  = 0;
      m_count = 0;

      return all_ok;
   }

   int    QueueCount() const    { return m_count; }
   ulong  DroppedCount() const  { return m_dropped_count; }
   string SessionId() const     { return m_session_id; }
};

#endif // TA_LOGGER_CLOGGER_MQH
