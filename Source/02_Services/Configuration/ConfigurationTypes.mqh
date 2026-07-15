//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : ConfigurationTypes.mqh                                       |
//| Module   : 02_Services/Configuration                                    |
//| Task     : 108 - Configuration Service                                  |
//| Purpose  : Tipe data khusus Module Configuration -- ENUM_TA_CONFIG_LAYER|
//|            (CONFIGURATION_SPEC Section 4), ENUM_TA_CONFIG_CATEGORY      |
//|            (Section 5), dan SConfigEntry (Section 8 / DATA_CONTRACT_SPEC|
//|            Section 21) sebagai kontrak data konfigurasi resmi.          |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| Depends On (Spec) :                                                     |
//|     CONFIGURATION_SPEC.md v1.5 Section 4  (ENUM_CONFIG_LAYER)           |
//|     CONFIGURATION_SPEC.md v1.5 Section 5  (ENUM_CONFIG_CATEGORY)        |
//|     CONFIGURATION_SPEC.md v1.5 Section 8  (SConfigEntry)                |
//|     DATA_CONTRACT_SPEC.md v1.8 Section 21 (SConfigEntry)                |
//|                                                                         |
//| Depends On (Code) :                                                     |
//|     Source/00_Foundation/Common/TA_Namespace.mqh   (Task 102)           |
//|     Source/00_Foundation/Types/TA_BaseTypes.mqh     (Task 103)          |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_CONFIGURATION_TYPES_MQH
#define TA_CONFIGURATION_TYPES_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"
#include "../../00_Foundation/Types/TA_BaseTypes.mqh"

//+------------------------------------------------------------------------+
//| SECTION 1 - CONFIGURATION HIERARCHY (CONFIGURATION_SPEC Section 4)     |
//+------------------------------------------------------------------------+
// Urutan prioritas dari terkecil ke terbesar. Layer yang bernomor lebih    |
// besar meng-override layer di bawahnya (Default < Framework < ... < Session)

enum ENUM_TA_CONFIG_LAYER
{
   TA_CONFIG_LAYER_DEFAULT = 0,     // Nilai default internal kode.
   TA_CONFIG_LAYER_FRAMEWORK,       // Konfigurasi Framework global (Framework/).
   TA_CONFIG_LAYER_WORKSPACE,       // Konfigurasi Workspace aktif (Workspace/).
   TA_CONFIG_LAYER_MODULE,          // Konfigurasi khusus Module (Module/).
   TA_CONFIG_LAYER_PLUGIN,          // Konfigurasi khusus Plugin (Plugin/).
   TA_CONFIG_LAYER_USER,            // Konfigurasi khusus User preference (User/).
   TA_CONFIG_LAYER_RUNTIME,         // Konfigurasi sementara di memori (Runtime/).
   TA_CONFIG_LAYER_SESSION          // Konfigurasi khusus sesi berjalan saja (Session/).
};

//+------------------------------------------------------------------------+
//| SECTION 2 - CONFIGURATION CATEGORY (CONFIGURATION_SPEC Section 5)      |
//+------------------------------------------------------------------------+

enum ENUM_TA_CONFIG_CATEGORY
{
   TA_CONFIG_CATEGORY_FRAMEWORK = 0,
   TA_CONFIG_CATEGORY_APPLICATION,
   TA_CONFIG_CATEGORY_WORKSPACE,
   TA_CONFIG_CATEGORY_GUI,
   TA_CONFIG_CATEGORY_THEME,
   TA_CONFIG_CATEGORY_DRAWING,
   TA_CONFIG_CATEGORY_CHART,
   TA_CONFIG_CATEGORY_MARKET,
   TA_CONFIG_CATEGORY_TRADING,
   TA_CONFIG_CATEGORY_RISK,
   TA_CONFIG_CATEGORY_DASHBOARD,
   TA_CONFIG_CATEGORY_NOTIFICATION,
   TA_CONFIG_CATEGORY_PLUGIN,
   TA_CONFIG_CATEGORY_AI,
   TA_CONFIG_CATEGORY_DEVELOPER,
   TA_CONFIG_CATEGORY_PERFORMANCE,
   TA_CONFIG_CATEGORY_SECURITY
};

//+------------------------------------------------------------------------+
//| SECTION 3 - CONFIGURATION CONTRACT (CONFIGURATION_SPEC Section 8)      |
//+------------------------------------------------------------------------+
// SConfigEntry adalah satu-satunya kontrak pertukaran data konfigurasi resmi

struct SConfigEntry
{
   string                     id;                // Unique Configuration ID (e.g. "CONFIG_FRAMEWORK_DEV_MODE")
   ENUM_TA_CONFIG_CATEGORY    category;          // Kategori konfigurasi
   string                     version;           // Versi skema entri
   string                     owner;             // Module pemilik konfigurasi
   TATime                     created;           // Waktu pembuatan entri
   TATime                     modified;          // Waktu modifikasi terakhir
   string                     checksum;          // Checksum integritas
   string                     source;            // Sumber (nama file, DB, atau default)
   ENUM_TA_CONFIG_LAYER       priority;          // Prioritas layer
   int                        state;             // Status entri (0 = invalid, 1 = valid, 2 = dirty)
   int                        flags;             // Flag bitwise kustom
   string                     value;             // Nilai yang disimpan (direpresentasikan sebagai string)

   void Reset()
   {
      id          = "";
      category    = TA_CONFIG_CATEGORY_FRAMEWORK;
      version     = "1.0";
      owner       = "";
      created     = 0;
      modified    = 0;
      checksum    = "";
      source      = "";
      priority    = TA_CONFIG_LAYER_DEFAULT;
      state       = 0;
      flags       = 0;
      value       = "";
   }

   bool IsValid() const
   {
      return (StringLen(id) > 0 && state > 0);
   }
};

//+------------------------------------------------------------------------+
//| SECTION 4 - HELPER AKSES TYPE-SAFE                                     |
//+------------------------------------------------------------------------+

bool TA_ConfigGetBool(const SConfigEntry &entry)
{
   string val = entry.value;
   StringToLower(val);
   return (val == "true" || val == "1" || val == "yes" || val == "on");
}

int TA_ConfigGetInt(const SConfigEntry &entry)
{
   return (int)StringToInteger(entry.value);
}

double TA_ConfigGetDouble(const SConfigEntry &entry)
{
   return StringToDouble(entry.value);
}

#endif // TA_CONFIGURATION_TYPES_MQH
