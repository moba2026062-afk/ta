//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : TA_GlobalEnum.mqh                                            |
//| Module   : 00_Foundation/Types                                          |
//| Task     : 103 - Core Types (Global Enum)                               |
//| Purpose  : Enumerasi dasar yang dipakai lintas Layer (Foundation s.d.   |
//|            Plugins), sehingga Module Domain/GUI/Trading tidak perlu    |
//|            mendefinisikan ulang enum status generik secara lokal.      |
//| Version  : 1.1 (Sesi 34 - ENUM_TA_LOG_LEVEL direkonsiliasi ke 8 Level  |
//|            selaras LOGGING_SPEC/ERROR_HANDLING_SPEC, lihat Section 2)  |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| Depends On :                                                           |
//|     Source/00_Foundation/Common/TA_Namespace.mqh (Task 102)             |
//|                                                                         |
//| Catatan Ketergantungan Spek :                                           |
//|     Enum spesifik domain (mis. ENUM_TREND_STATE milik Phase 07 - SMC,  |
//|     ENUM_GUI_THEME milik Phase 03 - GUI) TIDAK didefinisikan di file    |
//|     ini. File ini hanya memuat enum generik Foundation. Enum domain    |
//|     wajib didefinisikan di modul pemiliknya masing-masing (mengacu     |
//|     D22 - Domain Engine adalah Owner mutlak data miliknya) begitu      |
//|     spec teknis modul terkait diimplementasikan.                       |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_GLOBALENUM_MQH
#define TA_GLOBALENUM_MQH

#include "../Common/TA_Namespace.mqh"

//+------------------------------------------------------------------------+
//| SECTION 1 - KODE HASIL OPERASI (RESULT CODE)                            |
//+------------------------------------------------------------------------+
// Dipakai sebagai nilai balik generik fungsi internal Framework (BUKAN
// pengganti langsung return code MT5 native seperti trade_retcode).
// Tujuannya: satu kosakata sukses/gagal yang seragam lintas Layer.

enum ENUM_TA_RESULT
{
   TA_RESULT_SUCCESS = 0,          // Operasi berhasil penuh.
   TA_RESULT_FAILED,               // Operasi gagal, penyebab generik/tidak dikategorikan.
   TA_RESULT_INVALID_ARGUMENT,     // Parameter input tidak valid.
   TA_RESULT_NOT_INITIALIZED,      // Dipanggil sebelum modul/service diinisialisasi.
   TA_RESULT_ALREADY_INITIALIZED,  // Inisialisasi ganda dicegah.
   TA_RESULT_NOT_FOUND,            // Entity/objek/record yang dicari tidak ada.
   TA_RESULT_OUT_OF_RANGE,         // Index/kapasitas melampaui batas (lih. D6 - limit 10.000 objek).
   TA_RESULT_TIMEOUT,              // Operasi async/menunggu melewati batas waktu.
   TA_RESULT_UNSUPPORTED           // Fitur/branch belum/tidak didukung secara sengaja.
};

//+------------------------------------------------------------------------+
//| SECTION 2 - LEVEL LOG (FALLBACK, DILENGKAPI PENUH DI TASK 107)          |
//+------------------------------------------------------------------------+
// Selaras dengan TA_LOG fallback di TA_Namespace.mqh Section 4. Enum ini
// dipakai TA_LOG/TA_ASSERT versi penuh saat Logger Service (Task 107) aktif.
//
// REKONSILIASI (Sesi 34, Task 106 - Error System):
// Versi awal (Sesi 31, Task 103) hanya memuat 6 Level (TRACE, DEBUG, INFO,
// WARNING, ERROR, FATAL). Saat membaca penuh ERROR_HANDLING_SPEC.md untuk
// Task 106, ditemukan RECONCILIATION NOTE v1.0->v1.1 dokumen tersebut yang
// mewajibkan Error Severity selaras SATU-KE-SATU dengan LOGGING_SPEC.md
// Section 5 (LOG LEVEL) -- ARCHITECTURE LOCK, 8 Level, termasuk NOTICE
// (antara INFO dan WARNING) dan CRITICAL (antara ERROR dan FATAL).
// TA_LOG_LEVEL_NOTICE dan TA_LOG_LEVEL_CRITICAL ditambahkan di sini agar
// tidak terjadi Spec Debt berkelanjutan sebelum Task 107 (Logger) dimulai.
// Task 106 memakai ENUM_TA_LOG_LEVEL ini LANGSUNG sebagai tipe field
// Severity pada SError (lihat TA_ErrorContract.mqh) -- BUKAN enum duplikat
// terpisah -- agar penyelarasan 1:1 dijamin oleh compiler (satu enum
// dipakai bersama), bukan sekadar konvensi manual yang berisiko drift.

