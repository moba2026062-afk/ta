//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : TA_ErrorCode.mqh                                             |
//| Module   : 00_Foundation/Error                                          |
//| Task     : 106 - Error System (Contract & Code Standard)                |
//| Purpose  : Implementasi "Code Standard" (ERROR_HANDLING_SPEC Section 8) |
//|            -- format Error Code seragam MODULE-NUMBER (mis. "GUI-001") |
//|            beserta konstanta kode Module resmi yang sudah eksis di     |
//|            contoh spec (GUI, DRAW, TRADE, WORKSPACE, PLUGIN, EVENT,    |
//|            CONFIG, PERFORMANCE), agar Module lain tidak mengarang      |
//|            singkatan sendiri secara tidak konsisten.                   |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| Depends On (Spec) :                                                     |
//|     ERROR_HANDLING_SPEC.md v1.2  Section 8 (ERROR CODE STANDARD)        |
//|                                                                         |
//| Depends On (Code) :                                                     |
//|     Source/00_Foundation/Common/TA_Namespace.mqh    (Task 102)          |
//|     Source/00_Foundation/Utility/TA_StringUtil.mqh  (Task 105)          |
//|                                                                         |
//| Catatan Cakupan :                                                       |
//|     Spec Section 8 menulis format sebagai "MODULE-CATEGORY-NUMBER" tapi |
//|     SELURUH 8 contoh yang diberikan (GUI-001, DRAW-021, TRADE-110,      |
//|     WORKSPACE-005, PLUGIN-015, EVENT-008, CONFIG-002, PERFORMANCE-001)  |
//|     hanya memuat DUA segmen (MODULE-NUMBER). Diinterpretasikan bahwa    |
//|     segmen "MODULE" pada contoh SEKALIGUS berperan sebagai identitas    |
//|     Category/Module (Section 4 Category umumnya 1:1 dengan Module      |
//|     pemilik, mis. GUI Error <-> Module GUI, Trade Error <-> Module      |
//|     Trading) -- BUKAN tiga segmen terpisah. Helper di bawah karena itu  |
//|     mengikuti pola 2-segmen yang benar-benar dicontohkan (SSOT lebih   |
//|     kuat daripada satu kalimat definisi), bukan pola 3-segmen yang     |
//|     tidak pernah dicontohkan. WAJIB direkonsiliasi ulang bila User      |
//|     mengonfirmasi format 3-segmen memang dimaksudkan (lih. PELAJARAN   |
//|     Sesi 16).                                                          |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_ERRORCODE_MQH
#define TA_ERRORCODE_MQH

#include "../Common/TA_Namespace.mqh"
#include "../Utility/TA_StringUtil.mqh"

//+------------------------------------------------------------------------+
//| SECTION 1 - KONSTANTA KODE MODULE (CONTOH RESMI SECTION 8)              |
//+------------------------------------------------------------------------+
// Hanya memuat kode Module yang SUDAH dicontohkan eksplisit di spec.
// Module lain (mis. Domain Engine per-engine: OB, FVG, dst.) WAJIB
// menambah konstanta kodenya sendiri di <ModuleName>Constants.mqh milik
// module tersebut (pola sama dengan D22/Task 104 Section CATATAN CAKUPAN),
// BUKAN ditambahkan di sini, supaya file Foundation ini tidak menjadi
// SSOT tunggal yang terus membengkak untuk seluruh 15 Module Framework.

#define TA_ERROR_MODULE_GUI          "GUI"
#define TA_ERROR_MODULE_DRAWING      "DRAW"
#define TA_ERROR_MODULE_TRADE        "TRADE"
#define TA_ERROR_MODULE_WORKSPACE    "WORKSPACE"
#define TA_ERROR_MODULE_PLUGIN       "PLUGIN"
#define TA_ERROR_MODULE_EVENT        "EVENT"
#define TA_ERROR_MODULE_CONFIG       "CONFIG"
#define TA_ERROR_MODULE_PERFORMANCE  "PERFORMANCE"

//+------------------------------------------------------------------------+
//| SECTION 2 - FORMATTER ERROR CODE                                       |
//+------------------------------------------------------------------------+
// Menghasilkan string "MODULE-NNN" (default 3 digit, zero-padded, selaras
// SELURUH contoh Section 8 yang memakai 3 digit: 001, 021, 110, 005, 015,
// 008, 002, 001). Parameter digits dibuat dapat diubah (bukan hardcode 3)
// untuk berjaga-jaga Module dengan >999 kode error di masa depan, tanpa
// perlu mengubah signature fungsi ini.

string TA_ErrorCodeFormat(const string module_code, const int number, const int digits = 3)
{
   TA_ASSERT(number >= 0, "TA_ErrorCodeFormat: number tidak boleh negatif");
   return module_code + "-" + TA_StringFormatInt(number, digits);
}

//+------------------------------------------------------------------------+
//| SECTION 3 - VALIDATOR FORMAT (DEV MODE / LINTER)                        |
//+------------------------------------------------------------------------+
// Pemeriksaan ringan bahwa sebuah string Error Code mengikuti pola
// "MODULE-NNN" (module_code non-kosong, dipisah satu '-', angka valid).
// TIDAK memeriksa keunikan lintas Framework (Section 8: "Error Code harus
// unik") -- keunikan lintas Module hanya bisa ditegakkan oleh registry
// terpusat di Global Error Manager (Task lanjutan) atau Tools/Linter
// (Task 1804), bukan oleh fungsi stateless ini.

bool TA_ErrorCodeIsValidFormat(const string error_code)
{
   int sep = StringFind(error_code, "-");
   if(sep <= 0 || sep == StringLen(error_code) - 1)
      return false;

   string number_part = StringSubstr(error_code, sep + 1);
   if(StringLen(number_part) == 0)
      return false;

   for(int i = 0; i < StringLen(number_part); i++)
   {
      ushort ch = StringGetCharacter(number_part, i);
      if(ch < '0' || ch > '9')
         return false;
   }
   return true;
}

#endif // TA_ERRORCODE_MQH
