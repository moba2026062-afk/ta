//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : CDiagnostics.mqh                                             |
//| Module   : 02_Services/Diagnostics                                      |
//| Task     : 109 - Diagnostics Service                                    |
//| Purpose  : Implementasi IDiagnostics -- Pengumpul Metrik Performa,      |
//|            Stopwatch Akurat (Microsecond), dan Detektor Pelanggaran     |
//|            Performa (PF-Violation) sesuai PERFORMANCE_SPEC.md.          |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| Depends On (Spec) :                                                     |
//|     PERFORMANCE_SPEC.md v1.2                                            |
//|     API_GUIDELINE.md v1.2                                               |
//|                                                                         |
//| Depends On (Code) :                                                     |
//|     Source/00_Foundation/Common/TA_Namespace.mqh     (Task 102)          |
//|     Source/00_Foundation/Types/TA_GlobalEnum.mqh      (Task 103)         |
//|     Source/00_Foundation/Types/TA_CommonStruct.mqh    (Task 103, SResult)|
//|     Source/00_Foundation/Constants/TA_GlobalConstant.mqh (Task 104)      |
//|     Source/00_Foundation/Utility/TA_StringUtil.mqh    (Task 105)         |
//|     IDiagnostics.mqh                                  (Task 109)         |
//|     DiagnosticsTypes.mqh                              (Task 109)         |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_DIAGNOSTICS_CLOGGER_MQH
#define TA_DIAGNOSTICS_CLOGGER_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"
#include "../../00_Foundation/Types/TA_GlobalEnum.mqh"
#include "../../00_Foundation/Types/TA_CommonStruct.mqh"
#include "../../00_Foundation/Constants/TA_GlobalConstant.mqh"
#include "../../00_Foundation/Utility/TA_StringUtil.mqh"
#include "IDiagnostics.mqh"
#include "DiagnosticsTypes.mqh"

// Struktur pembantu untuk Stopwatch internal (presisi mikrodetik)
struct SDiagnosticsStopwatch
{
   string name;
   ulong  start_time; // dalam mikrodetik
};

class CDiagnostics : public CBaseObject, public IDiagnostics
{
private:
   bool                    m_ready;
   SDiagnosticMetric       m_metrics[];      // Array dinamis penyimpan metrik performa
   SDiagnosticsStopwatch   m_stopwatches[];  // Array stopwatch aktif untuk timing block
   int                     m_sampling_freq;  // 1 = High, 2 = Medium, 3 = Low (Section 6)

   //+------------------------------------------------------------------+
   //| GetMetricIndex() : Pencarian index metrik (Helper internal)      |
   //+------------------------------------------------------------------+
   int GetMetricIndex(const string name) const
   {
      int size = ArraySize(m_metrics);
      for(int i = 0; i < size; i++)
      {
         if(m_metrics[i].name == name)
            return i;
      }
      return -1;
   }

   //+------------------------------------------------------------------+
   //| GetStopwatchIndex() : Pencarian index stopwatch (Helper internal) |
   //+------------------------------------------------------------------+
   int GetStopwatchIndex(const string name) const
   {
      int size = ArraySize(m_stopwatches);
      for(int i = 0; i < size; i++)
      {
         if(m_stopwatches[i].name == name)
            return i;
      }
      return -1;
   }

   //+------------------------------------------------------------------+
   //| PopulateDefaultMetrics() : Daftarkan metrik wajib dari Spec      |
   //+------------------------------------------------------------------+
   void PopulateDefaultMetrics()
   {
      string names[] = {
         "FPS", "FrameTime", "CPUUsage", "MemoryUsage",
         "ObjectCount", "WidgetCount", "PluginCount", "SignalCount", "EventCount",
         "QueueSize", "CacheHit", "CacheMiss",
         "OnTickTime", "RenderTime", "GUITime", "DrawingTime",
         "EventDispatchTime", "PluginExecutionTime", "SignalCalculationTime",
         "TradeExecutionTime", "WorkspaceSaveTime", "StartupTime"
      };

      int num_metrics = ArraySize(names);
      ArrayResize(m_metrics, num_metrics);

      for(int i = 0; i < num_metrics; i++)
      {
         m_metrics[i].Reset();
         m_metrics[i].name = names[i];
         m_metrics[i].last_updated = TimeCurrent();
      }
   }

public:
   CDiagnostics()
   {
      m_ready         = false;
      m_sampling_freq = 1; // Default High-frequency (Developer Mode)
   }

