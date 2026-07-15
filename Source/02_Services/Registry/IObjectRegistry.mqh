//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : IObjectRegistry.mqh                                          |
//| Module   : 02_Services/Registry                                         |
//| Task     : 207 - Object Registry                                        |
//| Purpose  : Interface resmi Object Registry (IObjectRegistry)            |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_IOBJECT_REGISTRY_MQH
#define TA_IOBJECT_REGISTRY_MQH

#include "ObjectRegistryTypes.mqh"

interface IObjectRegistry
{
   // Lifecycle
   bool Init();
   void Shutdown();
   bool IsReady() const;

   // Registry Operations
   bool RegisterObject(SObjectInfo &obj_info);
   bool UnregisterObject(const TAObjectId obj_id, const string owner_module);
   bool UpdateObject(const SObjectInfo &obj_info);

   // Lookup operations
   bool GetObject(const TAObjectId obj_id, SObjectInfo &out_info) const;
   bool GetObjectByName(const string name, SObjectInfo &out_info) const;
   int  GetObjectCount() const;

   // Filters
   int  GetObjectsByOwner(const string owner_module, SObjectInfo &out_objects[]) const;
   int  GetObjectsByType(const int obj_type, SObjectInfo &out_objects[]) const;
};

#endif // TA_IOBJECT_REGISTRY_MQH
