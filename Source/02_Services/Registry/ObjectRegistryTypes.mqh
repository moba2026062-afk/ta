//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : ObjectRegistryTypes.mqh                                      |
//| Module   : 02_Services/Registry                                         |
//| Task     : 207 - Object Registry                                        |
//| Purpose  : Deklarasi struktur SObjectInfo sesuai dengan                 |
//|            OBJECT_REGISTRY_SPEC.md Section 7 & 8.                       |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_OBJECT_REGISTRY_TYPES_MQH
#define TA_OBJECT_REGISTRY_TYPES_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"
#include "../../00_Foundation/Types/TA_BaseTypes.mqh"
#include "../../00_Foundation/Types/TA_GlobalEnum.mqh"

// Tipe Objek (OBJECT_REGISTRY_SPEC.md Section 8)
enum ENUM_TA_OBJECT_TYPE
{
   TA_OBJECT_TYPE_GUI = 1,
   TA_OBJECT_TYPE_DRAWING,
   TA_OBJECT_TYPE_DOMAIN_ZONE,
   TA_OBJECT_TYPE_PLUGIN
};

// Struktur SObjectInfo (OBJECT_REGISTRY_SPEC.md Section 7)
struct SObjectInfo
{
   TAObjectId        object_id;
   string            object_name;
   int               object_type;   // ENUM_TA_OBJECT_TYPE atau kustom plugin
   string            owner_module;
   ENUM_TA_LAYER     layer;
   string            group_name;
   bool              visible;
   bool              enabled;
   bool              locked;
   bool              selected;
   bool              dirty;
   datetime          created_time;
   datetime          modified_time;

   void Reset()
   {
      object_id     = TA_INVALID_OBJECT_ID;
      object_name   = "";
      object_type   = 0;
      owner_module  = "";
      layer         = TA_LAYER_FOUNDATION;
      group_name    = "";
      visible       = true;
      enabled       = true;
      locked        = false;
      selected      = false;
      dirty         = false;
      created_time  = 0;
      modified_time = 0;
   }
};

#endif // TA_OBJECT_REGISTRY_TYPES_MQH
