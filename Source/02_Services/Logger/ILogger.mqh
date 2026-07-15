//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : ILogger.mqh                                                  |
//| Module   : 02_Services/Logger                                           |
//| Task     : 107 - Logger (Async Queue Logger)                            |
//| Purpose  : Interface resmi Logger Service (SERVICE_CONTAINER_SPEC.md    |
//|            Section 16 - SERVICE NAMING: ILogger / CLogger). Module lain |
//|            WAJIB hanya memegang referensi ILogger*, dilarang memegang   |
//|            pointer CLogger konkret (SERVICE_CONTAINER_SPEC Section 11). |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| Depends On (Spec) :                                                     |
//|     LOGGING_SPEC.md v1.2         Section 5  (LOG LEVEL)                 |
//|     LOGGING_SPEC.md v1.2         Section 6  (LOG MESSAGE FORMAT)        |
//|     LOGGING_SPEC.md v1.2         Section 18 (LOG PERFORMANCE)           |
//|     ERROR_HANDLING_SPEC.md v1.2  Section 15 (Semua Error wajib dicatat) |
//|     SERVICE_CONTAINER_SPEC.md    Section 8  (SERVICE LIFECYCLE)         |
//|                                                                         |
//| Depends On (Code) :                                                     |
//|     Source/00_Foundation/Common/TA_Namespace.mqh    (Task 102)          |
//|     Source/00_Foundation/Types/TA_GlobalEnum.mqh     (Task 103)         |
//|     Source/00_Foundation/Error/TA_ErrorContract.mqh  (Task 106 - SError)|
//|     LoggerTypes.mqh          (Task 107 - SLogEntry, ENUM_TA_LOG_CATEGORY)|
//|     LoggerConfiguration.mqh  (Task 107 - SLoggerConfig)                 |
//|                                                                         |
//| Catatan Desain -- 8 METHOD PER-LEVEL vs 1 METHOD GENERIK :              |
//|     Interface menyediakan KEDUANYA: LogEntry() generik (dipakai internal|
//|     /Bootstrap Log Buffer flush, Task 112 lanjutan) DAN 8 method        |
//|     per-Level (Trace/Debug/Info/Notice/Warning/Error/Critical/Fatal)    |
//|     sebagai convenience wrapper yang jauh lebih sering dipakai Module   |
//|     lain di titik panggil sehari-hari (mengurangi boilerplate konstruksi|
//|     SLogEntry manual di setiap titik panggil, selaras CODING_STANDARD   |
//|     Section 9 - FUNCTION RULES: signature ringkas dan jelas maksudnya). |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_LOGGER_ILOGGER_MQH
#define TA_LOGGER_ILOGGER_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"
#include "../../00_Foundation/Types/TA_GlobalEnum.mqh"
#include "../../00_Foundation/Error/TA_ErrorContract.mqh"
#include "LoggerTypes.mqh"
#include "LoggerConfiguration.mqh"

class IConfiguration;

interface ILogger
{
   //-- Lifecycle (SERVICE_CONTAINER_SPEC Section 8: Create->Register->
   //-- Initialize->Ready->Running->Shutdown->Destroy). Create/Register/
   //-- Destroy ditangani Service Container (Task 3xx, belum ada) -- Task
   //-- 107 baru menyediakan Initialize/Ready/Running/Shutdown.
   bool  Init(const SLoggerConfig &config);
   void  Shutdown();
   bool  IsReady() const;

   //-- Wiring to Configuration Service (Task 108)
   void  UpdateFromConfig(IConfiguration *config);

   //-- Runtime configuration (dapat diubah setelah Init(), mis. oleh
   //-- CConfiguration Hot Reload, CONFIGURATION_SPEC Section 17).
   void  SetMinLevel(const ENUM_TA_LOG_LEVEL level);
   ENUM_TA_LOG_LEVEL MinLevel() const;
   void  SetDevMode(const bool enabled);
   bool  IsDevMode() const;

   //-- Convenience method per-Level (LOGGING_SPEC Section 5, 8 Level).
   void  Trace(const ENUM_TA_LOG_CATEGORY category, const string module, const string function,
               const string message, const string context = "");
   void  Debug(const ENUM_TA_LOG_CATEGORY category, const string module, const string function,
               const string message, const string context = "");
   void  Info(const ENUM_TA_LOG_CATEGORY category, const string module, const string function,
              const string message, const string context = "");
   void  Notice(const ENUM_TA_LOG_CATEGORY category, const string module, const string function,
                const string message, const string context = "");
   void  Warning(const ENUM_TA_LOG_CATEGORY category, const string module, const string function,
                 const string message, const string context = "");
   void  Error(const ENUM_TA_LOG_CATEGORY category, const string module, const string function,
               const string message, const string context = "");
   void  Critical(const ENUM_TA_LOG_CATEGORY category, const string module, const string function,
                  const string message, const string context = "");
   void  Fatal(const ENUM_TA_LOG_CATEGORY category, const string module, const string function,
               const string message, const string context = "");

   //-- Error System bridge (ERROR_HANDLING_SPEC Section 15: "Semua Error
   //-- wajib dicatat ke Logger"). Menerjemahkan SError (Task 106) menjadi
   //-- SLogEntry secara otomatis (severity->level, category Trade/GUI/dst.
   //-- diturunkan dari SError.category via pemanggil/Global Error Manager).
   void  LogError(const ENUM_TA_LOG_CATEGORY category, const SError &error);

   //-- Jalur generik/raw -- dipakai internal Bootstrap Log Buffer (Task 112
   //-- lanjutan) untuk memindahkan Entry yang sudah terbentuk penuh
   //-- (timestamp masa lalu, sebelum Logger Ready) tanpa membuat ulang.
   void  LogEntry(const SLogEntry &entry);

   //-- Async Queue control (LOGGING_SPEC Section 18). Flush() WAJIB HANYA
   //-- dipanggil dari luar OnTick/OnTimer frekuensi tinggi (mis. Scheduler
   //-- Service Task 2xx dengan interval detik, BUKAN setiap Tick) --
   //-- larangan ini ditegakkan oleh Code Review/Linter (Task 1804), bukan
   //-- oleh compiler MQL5.
   bool   Flush();
   int    QueueCount() const;
   ulong  DroppedCount() const;
   string SessionId() const;
};

#endif // TA_LOGGER_ILOGGER_MQH