   ~CDiagnostics()
   {
      Shutdown();
   }

   bool Init()
   {
      if(m_ready)
         return true;

      PopulateDefaultMetrics();
      ArrayResize(m_stopwatches, 0);

      m_ready = true;
      return true;
   }

   void Shutdown()
   {
      if(!m_ready)
         return;

      ArrayFree(m_metrics);
      ArrayFree(m_stopwatches);
      m_ready = false;
   }

   bool IsReady() const { return m_ready; }

   //========================================================================
   // 10 METHOD PUBLIC API RESMI
   //========================================================================

   // 1. Create() : Mendaftarkan metrik diagnostik kustom baru
   bool Create(const SDiagnosticMetric &metric)
   {
      if(!m_ready) return false;
      if(StringLen(metric.name) == 0) return false;

      int idx = GetMetricIndex(metric.name);
      if(idx >= 0)
      {
         // Sudah ada, kembalikan true (idempotent)
         return true;
      }

      int size = ArraySize(m_metrics);
      ArrayResize(m_metrics, size + 1);
      m_metrics[size] = metric;
      m_metrics[size].last_updated = TimeCurrent();
      return true;
   }

   // 2. Update() : Memperbarui nilai metrik secara manual
   bool Update(const SDiagnosticMetric &metric)
   {
      if(!m_ready) return false;

      int idx = GetMetricIndex(metric.name);
      if(idx < 0)
      {
         // Jika metrik belum ada, daftarkan otomatis (pola toleran)
         if(!Create(metric))
            return false;
         idx = GetMetricIndex(metric.name);
      }

      m_metrics[idx].UpdateValue(metric.value);
      return true;
   }

   // 3. Delete() : Menghapus metrik diagnostik
   bool Delete(const string name)
   {
      if(!m_ready) return false;

      int idx = GetMetricIndex(name);
      if(idx < 0) return false;

      int size = ArraySize(m_metrics);
      for(int i = idx; i < (size - 1); i++)
         m_metrics[i] = m_metrics[i + 1];

      ArrayResize(m_metrics, size - 1);
      return true;
   }

   // 4. Get() : Mengambil metrik
   bool Get(const string name, SDiagnosticMetric &out_metric) const
   {
      if(!m_ready) return false;

      int idx = GetMetricIndex(name);
      if(idx < 0) return false;

      out_metric = m_metrics[idx];
      return true;
   }

   // 5. Find() : Mencari metrik berdasarkan prefix nama
   int Find(const string prefix, SDiagnosticMetric &out_metrics[]) const
   {
      if(!m_ready) return 0;

      ArrayFree(out_metrics);
      int size = ArraySize(m_metrics);

      for(int i = 0; i < size; i++)
      {
         if(TA_StringStartsWith(m_metrics[i].name, prefix))
         {
            int out_size = ArraySize(out_metrics);
            ArrayResize(out_metrics, out_size + 1);
            out_metrics[out_size] = m_metrics[i];
         }
      }

      return ArraySize(out_metrics);
   }

