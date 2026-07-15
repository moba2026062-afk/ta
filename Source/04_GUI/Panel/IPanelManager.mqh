//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : IPanelManager.mqh                                            |
//| Module   : 04_GUI/Panel                                                 |
//| Task     : 304 - Panel Manager                                          |
//| Purpose  : Interface resmi Panel Manager (IPanelManager)                |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_IPANEL_MANAGER_MQH
#define TA_IPANEL_MANAGER_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"
#include "../../00_Foundation/Types/TA_BaseTypes.mqh"
#include "../Widget/UIControl.mqh"

interface IPanelManager
{
   // Lifecycle
   bool Init();
   void Shutdown();
   bool IsReady() const;

   // Panel Lifecycle Operations
   UIControl* CreatePanelControl(const string name, const ENUM_TA_DOCK_STYLE dock, const int left, const int top, const int right, const int bottom);
   bool       DestroyPanelControl(const TAObjectId panel_id);

   // Accordion / Collapsible Operations
   bool CollapsePanel(const TAObjectId panel_id);
   bool ExpandPanel(const TAObjectId panel_id);
   bool IsPanelCollapsed(const TAObjectId panel_id) const;
};

#endif // TA_IPANEL_MANAGER_MQH
