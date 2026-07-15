//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : IWidgetManager.mqh                                           |
//| Module   : 04_GUI/Widget                                                |
//| Task     : 302 - Widget Base                                            |
//| Purpose  : Interface resmi Widget Manager (IWidgetManager)              |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_IWIDGET_MANAGER_MQH
#define TA_IWIDGET_MANAGER_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"
#include "../../00_Foundation/Types/TA_BaseTypes.mqh"
#include "UIControl.mqh"

interface IWidgetManager
{
   // Lifecycle
   bool Init();
   void Shutdown();
   bool IsReady() const;

   // Widget Operations
   bool RegisterWidget(UIControl* widget);
   bool UnregisterWidget(const TAObjectId widget_id);

   UIControl* GetWidget(const TAObjectId widget_id) const;
   int        GetWidgetCount() const;

   // Traversing & Hierarchy
   int  GetChildren(const TAObjectId parent_id, UIControl* &out_children[]) const;

   // Main Event loop routing
   void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam);

   // Update loop
   void Update();
};

#endif // TA_IWIDGET_MANAGER_MQH