   // 6. Execute() : Stopwatch & Action coordinator
   bool Execute(const string action, const string payload, string &out_response)
   {
      if(!m_ready) return false;

      // START TIMER
      if(TA_StringEqualsIgnoreCase(action, "StartTimer"))
      {
         if(TA_StringIsEmpty(payload))
         {
            out_response = "ERROR_PAYLOAD_REQUIRED_FOR_TIMER_NAME";
            return false;
         }

         int idx = GetStopwatchIndex(payload);
         if(idx < 0)
         {
            idx = ArraySize(m_stopwatches);
            ArrayResize(m_stopwatches, idx + 1);
            m_stopwatches[idx].name = payload;
         }
         m_stopwatches[idx].start_time = GetMicrosecondCount();
         out_response = "TIMER_STARTED_" + payload;
         return true;
      }

      // STOP TIMER (mengambil durasi dalam milisekon dan mengupdate metrik target)
      else if(TA_StringEqualsIgnoreCase(action, "StopTimer"))
      {
         if(TA_StringIsEmpty(payload))
         {
            out_response = "ERROR_PAYLOAD_REQUIRED_FOR_TIMER_NAME";
            return false;
         }

         int sw_idx = GetStopwatchIndex(payload);
         if(sw_idx < 0)
         {
            out_response = "ERROR_TIMER_NOT_FOUND_" + payload;
            return false;
         }

         ulong end_time = GetMicrosecondCount();
         ulong elapsed = end_time - m_stopwatches[sw_idx].start_time;
         double elapsed_ms = (double)elapsed / 1000.0;

         // Update metrik target
         SDiagnosticMetric m;
         m.Reset();
         m.name  = payload;
         m.value = elapsed_ms;
         Update(m);

         out_response = DoubleToString(elapsed_ms, 3) + " ms";
         return true;
      }

      // REPORT PRINTING
      else if(TA_StringEqualsIgnoreCase(action, "Report"))
      {
         Print("=== DIAGNOSTICS REPORT ===");
         int size = ArraySize(m_metrics);
         for(int i = 0; i < size; i++)
         {
            Print(StringFormat("%-25s: Val: %8.3f | Max: %8.3f | Avg: %8.3f | Samples: %5d",
                               m_metrics[i].name, m_metrics[i].value,
                               m_metrics[i].max_value, m_metrics[i].average_value,
                               m_metrics[i].count));
         }
         Print("==========================");
         out_response = "SUCCESS_PRINT_REPORT";
         return true;
      }

      // SET SAMPLING FREQUENCY
      else if(TA_StringEqualsIgnoreCase(action, "SetSampling"))
      {
         int freq = (int)StringToInteger(payload);
         if(freq < 1 || freq > 3)
         {
            out_response = "ERROR_INVALID_SAMPLING_FREQUENCY";
            return false;
         }
         m_sampling_freq = freq;
         out_response = "SUCCESS_SAMPLING_FREQ_SET_" + (string)freq;
         return true;
      }

      out_response = "UNKNOWN_ACTION";
      return false;
   }

   // 7. Validate() : Detektor PF-Violation (PERFORMANCE_SPEC Section 21)
   bool Validate(const SDiagnosticMetric &metric, SResult &out_result) const
   {
      out_result.Reset();

      if(metric.name == "OnTickTime")
      {
         // Target Rata-rata OnTick (0.5 ms)
         if(metric.average_value > TA_TARGET_ONTICK_AVERAGE_MS)
         {
            out_result.code = TA_RESULT_FAILED;
            out_result.message = "PF-Violation: Rata-rata waktu OnTick (" + DoubleToString(metric.average_value, 3) +
                                 " ms) melebihi batas target " + DoubleToString(TA_TARGET_ONTICK_AVERAGE_MS, 1) + " ms.";
            return false;
         }

         // Target Maksimum OnTick (2.0 ms)
         if(metric.max_value > TA_TARGET_ONTICK_MAXIMUM_MS)
         {
            out_result.code = TA_RESULT_FAILED;
            out_result.message = "PF-Violation: Maksimum waktu OnTick (" + DoubleToString(metric.max_value, 3) +
                                 " ms) melebihi batas target " + DoubleToString(TA_TARGET_ONTICK_MAXIMUM_MS, 1) + " ms.";
            return false;
         }
      }

      if(metric.name == "StartupTime" && metric.value > (double)TA_TARGET_STARTUP_MS)
      {
         out_result.code = TA_RESULT_FAILED;
         out_result.message = "PF-Violation: Waktu Startup (" + DoubleToString(metric.value, 1) +
                              " ms) melebihi batas target " + (string)TA_TARGET_STARTUP_MS + " ms.";
         return false;
      }

      if(metric.name == "WorkspaceSaveTime" && metric.value > (double)TA_TARGET_WORKSPACE_LOAD_MS)
      {
         out_result.code = TA_RESULT_FAILED;
         out_result.message = "PF-Violation: Waktu load/save Workspace (" + DoubleToString(metric.value, 1) +
                              " ms) melebihi batas target " + (string)TA_TARGET_WORKSPACE_LOAD_MS + " ms.";
         return false;
      }

      out_result.code = TA_RESULT_SUCCESS;
      return true;
   }

