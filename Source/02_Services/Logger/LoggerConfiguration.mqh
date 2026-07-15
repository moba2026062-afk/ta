//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : LoggerConfiguration.mqh                                      |
//| Module   : 02_Services/Logger                                           |
//| Task     : 107 - Logger (Async Queue Logger)                            |
//| Purpose  : SLoggerConfig -- kumpulan parameter konfigurasi Logger yang   |
//|            dipakai CLogger::Init(). Nilai default di sini AKAN diganti  |
//|            oleh CConfiguration (Task 108) begitu tersedia; sampai saat  |
//|            itu, SLoggerConfig diisi manual oleh pemanggil Init().       |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| Depends On (Spec) :                                                     |
//|     CONFIGURATION_SPEC.md  Section 11 (DEVELOPER MODE)                  |
//|     LOGGING_SPEC.md v1.2   Section 15 (LOG ROTATION)                    |
//|     LOGGING_SPEC.md v1.2   Section 18 (LOG PERFORMANCE)                 |
//|                                                                         |
//| Depends On (Code) :                                                     |
//|     Source/00_Foundation/Common/TA_Namespace.mqh (Task 102)             |
//|     Source/00_Foundation/Types/TA_GlobalEnum.mqh  (Task 103, 8 Level)   |
//|     LoggerTypes.mqh      (Task 107 - ENUM_TA_LOG_ROTATION_POLICY)       |
//|     LoggerConstants.mqh  (Task 107 - default numerik)                   |
//|                                                                         |
//| Catatan Cakupan -- WIRING KE CConfiguration (Task 108) :                |
//|     CONFIGURATION_SPEC.md Section 6 menegaskan CConfiguration            |
//|     diregistrasi SEBELUM Logger (mendahului Logger sekalipun), dan       |
//|     Section 11 mewajibkan Logger membuang Level TRACE/DEBUG di titik    |
//|     masuknya sendiri saat CONFIG_FRAMEWORK_DEV_MODE = false, SATU        |
//|     tempat kontrol agar Layer lain tidak perlu memeriksa Dev Mode        |
//|     sendiri-sendiri sebelum memanggil Logger. Karena Task 108 BELUM      |
//|     diimplementasikan, SLoggerConfig.dev_mode di bawah adalah NILAI      |
//|     SEMENTARA yang wajib diisi manual oleh Bootstrap (Task 112) hari ini,|
//|     dan WAJIB digantikan dengan hasil Resolve(IConfiguration)-> Get(     |
//|     "CONFIG_FRAMEWORK_DEV_MODE") begitu Task 108 selesai -- dicatat      |
//|     sebagai NEXT IMMEDIATE STEP lanjutan di PROGRESS_LEDGER.md.          |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_LOGGER_CONFIGURATION_MQH
#define TA_LOGGER_CONFIGURATION_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"
#include "../../00_Foundation/Types/TA_GlobalEnum.mqh"
#include "LoggerTypes.mqh"
#include "LoggerConstants.mqh"

//+------------------------------------------------------------------------+
//| SECTION 1 - SLoggerConfig : PARAMETER KONFIGURASI LOGGER                |
//+------------------------------------------------------------------------+

struct SLoggerConfig
{
   bool                          dev_mode;          // CONFIG_FRAMEWORK_DEV_MODE (lih. Catatan Cakupan header).
   ENUM_TA_LOG_LEVEL             min_level;          // Level minimum yang di-enqueue (di bawah ini dibuang).
   int                           queue_capacity;     // Kapasitas Ring Buffer (LoggerConstants.mqh Section 2).
   bool                          file_output_enabled;// false = hanya Print() ke Terminal Experts tab, tanpa file I/O.
   ENUM_TA_LOG_ROTATION_POLICY   rotation_policy;    // Hanya DAILY yang diimplementasikan (Task 107).
   string                        framework_version;  // Diteruskan ke setiap SLogEntry.version.

   //+---------------------------------------------------------------------+
   //| Reset() : ke kondisi Default Production-Safe.                       |
   //+---------------------------------------------------------------------+
   void Reset()
   {
      dev_mode            = false;                          // Default aman: TRACE/DEBUG dibuang (Section 11).
      min_level           = TA_LOG_LEVEL_INFO;               // Production default -- lih. Catatan di bawah.
      queue_capacity      = TA_LOGGER_QUEUE_CAPACITY_DEFAULT;
      file_output_enabled = true;
      rotation_policy     = TA_LOG_ROTATION_DAILY;
      framework_version   = "";
   }

   //+---------------------------------------------------------------------+
   //| IsValid() : validasi minimum sebelum dipakai CLogger::Init().        |
   //+---------------------------------------------------------------------+
   bool IsValid() const
   {
      if(queue_capacity <= 0)
         return false;
      if(StringLen(framework_version) == 0)
         return false;
      return true;
   }
};

// Catatan Default min_level = INFO (bukan TRACE): LOGGING_SPEC.md Section 5
// tidak menetapkan default Level minimum secara eksplisit. TRACE/DEBUG
// sudah pasti dibuang saat dev_mode = false (Section 11 CONFIGURATION_SPEC),
// namun NOTICE ke atas seharusnya tetap tercatat bahkan di Production
// (Rule 1 - Section 21: "Semua Error wajib dicatat"). INFO dipilih sebagai
// default aman: mencakup kejadian normal relevan-audit (Section 6 Purpose)
// tanpa membanjiri Log dengan TRACE/DEBUG walau dev_mode diaktifkan lupa
// diset false. Dapat diubah eksplisit oleh pemanggil Init() atau
// CConfiguration (Task 108) begitu tersedia.

#endif // TA_LOGGER_CONFIGURATION_MQH
