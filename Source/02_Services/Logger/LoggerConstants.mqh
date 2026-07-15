//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : LoggerConstants.mqh                                          |
//| Module   : 02_Services/Logger                                           |
//| Task     : 107 - Logger (Async Queue Logger)                            |
//| Purpose  : Konstanta khusus Module Logger (queue capacity, path         |
//|            penyimpanan, pemetaan Category -> Folder, default retensi).  |
//|            Mengikuti pola <ModuleName>Constants.mqh (PROJECT_STRUCTURE_ |
//|            SPEC.md Section 26) dan D22/Catatan Cakupan Task 104 -       |
//|            konstanta lintas-Layer generik TETAP di TA_GlobalConstant.mqh|
//|            (Task 104), file ini HANYA memuat konstanta milik Logger.    |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| Depends On (Spec) :                                                     |
//|     LOGGING_SPEC.md v1.2  Section 14 (LOG STORAGE)                      |
//|     LOGGING_SPEC.md v1.2  Section 15 (LOG ROTATION)                     |
//|     LOGGING_SPEC.md v1.2  Section 18 (LOG PERFORMANCE)                  |
//|     LOGGING_SPEC.md v1.2  Section 20 (LOG RETENTION)                    |
//|     ERROR_HANDLING_SPEC.md v1.2 Section 8 (ERROR CODE STANDARD)         |
//|                                                                         |
//| Depends On (Code) :                                                     |
//|     Source/00_Foundation/Common/TA_Namespace.mqh (Task 102)             |
//|                                                                         |
//| Catatan Cakupan -- PEMETAAN CATEGORY -> STORAGE FOLDER :                |
//|     LOGGING_SPEC.md Section 4 mendefinisikan 19 LOG CATEGORY, namun     |
//|     Section 14 (LOG STORAGE) hanya menyebut 9 folder fisik (Application,|
//|     Framework, Trading, Performance, Workspace, Plugin, Audit, Crash,   |
//|     Archive) -- BUKAN 1:1 dengan 19 Category. Spec tidak merinci        |
//|     pemetaan Category -> Folder secara eksplisit. Diinterpretasikan:    |
//|     Category yang namanya cocok langsung dengan nama folder (Application,|
//|     Workspace, Trading->"Trading" dari Category "Trading", Plugin,      |
//|     Performance, Audit) dipetakan langsung; SISANYA (Service,           |
//|     Configuration, GUI, Drawing, Chart, Market, Domain, Dashboard, AI,  |
//|     Security, Testing, System) dipetakan ke folder umum "Framework/"    |
//|     sebagai fallback aman. "Crash/" dan "Archive/" TIDAK dipakai oleh   |
//|     jalur Log biasa (Crash dipakai Crash Reporter - Task lanjutan,      |
//|     Archive dipakai hasil Rotation - Section 15). WAJIB direkonsiliasi  |
//|     ulang bila dokumen lebih rinci ditemukan (lih. PELAJARAN Sesi 16).  |
//|                                                                         |
//| Catatan Cakupan -- RETENTION DEFAULT :                                  |
//|     Section 20 hanya merinci retensi utk Application (30 Hari),         |
//|     Performance (14 Hari), Trade (365 Hari), Audit & Crash (Unlimited). |
//|     Kategori lain (Framework, Workspace, Plugin, dst.) TIDAK dirinci --  |
//|     diberi default TA_LOGGER_RETENTION_DEFAULT_DAYS (30 Hari, selaras   |
//|     Application sebagai kategori "paling umum") sebagai fallback aman,  |
//|     BUKAN diasumsikan Unlimited. Nilai final tetap tunduk pada          |
//|     CConfiguration (Task 108) begitu tersedia -- lihat LoggerConfiguration|
//|     .mqh Section 1 catatan wiring.                                      |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_LOGGER_CONSTANTS_MQH
#define TA_LOGGER_CONSTANTS_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"

//+------------------------------------------------------------------------+
//| SECTION 1 - ERROR CODE MODULE UNTUK LOGGER (ERROR_HANDLING_SPEC Sec. 8) |
//+------------------------------------------------------------------------+
// TA_ErrorCode.mqh (Task 106) SENGAJA hanya memuat 8 kode Module yang
// dicontohkan eksplisit di spec (belum termasuk LOGGER). Selaras Catatan
// Cakupan Task 104/106, kode Module milik Logger didefinisikan di sini,
// bukan menambah TA_ErrorCode.mqh milik Foundation.

#define TA_ERROR_MODULE_LOGGER   "LOGGER"

