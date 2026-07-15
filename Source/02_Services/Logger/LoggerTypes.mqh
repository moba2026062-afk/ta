//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : LoggerTypes.mqh                                              |
//| Module   : 02_Services/Logger                                           |
//| Task     : 107 - Logger (Async Queue Logger)                            |
//| Purpose  : Tipe data khusus Module Logger -- ENUM_TA_LOG_CATEGORY       |
//|            (LOGGING_SPEC Section 4), ENUM_TA_LOG_ROTATION_POLICY        |
//|            (Section 15), dan SLogEntry sebagai Data Contract TUNGGAL    |
//|            satu baris Log (Section 6 - LOG MESSAGE FORMAT).             |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| Depends On (Spec) :                                                     |
//|     LOGGING_SPEC.md v1.2  Section 4  (LOG CATEGORY)                     |
//|     LOGGING_SPEC.md v1.2  Section 6  (LOG MESSAGE FORMAT)                |
//|     LOGGING_SPEC.md v1.2  Section 15 (LOG ROTATION)                     |
//|                                                                         |
//| Depends On (Code) :                                                     |
//|     Source/00_Foundation/Common/TA_Namespace.mqh   (Task 102)           |
//|     Source/00_Foundation/Types/TA_BaseTypes.mqh     (Task 103)          |
//|     Source/00_Foundation/Types/TA_GlobalEnum.mqh    (Task 103, 8 Level) |
//|                                                                         |
//| Catatan Cakupan -- FIELD "THREAD" (Section 6) :                         |
//|     MQL5 tidak memiliki model multi-thread yang dapat di-introspeksi    |
//|     runtime (satu instance EA/Indicator berjalan sekuensial per         |
//|     OnTick/OnTimer/OnChartEvent -- bukan konkuren). Field 'thread' TETAP|
//|     disediakan sesuai Section 6 (untuk parity format dan korelasi bila  |
//|     kelak Framework berjalan multi-chart/multi-instance), diisi dengan  |
//|     ChartID() instance pemanggil sebagai proxy "thread context", BUKAN  |
//|     thread OS asli. Didokumentasikan eksplisit agar tidak disalahartikan|
//|     sebagai thread ID sungguhan pada audit berikutnya.                  |
//|                                                                         |
//| Catatan Cakupan -- FIELD "MEMORY USAGE" & "CPU USAGE" (Section 6) :     |
//|     MQL5 tidak menyediakan API native untuk memory/CPU usage per-proses |
//|     EA (hanya TerminalInfoInteger(TERMINAL_MEMORY_*) yang levelnya      |
//|     Terminal, bukan per-modul). Kedua field TETAP ada di SLogEntry demi |
//|     kepatuhan format Section 6, namun pengisian NILAI AKURAT didelegasikan|
//|     ke Diagnostics Service (Task 109, PERFORMANCE_SPEC.md) yang memiliki|
//|     akses sampling performa -- CLogger.mqh (Task 107) hanya meneruskan  |
//|     nilai yang DIBERIKAN caller (default 0 bila tidak diisi), TIDAK     |
//|     mengukur sendiri (di luar tanggung jawab Logger, mencegah Logger    |
//|     menjadi god-object). WAJIB direkonsiliasi ulang saat Task 109 aktif.|
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_LOGGER_TYPES_MQH
#define TA_LOGGER_TYPES_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"
#include "../../00_Foundation/Types/TA_BaseTypes.mqh"
#include "../../00_Foundation/Types/TA_GlobalEnum.mqh"

//+------------------------------------------------------------------------+
//| SECTION 1 - LOG CATEGORY (LOGGING_SPEC Section 4)                       |
//+------------------------------------------------------------------------+
// 19 Kategori, disalin apa adanya sesuai urutan Section 4 dokumen spec.
// Category BUKAN Module: satu Category (mis. TA_LOG_CATEGORY_GUI) dipakai
// bersama oleh seluruh Module di Layer 04_GUI (pola sama dengan
// ENUM_TA_ERROR_CATEGORY, TA_ErrorEnum.mqh Task 106).

enum ENUM_TA_LOG_CATEGORY
{
   TA_LOG_CATEGORY_APPLICATION = 0,  // Application
   TA_LOG_CATEGORY_FRAMEWORK,        // Framework
   TA_LOG_CATEGORY_SERVICE,          // Service
   TA_LOG_CATEGORY_WORKSPACE,        // Workspace
   TA_LOG_CATEGORY_CONFIGURATION,    // Configuration
   TA_LOG_CATEGORY_GUI,              // GUI
   TA_LOG_CATEGORY_DRAWING,          // Drawing
   TA_LOG_CATEGORY_CHART,            // Chart
   TA_LOG_CATEGORY_MARKET,           // Market
   TA_LOG_CATEGORY_DOMAIN,           // Domain
   TA_LOG_CATEGORY_TRADING,          // Trading
   TA_LOG_CATEGORY_DASHBOARD,        // Dashboard
   TA_LOG_CATEGORY_PLUGIN,           // Plugin
   TA_LOG_CATEGORY_AI,               // AI
   TA_LOG_CATEGORY_PERFORMANCE,      // Performance
   TA_LOG_CATEGORY_SECURITY,         // Security
   TA_LOG_CATEGORY_TESTING,          // Testing
   TA_LOG_CATEGORY_AUDIT,            // Audit
   TA_LOG_CATEGORY_SYSTEM            // System
};

