//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : TA_StartupValidation.mqh                                     |
//| Module   : 01_Core/Startup                                              |
//| Task     : 114 - Startup Validation                                     |
//| Purpose  : Pre-flight validation checks (DLL permissions, Live Trading, |
//|            Terminal connection) sebelum Framework diizinkan berjalan.   |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| Depends On (Spec) :                                                     |
//|     FRAMEWORK_SPEC.md           Section 5  (FOUNDATION/CORE DEFINITION) |
//|                                                                         |
//| Depends On (Code) :                                                     |
//|     Source/00_Foundation/Common/TA_Namespace.mqh (Task 102)             |
//|     Source/00_Foundation/Types/TA_CommonStruct.mqh(Task 103, SResult)   |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_STARTUP_VALIDATION_MQH
#define TA_STARTUP_VALIDATION_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"
#include "../../00_Foundation/Types/TA_CommonStruct.mqh"

//+------------------------------------------------------------------------+
//| CStartupValidation : KELAS VALIDASI PRE-FLIGHT TERMINAL                |
//+------------------------------------------------------------------------+

class CStartupValidation
{
public:
   // Melakukan seluruh pengecekan pre-flight check terminal.
   // Mengembalikan SResult dengan kode sukses, atau deskripsi kegagalan perizinan.
   static SResult PerformPreFlightChecks()
   {
      ResetLastError();

      // Pengecekan 1: Periksa apakah Terminal terhubung ke Broker Server
      if(!TerminalInfoInteger(TERMINAL_CONNECTED))
      {
         return TA_MakeResult(TA_RESULT_FAILED,
            "Pre-flight failed: Terminal tidak terhubung ke broker server.");
      }

      // Pengecekan 2: Periksa apakah impor DLL eksternal diizinkan (penting untuk API/Plugin eksternal)
      if(!TerminalInfoInteger(TERMINAL_DLLS_ALLOWED))
      {
         return TA_MakeResult(TA_RESULT_FAILED,
            "Pre-flight failed: Penggunaan 'DLL Imports' dinonaktifkan pada pengaturan Terminal. "
            "Harap centang 'Allow DLL imports' di Tools -> Options -> Expert Advisors.");
      }

      // Pengecekan 3: Periksa apakah Live Trading / AutoTrading diperbolehkan secara umum di Terminal
      if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED))
      {
         // Catatan: Ini berupa peringatan non-fatal untuk pembacaan analitik,
         // namun penting jika kita ingin mengeksekusi order perdagangan.
         Print(TA_FRAMEWORK_PREFIX, "WARNING: AutoTrading dinonaktifkan di level terminal.");
      }

      // Pengecekan 4: Periksa apakah Live Trading diperbolehkan khusus untuk Expert Advisor ini
      if(!MQLInfoInteger(MQL_TRADE_ALLOWED))
      {
         Print(TA_FRAMEWORK_PREFIX, "WARNING: Live trading dinonaktifkan untuk EA ini. Harap centang 'Allow Algo Trading' pada input parameter.");
      }

      // Pengecekan 5: Verifikasi memori stack minimum (Best-effort check)
      if(TerminalInfoInteger(TERMINAL_MAXBARS) < 100)
      {
         return TA_MakeResult(TA_RESULT_FAILED,
            "Pre-flight failed: Nilai 'Max bars in chart' terlalu rendah (< 100).");
      }

      return TA_MakeResult(TA_RESULT_SUCCESS, "Pre-flight checks passed successfully.");
   }
};

#endif // TA_STARTUP_VALIDATION_MQH
