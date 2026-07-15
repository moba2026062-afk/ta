//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : TA_ErrorEnum.mqh                                             |
//| Module   : 00_Foundation/Error                                          |
//| Task     : 106 - Error System (Contract & Code Standard)                |
//| Purpose  : Enumerasi pendukung Error Contract: Category (Section 4),    |
//|            Recovery Action (Section 10), dan Status siklus hidup Error  |
//|            (Section 7). Severity TIDAK didefinisikan ulang di sini --   |
//|            lihat TA_ErrorContract.mqh untuk alasan pemakaian langsung   |
//|            ENUM_TA_LOG_LEVEL (TA_GlobalEnum.mqh) sebagai tipe Severity. |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| Depends On (Spec) :                                                     |
//|     ERROR_HANDLING_SPEC.md v1.2  Section 4  (ERROR CATEGORY)            |
//|     ERROR_HANDLING_SPEC.md v1.2  Section 10 (RECOVERY STRATEGY)         |
//|     ERROR_HANDLING_SPEC.md v1.2  Section 7  (ERROR CONTRACT - Status)   |
//|                                                                         |
//| Depends On (Code) :                                                     |
//|     Source/00_Foundation/Common/TA_Namespace.mqh (Task 102)             |
//|                                                                         |
//| Catatan Cakupan :                                                       |
//|     ERROR_HANDLING_SPEC.md Section 7 menyebut field "Status" pada Error |
//|     Contract tanpa merinci daftar nilainya. ENUM_TA_ERROR_STATUS di     |
//|     bawah disusun berdasarkan alur Section 3 (ERROR PHILOSOPHY: Detect |
//|     -> Validate -> Handle -> Recover -> Log -> Notify -> Continue/      |
//|     Shutdown) dan Section 18 (ERROR STATISTICS: Recovery Success/       |
//|     Failed). BUKAN hasil menyalin daftar eksplisit dari spec (belum     |
//|     ada), sehingga wajib direkonsiliasi ulang jika daftar resmi         |
//|     ditemukan di dokumen lain pada sesi berikutnya (lih. PELAJARAN      |
//|     Sesi 16 pada PROGRESS_LEDGER.md).                                   |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_ERRORENUM_MQH
#define TA_ERRORENUM_MQH

#include "../Common/TA_Namespace.mqh"

//+------------------------------------------------------------------------+
//| SECTION 1 - ERROR CATEGORY (ERROR_HANDLING_SPEC Section 4)              |
//+------------------------------------------------------------------------+
// 14 Kategori, disalin apa adanya sesuai urutan Section 4 dokumen spec.
// Kategori BUKAN Module: satu Module (mis. GUI) selalu memakai kategori
// yang sama (GUI Error), tapi satu kategori generik (mis. Validation Error)
// bisa dipakai lintas banyak Module (lih. Section 9 - VALIDATION ERROR).

enum ENUM_TA_ERROR_CATEGORY
{
   TA_ERROR_CATEGORY_APPLICATION = 0,  // Application Error
   TA_ERROR_CATEGORY_CONFIGURATION,    // Configuration Error
   TA_ERROR_CATEGORY_SERVICE,          // Service Error
   TA_ERROR_CATEGORY_GUI,              // GUI Error
   TA_ERROR_CATEGORY_DRAWING,          // Drawing Error
   TA_ERROR_CATEGORY_WORKSPACE,        // Workspace Error
   TA_ERROR_CATEGORY_MARKET,           // Market Error
   TA_ERROR_CATEGORY_TRADE,            // Trade Error
   TA_ERROR_CATEGORY_PLUGIN,           // Plugin Error
   TA_ERROR_CATEGORY_MEMORY,           // Memory Error
   TA_ERROR_CATEGORY_PERFORMANCE,      // Performance Error
   TA_ERROR_CATEGORY_NETWORK,          // Network Error
   TA_ERROR_CATEGORY_VALIDATION,       // Validation Error
   TA_ERROR_CATEGORY_UNEXPECTED        // Unexpected Error (fallback wajib, Rule 2 - dilarang mengabaikan Error)
};

//+------------------------------------------------------------------------+
//| SECTION 2 - RECOVERY ACTION (ERROR_HANDLING_SPEC Section 10)            |
//+------------------------------------------------------------------------+
// Daftar strategi Recovery yang didukung Framework. Dipilih berdasarkan
// Severity (Section 5/6) oleh pemanggil Global Error Manager (Task lanjutan,
// BELUM diimplementasikan di Task 106 -- lihat catatan header file ini).

enum ENUM_TA_ERROR_RECOVERY_ACTION
{
   TA_RECOVERY_ACTION_NONE = 0,        // Belum/tidak ada aksi recovery (default awal, mis. Severity TRACE/DEBUG/INFO/NOTICE).
   TA_RECOVERY_ACTION_RETRY,           // Retry
   TA_RECOVERY_ACTION_FALLBACK,        // Fallback
   TA_RECOVERY_ACTION_DEFAULT_VALUE,   // Default Value
   TA_RECOVERY_ACTION_ROLLBACK,        // Rollback
   TA_RECOVERY_ACTION_IGNORE,          // Ignore (Jika Aman)
   TA_RECOVERY_ACTION_DISABLE_MODULE,  // Disable Module
   TA_RECOVERY_ACTION_RESTART_MODULE,  // Restart Module
   TA_RECOVERY_ACTION_RESTART_SERVICE, // Restart Service
   TA_RECOVERY_ACTION_RESTART_WORKSPACE,// Restart Workspace
   TA_RECOVERY_ACTION_SAFE_SHUTDOWN    // Safe Shutdown
};

//+------------------------------------------------------------------------+
//| SECTION 3 - ERROR STATUS (SIKLUS HIDUP ERROR, lih. Catatan Cakupan)     |
//+------------------------------------------------------------------------+
// Merepresentasikan posisi sebuah Error dalam alur Section 3 (ERROR
// PHILOSOPHY) dan Section 13 (ERROR PROPAGATION), untuk keperluan
// ERROR STATISTICS (Section 18: Recovery Success/Failed, Crash Count, dst.)
// oleh Global Error Manager pada Task lanjutan.

enum ENUM_TA_ERROR_STATUS
{
   TA_ERROR_STATUS_NEW = 0,      // Baru dibuat (TA_MakeError), belum diproses Global Error Manager.
   TA_ERROR_STATUS_HANDLING,     // Sedang diproses: Validate -> Handle (Section 3) berjalan.
   TA_ERROR_STATUS_RECOVERED,    // Recovery berhasil, Framework lanjut aman (Rule 7).
   TA_ERROR_STATUS_UNRECOVERABLE,// Recovery gagal/tidak tersedia -- kandidat Safe Shutdown (Rule 8).
   TA_ERROR_STATUS_IGNORED       // Sengaja diabaikan karena aman (TA_RECOVERY_ACTION_IGNORE), BUKAN Silent Failure
                                  // (tetap tercatat di Log dan Statistics, hanya tidak butuh Recovery lanjutan).
};

#endif // TA_ERRORENUM_MQH