enum ENUM_TA_LOG_LEVEL
{
   TA_LOG_LEVEL_TRACE = 0,   // Detail eksekusi paling rinci, dimatikan di rilis.
   TA_LOG_LEVEL_DEBUG,       // Info diagnostik developer (aktif bila CONFIG_FRAMEWORK_DEV_MODE - D11).
   TA_LOG_LEVEL_INFO,        // Kejadian normal yang relevan untuk audit.
   TA_LOG_LEVEL_NOTICE,      // Ringkasan kondisi penting non-Error (ERROR_HANDLING_SPEC Section 6).
   TA_LOG_LEVEL_WARNING,     // Kondisi tidak ideal namun belum menggagalkan operasi.
   TA_LOG_LEVEL_ERROR,       // Operasi gagal, requires attention (Recovery + Log).
   TA_LOG_LEVEL_CRITICAL,    // Recovery + Alert + Diagnostic Snapshot (ERROR_HANDLING_SPEC Section 16).
   TA_LOG_LEVEL_FATAL        // Kegagalan tidak dapat dipulihkan, Framework wajib Safe Shutdown.
};

//+------------------------------------------------------------------------+
//| SECTION 3 - STATUS LIFECYCLE MODULE (SELARAS STATE MACHINE - D8)       |
//+------------------------------------------------------------------------+
// Status generik siklus hidup sebuah Module/Service di Service Container
// (Task 3xx). State Machine aplikasi penuh (Application Layer, D8) adalah
// state machine terpisah yang lebih kaya; enum ini khusus level Module.

enum ENUM_TA_MODULE_STATE
{
   TA_MODULE_STATE_UNREGISTERED = 0, // Belum didaftarkan ke Service Container.
   TA_MODULE_STATE_REGISTERED,       // Terdaftar, belum di-Initialize (lih. D10 - Plugin Register/Initialize terpisah).
   TA_MODULE_STATE_INITIALIZING,     // Sedang menjalankan urutan Initialize.
   TA_MODULE_STATE_READY,            // Siap dipakai (OnTick/OnEvent dapat diproses).
   TA_MODULE_STATE_DEGRADED,         // Aktif namun sebagian fungsi tidak tersedia (mis. dependency error non-fatal).
   TA_MODULE_STATE_SHUTTING_DOWN,    // Sedang menjalankan urutan Shutdown.
   TA_MODULE_STATE_SHUTDOWN          // Sudah berhenti sepenuhnya, resource dilepas.
};

//+------------------------------------------------------------------------+
//| SECTION 4 - SUMBER KEJADIAN (EVENT ORIGIN) UNTUK EVENT BUS (D3)        |
//+------------------------------------------------------------------------+
// Metadata generik "siapa yang menerbitkan event", dipakai IEventBus
// (Task 2xx) untuk keperluan trace/log, bukan untuk routing logic bisnis.

enum ENUM_TA_LAYER
{
   TA_LAYER_FOUNDATION = 0,
   TA_LAYER_CORE,
   TA_LAYER_SERVICE,
   TA_LAYER_GUI,
   TA_LAYER_DOMAIN,
   TA_LAYER_TRADING,
   TA_LAYER_CHART,
   TA_LAYER_DASHBOARD,
   TA_LAYER_AI,
   TA_LAYER_PLUGIN,
   TA_LAYER_TOOLS,
   TA_LAYER_TEST_SUPPORT
};

#endif // TA_GLOBALENUM_MQH
