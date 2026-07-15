//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : DiagnosticsTypes.mqh                                         |
//| Module   : 02_Services/Diagnostics                                      |
//| Task     : 109 - Diagnostics Service                                    |
//| Purpose  : Tipe data khusus Module Diagnostics -- SDiagnosticMetric      |
//|            untuk merepresentasikan status metrik performa individual.   |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| Depends On (Spec) :                                                     |
//|     PERFORMANCE_SPEC.md v1.2 Section 17 (DIAGNOSTICS METRICS)           |
//|     PERFORMANCE_SPEC.md v1.2 Section 19 (PROFILING)                     |
//|                                                                         |
//| Depends On (Code) :                                                     |
//|     Source/00_Foundation/Common/TA_Namespace.mqh   (Task 102)           |
//|     Source/00_Foundation/Types/TA_BaseTypes.mqh     (Task 103)          |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_DIAGNOSTICS_TYPES_MQH
#define TA_DIAGNOSTICS_TYPES_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"
#include "../../00_Foundation/Types/TA_BaseTypes.mqh"

//+------------------------------------------------------------------------+
//| SECTION 1 - SDiagnosticMetric : KONTRAK METRIK DIAGNOSTIK               |
//+------------------------------------------------------------------------+

struct SDiagnosticMetric
{
   string   name;          // Nama unik metrik, misal "OnTickTime", "CurrentFPS", "MemoryUsage"
   double   value;         // Nilai terkini
   double   max_value;     // Nilai maksimum yang pernah tercatat
   double   average_value; // Nilai rata-rata berjalan
   ulong    count;         // Jumlah sampel untuk kalkulasi rata-rata
   TATime   last_updated;  // Waktu modifikasi terakhir

   void Reset()
   {
      name          = "";
      value         = 0.0;
      max_value     = 0.0;
      average_value = 0.0;
      count         = 0;
      last_updated  = 0;
   }

   void UpdateValue(const double val)
   {
      value = val;
      if(count == 0)
      {
         max_value     = val;
         average_value = val;
         count         = 1;
      }
      else
      {
         if(val > max_value)
            max_value = val;
         count++;
         average_value = average_value + ((val - average_value) / (double)count);
      }
      last_updated = TimeCurrent();
   }
};

#endif // TA_DIAGNOSTICS_TYPES_MQH
