//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : TA_Namespace.mqh                                             |
//| Module   : 00_Foundation/Common                                         |
//| Task     : 102 - Namespace                                              |
//| Purpose  : Deklarasi Namespace resmi TA_ dan prefix penamaan            |
//|            C / I / S / ENUM_ untuk seluruh TradeAssistant Framework.    |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| Depends On (Spec) :                                                     |
//|     CODING_STANDARD.md   Section 8  (Naming Convention)                 |
//|     PROJECT_STRUCTURE_SPEC.md       (Source Structure, ARCHITECTURE LOCK)|
//|     IMPLEMENTATION_ROADMAP.md       (Task 102, Phase 01 - Foundation)   |
//|                                                                         |
//| Catatan :                                                               |
//|     MQL5 tidak memiliki mekanisme "namespace" penuh seperti C++/C#.     |
//|     Oleh karena itu, isolasi nama resmi Framework dicapai melalui       |
//|     kombinasi:                                                          |
//|       1. Prefix wajib TA_ pada seluruh Global Constant dan Macro.       |
//|       2. Prefix Tipe (C/I/S/ENUM_) pada seluruh Class/Interface/        |
//|          Struct/Enumeration.                                            |
//|       3. Include Guard unik per file (lihat Section 3 di bawah).        |
//|     File ini adalah SSOT (Single Source of Truth) untuk seluruh aturan  |
//|     penamaan tersebut dalam bentuk kode terkompilasi (bukan hanya       |
//|     dokumentasi), sehingga file lain dapat #include file ini untuk      |
//|     mendapatkan akses ke definisi identitas Framework.                  |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_NAMESPACE_MQH
#define TA_NAMESPACE_MQH

//+------------------------------------------------------------------------+
//| SECTION 1 - IDENTITAS FRAMEWORK                                        |
//+------------------------------------------------------------------------+
// Seluruh identitas resmi Framework wajib dirujuk dari sini, bukan
// di-hardcode ulang di file lain (mencegah drift versi/nama).

#define TA_FRAMEWORK_NAME     "TradeAssistant Framework"
#define TA_FRAMEWORK_PREFIX   "TA_"
#define TA_FRAMEWORK_VERSION  "0.1.0"     // Naik seiring Task 111 (Version Manager)

//+------------------------------------------------------------------------+
//| SECTION 2 - ATURAN PREFIX PENAMAAN (CODING_STANDARD.md Section 8)      |
//+------------------------------------------------------------------------+
//
//   Kategori          Prefix        Contoh
//   -----------------------------------------------------------------
//   Class              C            CTrendEngine, CSignalEngine
//   Interface           I           ITrendEngine, ILogger, IEventBus
//   Structure           S           STrendSignal, SOrderBlock, SFVG
//   Enumeration       ENUM_         ENUM_TREND_STATE, ENUM_GUI_THEME
//   Global Constant    TA_          TA_MAX_SIGNAL, TA_DEFAULT_THEME
//   Macro              TA_          TA_ASSERT, TA_LOG
//   Namespace Prefix   TA_          (seluruh symbol global Framework)
//
// Aturan ini WAJIB dan tidak boleh disimpangi oleh Module manapun,
// termasuk Plugin pihak ketiga yang menggunakan Plugin SDK (Phase 12).
// Plugin WAJIB menggunakan prefix sendiri (non TA_) untuk symbol globalnya
// sendiri, agar tidak bertabrakan dengan symbol inti Framework.
//
// Tidak ada kode eksekusi pada Section ini: aturan ini ditegakkan melalui
// Code Review dan Tools/Linter (Task 1804), bukan oleh compiler MQL5.

//+------------------------------------------------------------------------+
//| SECTION 3 - STANDAR INCLUDE GUARD                                      |
//+------------------------------------------------------------------------+
// Pola wajib untuk seluruh file .mqh baru pada Framework ini:
//
//     #ifndef TA_<NAMA_FILE_UPPER_SNAKE>_MQH
//     #define TA_<NAMA_FILE_UPPER_SNAKE>_MQH
//     ... isi file ...
//     #endif // TA_<NAMA_FILE_UPPER_SNAKE>_MQH
//
// Contoh: file "TrendTypes.mqh" -> guard TA_TRENDTYPES_MQH
// Guard WAJIB diawali TA_ agar konsisten dengan Namespace Prefix Section 2,
// dan agar tidak bertabrakan dengan include guard Plugin pihak ketiga.

//+------------------------------------------------------------------------+
//| SECTION 4 - MAKRO UTILITAS DASAR                                       |
//+------------------------------------------------------------------------+
// Makro dasar yang boleh dipakai seluruh Layer sejak Task 102, sebelum
// Error System (Task 106) dan Logger (Task 107) aktif sepenuhnya.
// Implementasi penuh TA_ASSERT/TA_LOG (dengan Logger Service) akan
// dilengkapi ulang pada Task 106/107; definisi di bawah adalah fallback
// minimal agar Module Foundation lain (Task 103 dst.) tidak terblokir.

#ifndef TA_ASSERT
   #define TA_ASSERT(condition, message) \
      if(!(condition)) { Print(TA_FRAMEWORK_PREFIX, "ASSERT FAILED: ", message, \
                                " [", __FILE__, ":", __LINE__, "]"); }
#endif

#ifndef TA_LOG
   #define TA_LOG(message) \
      Print(TA_FRAMEWORK_PREFIX, message)
#endif

//+------------------------------------------------------------------------+
//| SECTION 5 - HELPER VALIDASI NAMESPACE (DEV MODE)                       |
//+------------------------------------------------------------------------+
// Fungsi bantu ringan untuk memverifikasi bahwa sebuah symbol name
// mematuhi prefix TA_. Dipakai oleh Tools/Linter (Task 1804) dan oleh
// Test Support (Task 115x) - bukan untuk dipanggil di hot path (OnTick).
bool TA_IsValidFrameworkConstantName(const string name)
{
   return (StringFind(name, TA_FRAMEWORK_PREFIX) == 0);
}

#endif // TA_NAMESPACE_MQH
