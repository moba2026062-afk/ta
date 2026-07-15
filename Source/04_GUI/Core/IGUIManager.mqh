//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : IGUIManager.mqh                                              |
//| Module   : 04_GUI/Core                                                  |
//| Task     : 301 - GUI Core                                               |
//| Purpose  : Interface resmi GUI Manager Utama (IGUIManager)              |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_IGUI_MANAGER_MQH
#define TA_IGUI_MANAGER_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"
#include "../Window/IWindowManager.mqh"
#include "../Panel/IPanelManager.mqh"
#include "../Widget/IWidgetManager.mqh"

interface IGUIManager
{
   // Lifecycle
   bool Init();
   void Shutdown();
   bool IsReady() const;

   // Subsystem Accessors
   IWindowManager* GetWindowManager() const;
   IPanelManager*  GetPanelManager() const;
   IWidgetManager* GetWidgetManager() const;

   // Main Event loop routing for Chart Events (Mouse, Keyboard, etc.)
   void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam);

   // Update loop for animations, dirty region rendering, and layout refreshes
   void Update();
};

#endif // TA_IGUI_MANAGER_MQH
