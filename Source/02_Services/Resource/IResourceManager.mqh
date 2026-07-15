//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : IResourceManager.mqh                                         |
//| Module   : 02_Services/Resource                                         |
//| Task     : 210 - Resource Manager                                       |
//| Purpose  : Interface resmi Resource Manager (IResourceManager)          |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_IRESOURCE_MANAGER_MQH
#define TA_IRESOURCE_MANAGER_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"

interface IResourceManager
{
   // Lifecycle
   bool Init();
   void Shutdown();
   bool IsReady() const;

   // Resource Operations
   bool RegisterResource(const string resource_id, const string file_path);
   bool ResolvePath(const string resource_id, string &out_path) const;
};

#endif // TA_IRESOURCE_MANAGER_MQH
