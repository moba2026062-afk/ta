//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : TA_StringUtil.mqh                                            |
//| Module   : 00_Foundation/Utility                                        |
//| Task     : 105 - Utilities (String Utility)                             |
//| Purpose  : Fungsi bantu string generik lintas-Layer (trim, split, join, |
//|            padding, perbandingan) agar Module lain tidak menduplikasi   |
//|            logika string manipulation-nya sendiri-sendiri (CODING_     |
//|            STANDARD.md Section 8 & 18 - hindari duplikasi/magic value). |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| Depends On :                                                           |
//|     Source/00_Foundation/Common/TA_Namespace.mqh   (Task 102)           |
//|     Source/00_Foundation/Types/TA_BaseTypes.mqh     (Task 103)          |
//|                                                                         |
//| Cakupan (D22 - Domain Engine adalah Owner mutlak datanya) :             |
//|     File ini HANYA memuat fungsi string generik non-domain. Fungsi      |
//|     format string yang butuh pengetahuan domain (mis. format label     |
//|     Order Block, format Signal Card) WAJIB dibuat di module pemiliknya  |
//|     masing-masing, bukan di sini.                                      |
//|                                                                         |
//| Catatan Ketergantungan Spek :                                           |
//|     CODING_STANDARD.md / PROJECT_STRUCTURE_SPEC.md Section 24 hanya     |
//|     menyebutkan folder Utility/ (String, Math, Array) tanpa signature   |
//|     fungsi rinci. Signature pada file ini disusun mengikuti pola        |
//|     penamaan TA_Namespace.mqh Section 2/3 dan kebutuhan umum Framework  |
//|     (dipakai oleh Task 106 Error System dan Task 107 Logger). Wajib     |
//|     direkonsiliasi bila spec teknis Utility yang lebih rinci ditemukan. |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_STRINGUTIL_MQH
#define TA_STRINGUTIL_MQH

#include "../Common/TA_Namespace.mqh"
#include "../Types/TA_BaseTypes.mqh"

//+------------------------------------------------------------------------+
//| SECTION 1 - PEMERIKSAAN STRING KOSONG / WHITESPACE                      |
//+------------------------------------------------------------------------+

bool TA_StringIsEmpty(const string value)
{
   return (StringLen(value) == 0);
}

bool TA_StringIsEmptyOrWhitespace(const string value)
{
   int len = StringLen(value);
   if(len == 0)
      return true;

   for(int i = 0; i < len; i++)
   {
      ushort ch = StringGetCharacter(value, i);
      // Space (0x20), Tab (0x09), CR (0x0D), LF (0x0A).
      if(ch != 0x20 && ch != 0x09 && ch != 0x0D && ch != 0x0A)
         return false;
   }
   return true;
}

//+------------------------------------------------------------------------+
//| SECTION 2 - TRIM                                                        |
//+------------------------------------------------------------------------+
// StringTrimLeft/StringTrimRight bawaan MQL5 memodifikasi variabel by
// reference dan mengembalikan int (panjang baru), bukan string baru
// sehingga rawan salah pakai. Wrapper di bawah selalu mengembalikan
// string baru tanpa mengubah argumen asal (predictable, side-effect free).

string TA_StringTrimLeft(const string value)
{
   string result = value;
   StringTrimLeft(result);
   return result;
}

string TA_StringTrimRight(const string value)
{
   string result = value;
   StringTrimRight(result);
   return result;
}

string TA_StringTrim(const string value)
{
   string result = value;
   StringTrimLeft(result);
   StringTrimRight(result);
   return result;
}

//+------------------------------------------------------------------------+
//| SECTION 3 - PENCARIAN / PERBANDINGAN                                    |
//+------------------------------------------------------------------------+

bool TA_StringContains(const string haystack, const string needle)
{
   if(TA_StringIsEmpty(needle))
      return true;
   return (StringFind(haystack, needle) >= 0);
}

bool TA_StringStartsWith(const string value, const string prefix)
{
   int prefix_len = StringLen(prefix);
   if(prefix_len == 0)
      return true;
   if(StringLen(value) < prefix_len)
      return false;
   return (StringFind(value, prefix) == 0);
}

bool TA_StringEndsWith(const string value, const string suffix)
{
   int value_len  = StringLen(value);
   int suffix_len = StringLen(suffix);
   if(suffix_len == 0)
      return true;
   if(value_len < suffix_len)
      return false;
   return (StringSubstr(value, value_len - suffix_len) == suffix);
}

bool TA_StringEqualsIgnoreCase(const string a, const string b)
{
   string lower_a = a;
   string lower_b = b;
   StringToLower(lower_a);
   StringToLower(lower_b);
   return (lower_a == lower_b);
}

//+------------------------------------------------------------------------+
//| SECTION 4 - PADDING                                                     |
//+------------------------------------------------------------------------+
// Dipakai untuk perataan tampilan teks tabular (mis. Dashboard label,
// Debug Panel Task 1002) sebelum GUI Framework (Phase 03) menyediakan
// mekanisme kolom/grid layout sendiri.

string TA_StringPadLeft(const string value, const int total_length, const ushort pad_char = ' ')
{
   int current_len = StringLen(value);
   if(current_len >= total_length)
      return value;

   string pad = "";
   for(int i = 0; i < (total_length - current_len); i++)
      pad += ShortToString(pad_char);

   return (pad + value);
}

string TA_StringPadRight(const string value, const int total_length, const ushort pad_char = ' ')
{
   int current_len = StringLen(value);
   if(current_len >= total_length)
      return value;

   string result = value;
   for(int i = 0; i < (total_length - current_len); i++)
      result += ShortToString(pad_char);

   return result;
}

//+------------------------------------------------------------------------+
//| SECTION 5 - SPLIT / JOIN                                                |
//+------------------------------------------------------------------------+

int TA_StringSplit(const string value, const ushort separator, string &out_parts[])
{
   ArrayFree(out_parts);
   if(TA_StringIsEmpty(value))
      return 0;

   return StringSplit(value, separator, out_parts);
}

string TA_StringJoin(const string &parts[], const string separator)
{
   int count = ArraySize(parts);
   if(count == 0)
      return "";

   string result = parts[0];
   for(int i = 1; i < count; i++)
      result += separator + parts[i];

   return result;
}

//+------------------------------------------------------------------------+
//| SECTION 6 - FORMAT NUMERIK GENERIK                                      |
//+------------------------------------------------------------------------+
// Format harga/angka DENGAN digit presisi eksplisit (bukan bergantung
// default DoubleToString locale terminal). Format harga BERBASIS SYMBOL
// (mis. otomatis ambil _Digits) BUKAN tanggung jawab file ini -- itu
// domain Market Module (Phase 06) yang tahu SSymbolInfo/Digits per-symbol.

string TA_StringFormatDouble(const double value, const int digits)
{
   return DoubleToString(value, digits);
}

string TA_StringFormatInt(const long value, const int min_digits = 0)
{
   string result = IntegerToString(value);
   if(min_digits <= 0)
      return result;

   bool negative = (StringFind(result, "-") == 0);
   string digits_only = negative ? StringSubstr(result, 1) : result;
   string padded = TA_StringPadLeft(digits_only, min_digits, '0');

   return (negative ? ("-" + padded) : padded);
}

#endif // TA_STRINGUTIL_MQH
