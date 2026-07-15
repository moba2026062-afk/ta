//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : TA_VersionInfo.mqh                                           |
//| Module   : 00_Foundation/Version                                        |
//| Task     : 111 - Version Manager                                        |
//| Purpose  : Implementasi SVersionInfo & Compatibility Check berbasis     |
//|            Semantic Versioning (SemVer) terstandar.                     |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| Depends On (Spec) :                                                     |
//|     DATA_CONTRACT_SPEC.md       Section 25 (VERSIONING)                 |
//|     PROJECT_STRUCTURE_SPEC.md   Section 28 (VERSIONING)                 |
//|                                                                         |
//| Depends On (Code) :                                                     |
//|     Source/00_Foundation/Common/TA_Namespace.mqh (Task 102)             |
//|     Source/00_Foundation/Types/TA_BaseTypes.mqh   (Task 103)            |
//|     Source/00_Foundation/Utility/TA_StringUtil.mqh(Task 105)            |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_VERSION_INFO_MQH
#define TA_VERSION_INFO_MQH

#include "../Common/TA_Namespace.mqh"
#include "../Types/TA_BaseTypes.mqh"
#include "../Utility/TA_StringUtil.mqh"

//+------------------------------------------------------------------------+
//| SECTION 1 - SVersionInfo : SEMANTIC VERSION CONTRACT                    |
//+------------------------------------------------------------------------+

struct SVersionInfo
{
   int    major;              // Breaking changes (Major)
   int    minor;              // New backward-compatible features (Minor)
   int    patch;              // Backward-compatible bug fixes (Patch)
   string label;              // Label tambahan, misal "alpha", "beta", "rc1"

   void Reset()
   {
      major = 0;
      minor = 0;
      patch = 0;
      label = "";
   }

   string ToString() const
   {
      string ver = StringFormat("%d.%d.%d", major, minor, patch);
      if(StringLen(label) > 0)
         ver += "-" + label;
      return ver;
   }
};

//+------------------------------------------------------------------------+
//| SECTION 2 - HELPER PARSING DAN PERBANDINGAN                            |
//+------------------------------------------------------------------------+

// Mengurai string versi (misal "1.2.3-beta") menjadi struct SVersionInfo
bool TA_VersionParse(const string version_str, SVersionInfo &out_info)
{
   out_info.Reset();
   string clean_str = TA_StringTrim(version_str);
   if(TA_StringIsEmpty(clean_str))
      return false;

   // Pisahkan label rilis jika ada tanda "-"
   string main_ver = clean_str;
   int dash_idx = StringFind(clean_str, "-");
   if(dash_idx > 0)
   {
      main_ver = StringSubstr(clean_str, 0, dash_idx);
      out_info.label = StringSubstr(clean_str, dash_idx + 1);
   }

   // Pisahkan major.minor.patch
   string parts[];
   int num_parts = TA_StringSplit(main_ver, '.', parts);
   if(num_parts < 2)
      return false; // Minimal harus ada Major dan Minor

   out_info.major = (int)StringToInteger(parts[0]);
   out_info.minor = (int)StringToInteger(parts[1]);
   out_info.patch = (num_parts > 2) ? (int)StringToInteger(parts[2]) : 0;

   return true;
}

// Membandingkan dua versi (SemVer)
// Returns:
//   1  jika v1 > v2
//   -1 jika v1 < v2
//   0  jika v1 == v2
int TA_VersionCompare(const SVersionInfo &v1, const SVersionInfo &v2)
{
   if(v1.major != v2.major)
      return (v1.major > v2.major) ? 1 : -1;

   if(v1.minor != v2.minor)
      return (v1.minor > v2.minor) ? 1 : -1;

   if(v1.patch != v2.patch)
      return (v1.patch > v2.patch) ? 1 : -1;

   // Perbandingan label rilis sederhana (label kosong dianggap rilis final -> lebih tinggi dari pre-release)
   if(StringLen(v1.label) == 0 && StringLen(v2.label) > 0)
      return 1;
   if(StringLen(v1.label) > 0 && StringLen(v2.label) == 0)
      return -1;

   return StringCompare(v1.label, v2.label);
}

//+------------------------------------------------------------------------+
//| SECTION 3 - COMPATIBILITY CHECK                                         |
//+------------------------------------------------------------------------+
// Memeriksa apakah versi saat ini (current) kompatibel dengan versi yang
// diminta (required). Aturan kecocokan:
// 1. Major version harus sama persis (Breaking change jika berbeda).
// 2. Minor version saat ini harus lebih besar atau sama dengan required minor.

bool TA_VersionIsCompatible(const SVersionInfo &current, const SVersionInfo &required)
{
   // Major version mismatch
   if(current.major != required.major)
      return false;

   // Current minor version is too low
   if(current.minor < required.minor)
      return false;

   return true;
}

bool TA_VersionIsCompatibleString(const string current_str, const string required_str)
{
   SVersionInfo current, required;
   if(!TA_VersionParse(current_str, current) || !TA_VersionParse(required_str, required))
      return false;

   return TA_VersionIsCompatible(current, required);
}

#endif // TA_VERSION_INFO_MQH