   // 8. Export() : Generate CSV report string
   bool Export(const string path, string &out_report) const
   {
      out_report = "Metric,Value,Max,Average,Samples,LastUpdated\r\n";
      int size = ArraySize(m_metrics);

      for(int i = 0; i < size; i++)
      {
         out_report += m_metrics[i].name + "," +
                       DoubleToString(m_metrics[i].value, 3) + "," +
                       DoubleToString(m_metrics[i].max_value, 3) + "," +
                       DoubleToString(m_metrics[i].average_value, 3) + "," +
                       (string)m_metrics[i].count + "," +
                       TimeToString(m_metrics[i].last_updated) + "\r\n";
      }

      if(StringLen(path) > 0)
      {
         string folder = "Logs\\Performance";
         EnsureDirectory(folder);

         int handle = FileOpen(path, FILE_WRITE | FILE_TXT | FILE_ANSI | FILE_SHARE_READ);
         if(handle == INVALID_HANDLE)
            return false;
         FileWriteString(handle, out_report);
         FileClose(handle);
      }

      return true;
   }

   // 9. Import() : Import diagnostic baseline
   bool Import(const string path, const bool confirm_overwrite, SResult &out_result)
   {
      out_result.Reset();
      ResetLastError();
      if(!FileIsExist(path))
      {
         out_result.code = TA_RESULT_NOT_FOUND;
         out_result.message = "File tidak ditemukan: " + path;
         return false;
      }

      int handle = FileOpen(path, FILE_READ | FILE_TXT | FILE_ANSI | FILE_SHARE_READ);
      if(handle == INVALID_HANDLE)
      {
         out_result.code = TA_RESULT_FAILED;
         out_result.message = "Gagal membuka file";
         return false;
      }

      // Skip header line
      if(!FileIsEnding(handle))
         FileReadString(handle);

      while(!FileIsEnding(handle))
      {
         string line = FileReadString(handle);
         line = TA_StringTrim(line);
         if(TA_StringIsEmpty(line))
            continue;

         string parts[];
         int num_parts = TA_StringSplit(line, ',', parts);
         if(num_parts < 4)
            continue;

         string name = parts[0];
         int idx = GetMetricIndex(name);
         if(idx >= 0 && !confirm_overwrite)
            continue;

         SDiagnosticMetric m;
         m.Reset();
         m.name          = name;
         m.value         = StringToDouble(parts[1]);
         m.max_value     = StringToDouble(parts[2]);
         m.average_value = StringToDouble(parts[3]);
         m.count         = (num_parts > 4) ? (ulong)StringToInteger(parts[4]) : 1;
         m.last_updated  = TimeCurrent();

         Update(m);
      }

      FileClose(handle);
      out_result.code = TA_RESULT_SUCCESS;
      return true;
   }

   // 10. Reset() : Reset all metric values to 0
   void Reset()
   {
      int size = ArraySize(m_metrics);
      for(int i = 0; i < size; i++)
         m_metrics[i].Reset();

      // Repopulate standard metric names
      PopulateDefaultMetrics();
      ArrayFree(m_stopwatches);
   }
};

#endif // TA_DIAGNOSTICS_CLOGGER_MQH