//+------------------------------------------------------------------------+
//| SECTION 2 - ASYNC QUEUE CAPACITY (LOGGING_SPEC Section 18)              |
//+------------------------------------------------------------------------+
// Ring Buffer in-memory berkapasitas tetap (bukan dynamic array yang bisa
// tumbuh tanpa batas) -- mencegah Log System membengkak memory saat Flush
// tertunda (mis. disk lambat), selaras Rule 8 (LOGGING_SPEC Section 21:
// "Logging tidak boleh mempengaruhi performa Framework"). Saat penuh,
// Entry TERLAMA dibuang (drop-oldest) dan dihitung via GetDroppedCount()
// (CLogger.mqh) -- bukan memblokir caller/OnTick untuk menunggu ruang.
// Nilai ini adalah DEFAULT implementasi, dapat di-override oleh
// SLoggerConfig.queue_capacity (LoggerConfiguration.mqh) begitu
// CConfiguration (Task 108) tersedia.

#define TA_LOGGER_QUEUE_CAPACITY_DEFAULT   2000

//+------------------------------------------------------------------------+
//| SECTION 3 - LOG STORAGE ROOT & FOLDER (LOGGING_SPEC Section 14)         |
//+------------------------------------------------------------------------+
// Path relatif terhadap direktori data MQL5/Files/ Terminal (FileOpen
// tanpa flag FILE_COMMON) -- BUKAN direktori Common/Files, karena Log
// per-instance Framework secara default dianggap milik satu Terminal/
// Account (selaras cakupan Workspace, WORKSPACE_SPEC.md). Root "Logs\\"
// wajib dibuat otomatis (Section 14: "Folder wajib dibuat otomatis"),
// lihat CLogger::EnsureDirectory().

#define TA_LOGGER_ROOT_FOLDER            "Logs"

#define TA_LOGGER_FOLDER_APPLICATION     "Application"
#define TA_LOGGER_FOLDER_FRAMEWORK       "Framework"
#define TA_LOGGER_FOLDER_TRADING         "Trading"
#define TA_LOGGER_FOLDER_PERFORMANCE     "Performance"
#define TA_LOGGER_FOLDER_WORKSPACE       "Workspace"
#define TA_LOGGER_FOLDER_PLUGIN          "Plugin"
#define TA_LOGGER_FOLDER_AUDIT           "Audit"
#define TA_LOGGER_FOLDER_CRASH           "Crash"      // Tidak dipakai jalur Log biasa, lih. Catatan Cakupan header.
#define TA_LOGGER_FOLDER_ARCHIVE         "Archive"    // Dipakai hasil Rotation (Section 15), bukan tulis langsung.

//+------------------------------------------------------------------------+
//| SECTION 4 - FILE FORMAT & ROTATION (LOGGING_SPEC Section 15)            |
//+------------------------------------------------------------------------+
// Daily Rotation adalah DEFAULT implementasi Task 107 (Weekly/Monthly
// belum diimplementasikan -- Spec Debt dicatat, kandidat Task lanjutan
// bila CConfiguration/LoggerConfiguration.mqh butuh opsi tsb). Nama file
// "YYYYMMDD.log" per Category Folder, selaras waktu SERVER (TimeCurrent),
// BUKAN waktu lokal (konsisten dengan TATime, TA_BaseTypes.mqh).

#define TA_LOGGER_FILE_EXTENSION         ".log"
#define TA_LOGGER_DATE_FORMAT_DIGITS     8   // "YYYYMMDD" = 8 digit.

//+------------------------------------------------------------------------+
//| SECTION 5 - RETENTION DEFAULT, SATUAN HARI (LOGGING_SPEC Section 20)    |
//+------------------------------------------------------------------------+

#define TA_LOGGER_RETENTION_APPLICATION_DAYS   30
#define TA_LOGGER_RETENTION_PERFORMANCE_DAYS   14
#define TA_LOGGER_RETENTION_TRADE_DAYS         365
#define TA_LOGGER_RETENTION_UNLIMITED_DAYS     0     // 0 = Unlimited (Audit, Crash). Lih. Section 20.
#define TA_LOGGER_RETENTION_DEFAULT_DAYS       30    // Fallback kategori yang tidak dirinci Section 20.

//+------------------------------------------------------------------------+
//| SECTION 6 - SESSION ID FORMAT                                          |
//+------------------------------------------------------------------------+
// Session ID (LOGGING_SPEC Section 6) mengidentifikasi satu siklus hidup
// Framework (dari Init() Logger sampai Shutdown()). Dibentuk dari
// TimeCurrent() (waktu server) + ChartID(), BUKAN GUID native (MQL5 tidak
// punya generator GUID bawaan) -- cukup unik untuk korelasi Log dalam satu
// Terminal/Account berjalan, bukan diklaim unik lintas-Terminal/mesin.

#define TA_LOGGER_SESSION_ID_PREFIX      "SESS-"

#endif // TA_LOGGER_CONSTANTS_MQH
