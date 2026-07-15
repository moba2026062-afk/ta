//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : TA_CommonStruct.mqh                                          |
//| Module   : 00_Foundation/Types                                          |
//| Task     : 103 - Core Types (Common Struct)                             |
//| Purpose  : Struct generik lintas Layer (bukan Data Contract domain      |
//|            seperti SOrderBlock/SFVG/SZoneContext, yang menjadi milik    |
//|            Module Domain masing-masing sesuai D22).                    |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| Depends On :                                                           |
//|     Source/00_Foundation/Common/TA_Namespace.mqh (Task 102)             |
//|     Source/00_Foundation/Types/TA_BaseTypes.mqh   (Task 103)            |
//|     Source/00_Foundation/Types/TA_GlobalEnum.mqh  (Task 103)            |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_COMMONSTRUCT_MQH
#define TA_COMMONSTRUCT_MQH

#include "../Common/TA_Namespace.mqh"
#include "TA_BaseTypes.mqh"
#include "TA_GlobalEnum.mqh"

//+------------------------------------------------------------------------+
//| SECTION 1 - SResult : PEMBUNGKUS HASIL OPERASI + PESAN                 |
//+------------------------------------------------------------------------+
// Dipakai oleh fungsi yang perlu mengembalikan hasil (ENUM_TA_RESULT) plus
// konteks pesan manusiawi, tanpa harus melempar exception (MQL5 tidak
// memiliki exception native yang layak dipakai di hot path).

struct SResult
{
   ENUM_TA_RESULT code;      // Kode hasil generik.
   string         message;   // Pesan konteks (boleh kosong bila code == TA_RESULT_SUCCESS).

   void Reset()
   {
      code    = TA_RESULT_SUCCESS;
      message = "";
   }

   bool IsSuccess() const
   {
      return (code == TA_RESULT_SUCCESS);
   }
};

// Helper konstruksi cepat (bukan constructor MQL5, karena struct MQL5 tidak
// mendukung parameterized constructor pada semua versi build secara konsisten
// untuk struct yang dipass by value lintas file/module).
SResult TA_MakeResult(const ENUM_TA_RESULT code, const string message = "")
{
   SResult r;
   r.code    = code;
   r.message = message;
   return r;
}

//+------------------------------------------------------------------------+
//| SECTION 2 - STimeRange : RENTANG WAKTU GENERIK                          |
//+------------------------------------------------------------------------+
struct STimeRange
{
   TATime from;
   TATime to;

   bool IsValid() const
   {
      return (from > 0 && to > 0 && to >= from);
   }

   bool Contains(const TATime t) const
   {
      return (t >= from && t <= to);
   }
};

//+------------------------------------------------------------------------+
//| SECTION 3 - SPricePoint : TITIK HARGA + WAKTU GENERIK                  |
//+------------------------------------------------------------------------+
// Dipakai sebagai building block struct domain yang lebih spesifik
// (mis. swing point pada ISwingProvider - D19). Struct ini sendiri TIDAK
// merepresentasikan makna domain apapun.

struct SPricePoint
{
   TATime      time;
   TAPrice     price;
   TABarIndex  bar_index;

   void Reset()
   {
      time      = 0;
      price     = TA_INVALID_PRICE;
      bar_index = TA_INVALID_BAR_INDEX;
   }

   bool IsValid() const
   {
      return (time > 0 && price != TA_INVALID_PRICE);
   }
};

//+------------------------------------------------------------------------+
//| SECTION 4 - SModuleInfo : METADATA MODULE UNTUK SERVICE CONTAINER      |
//+------------------------------------------------------------------------+
struct SModuleInfo
{
   string               name;       // Nama unik module (untuk lookup di Service Container).
   ENUM_TA_LAYER        layer;      // Layer pemilik module (Section 4 TA_GlobalEnum.mqh).
   ENUM_TA_MODULE_STATE state;      // Status lifecycle terkini.
   string               version;    // Versi module (bukan versi Framework, lih. TA_FRAMEWORK_VERSION).

   void Reset()
   {
      name    = "";
      layer   = TA_LAYER_FOUNDATION;
      state   = TA_MODULE_STATE_UNREGISTERED;
      version = "0.0.0";
   }
};

#endif // TA_COMMONSTRUCT_MQH
