//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : TA_BuildInfo.mqh                                             |
//| Module   : 00_Foundation/Build                                          |
//| Task     : 110 - Build Information                                      |
//| Purpose  : Implementasi Struct SBuildInfo untuk menyajikan metadata     |
//|            kompilasi dan informasi build aplikasi secara terpusat (SSOT).|
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| Depends On (Spec) :                                                     |
//|     PROJECT_STRUCTURE_SPEC.md   Section 24 (FOUNDATION FOLDER)          |
//|     DATA_CONTRACT_SPEC.md       Section 6  (CORE DATA CONTRACTS)        |
//|                                                                         |
//| Depends On (Code) :                                                     |
//|     Source/00_Foundation/Common/TA_Namespace.mqh (Task 102)             |
//|     Source/00_Foundation/Types/TA_BaseTypes.mqh   (Task 103)            |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_BUILD_INFO_MQH
#define TA_BUILD_INFO_MQH

#include "../Common/TA_Namespace.mqh"
#include "../Types/TA_BaseTypes.mqh"

//+------------------------------------------------------------------------+
//| SECTION 1 - SBuildInfo : STRUCT METADATA BUILD                          |
//+------------------------------------------------------------------------+

struct SBuildInfo
{
   string version;            // Versi rilis Framework (diambil dari TA_FRAMEWORK_VERSION)
   int    build_number;       // Nomor build increment terpusat
   string build_date;         // Tanggal kompilasi (misal, "Jul 14 2024")
   string build_time;         // Waktu kompilasi (misal, "00:00:00")
   string commit_hash;        // Hash pendek atau penuh dari commit Git terakhir
   int    compiler_version;   // Nomor build compiler MQL5 (__MQLBUILD__)
   string platform;           // Nama platform ("MT5" / "MetaTrader 5")
   string environment;        // Status lingkungan ("DEVELOPMENT" / "PRODUCTION")
   string copyright;          // Pemegang hak cipta dan lisensi

   void Reset()
   {
      version          = "";
      build_number     = 0;
      build_date       = "";
      build_time       = "";
      commit_hash      = "";
      compiler_version = 0;
      platform         = "";
      environment      = "";
      copyright        = "";
   }

   string ToString() const
   {
      string hash_short = (StringLen(commit_hash) > 7) ? StringSubstr(commit_hash, 0, 7) : commit_hash;
      return StringFormat("TradeAssistant Framework v%s (Build: %d, Date: %s %s, Commit: %s, Compiler: %d, Platform: %s, Env: %s)",
                          version, build_number, build_date, build_time,
                          hash_short, compiler_version, platform, environment);
   }
};

//+------------------------------------------------------------------------+
//| SECTION 2 - GETTER BUILD INFO                                           |
//+------------------------------------------------------------------------+
// Membangun dan mengembalikan paket metadata build terbaru. Menggunakan
// makro praprosesor MQL5 bawaan untuk menangkap waktu kompilasi secara
// otomatis tanpa intervensi manual.

SBuildInfo TA_GetBuildInfo()
{
   SBuildInfo info;
   info.Reset();

   info.version      = TA_FRAMEWORK_VERSION;
   info.build_number = 110; // Nomor build representatif Task 110

   // Makro praprosesor standar compiler MQL5
   info.build_date   = __DATE__;
   info.build_time   = __TIME__;

   // Mengambil compiler build secara dinamis
#ifdef __MQLBUILD__
   info.compiler_version = __MQLBUILD__;
#else
   info.compiler_version = 0;
#endif

   info.commit_hash  = "5b04a7cd2db200d72dd07b46995669b0ff72e505"; // Representing current HEAD commit hash
   info.platform     = "MetaTrader 5";

#ifdef CONFIG_FRAMEWORK_DEV_MODE
   info.environment  = "DEVELOPMENT";
#else
   // Default fallback ke DEVELOPMENT jika dev_mode bernilai true, atau PRODUCTION
   info.environment  = "PRODUCTION";
#endif

   info.copyright    = "Copyright (c) 2024 TradeAssistant. All rights reserved.";

   return info;
}

#endif // TA_BUILD_INFO_MQH