//+------------------------------------------------------------------------+
//| SECTION 2 - LOG ROTATION POLICY (LOGGING_SPEC Section 15)               |
//+------------------------------------------------------------------------+
// Hanya DAILY yang diimplementasikan penuh di Task 107 (lih. Catatan
// Cakupan LoggerConstants.mqh Section 4). WEEKLY/MONTHLY disediakan di
// enum untuk kelengkapan kontrak (agar LoggerConfiguration.mqh Task 108
// tidak perlu menunggu enum baru), namun CLogger.mqh akan menolak
// (fallback ke DAILY + log WARNING) bila diberi nilai yang belum
// diimplementasikan -- lihat CLogger::Init().

enum ENUM_TA_LOG_ROTATION_POLICY
{
   TA_LOG_ROTATION_DAILY = 0,  // Diimplementasikan penuh (Task 107).
   TA_LOG_ROTATION_WEEKLY,     // BELUM diimplementasikan (Spec Debt, Task lanjutan).
   TA_LOG_ROTATION_MONTHLY     // BELUM diimplementasikan (Spec Debt, Task lanjutan).
};

//+------------------------------------------------------------------------+
//| SECTION 3 - SLogEntry : LOG MESSAGE CONTRACT (LOGGING_SPEC Section 6)   |
//+------------------------------------------------------------------------+
// Urutan field SENGAJA mengikuti urutan penyebutan di Section 6 (Log ID ->
// Timestamp -> Level -> Category -> Module -> Function -> Message ->
// Context -> Thread -> Execution Time -> Memory Usage -> CPU Usage ->
// Version -> Session ID), pola sama dengan SError (TA_ErrorContract.mqh
// Task 106) agar mudah diaudit silang baris demi baris terhadap spec.

struct SLogEntry
{
   ulong                log_id;             // Diisi CLogger (sequence internal, lih. CLogger::NextLogId()).
   TATime               timestamp;          // Waktu SERVER (TimeCurrent), bukan waktu lokal.
   ENUM_TA_LOG_LEVEL    level;              // 8 Level (TA_GlobalEnum.mqh Section 2, selaras Sesi 34).
   ENUM_TA_LOG_CATEGORY category;           // Section 1 di atas.
   string               module;             // Nama Module/Service sumber Log (selaras SModuleInfo.name).
   string               function;           // Konvensi: __FUNCTION__ MQL5 bawaan (selaras SError.source, Task 106).
   string               message;            // Pesan singkat. Rule 4 (Section 21): dilarang memuat Password/Data
                                             // Sensitif -- lih. TA_LoggerSanitizeMessage() (CLogger.mqh) sebagai
                                             // lapisan pertahanan tambahan, BUKAN pengganti disiplin pemanggil.
   string               context;            // Detail tambahan opsional (mis. parameter fungsi, state ringkas).
   ulong                thread;             // Proxy ChartID() -- lih. Catatan Cakupan header file ini.
   double               execution_time_ms;  // Opsional, default 0. Diisi caller (mis. Performance Log Section 12).
   ulong                memory_usage_kb;    // Opsional, default 0. Lih. Catatan Cakupan header file ini.
   double               cpu_usage_percent;  // Opsional, default 0. Lih. Catatan Cakupan header file ini.
   string               version;            // TA_FRAMEWORK_VERSION (TA_Namespace.mqh) saat Log dibuat.
   string               session_id;         // Diisi CLogger::Init() sekali per siklus hidup (lih. LoggerConstants.mqh
                                             // Section 6), sama untuk seluruh Entry dalam satu sesi Framework.

   //+---------------------------------------------------------------------+
   //| Reset() : kembalikan ke kondisi kosong yang aman (pola SError).      |
   //+---------------------------------------------------------------------+
   void Reset()
   {
      log_id             = 0;
      timestamp           = 0;
      level               = TA_LOG_LEVEL_TRACE;
      category            = TA_LOG_CATEGORY_SYSTEM;
      module              = "";
      function            = "";
      message             = "";
      context             = "";
      thread              = 0;
      execution_time_ms   = 0.0;
      memory_usage_kb     = 0;
      cpu_usage_percent   = 0.0;
      version             = "";
      session_id          = "";
   }

   //+---------------------------------------------------------------------+
   //| IsValid() : Rule 5/6 (Section 21) -- wajib Timestamp dan Module.     |
   //+---------------------------------------------------------------------+
   bool IsValid() const
   {
      if(timestamp <= 0)
         return false;
      if(StringLen(module) == 0)
         return false;
      return true;
   }
};

#endif // TA_LOGGER_TYPES_MQH
