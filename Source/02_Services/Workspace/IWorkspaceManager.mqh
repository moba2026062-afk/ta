//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : IWorkspaceManager.mqh                                        |
//| Module   : 02_Services/Workspace                                        |
//| Task     : 208 - Workspace Manager                                      |
//| Purpose  : Interface resmi Workspace Manager (IWorkspaceManager)        |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_IWORKSPACE_MANAGER_MQH
#define TA_IWORKSPACE_MANAGER_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"

interface IWorkspaceManager
{
   // Lifecycle
   bool Init();
   void Shutdown();
   bool IsReady() const;

   // Workspace Operations
   bool SaveWorkspace(const string workspace_name);
   bool LoadWorkspace(const string workspace_name);

   string GetActiveWorkspaceName() const;
   int    GetWorkspacesList(string &out_names[]) const;
};

#endif // TA_IWORKSPACE_MANAGER_MQH
