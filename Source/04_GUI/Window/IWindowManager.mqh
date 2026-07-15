//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : IWindowManager.mqh                                           |
//| Module   : 04_GUI/Window                                                |
//| Task     : 303 - Window Manager                                         |
//| Purpose  : Interface resmi Window Manager (IWindowManager)              |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_IWINDOW_MANAGER_MQH
#define TA_IWINDOW_MANAGER_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"
#include "../../00_Foundation/Types/TA_BaseTypes.mqh"
#include "../Widget/UIControl.mqh"

// Tipe Window (GUI_FRAMEWORK_SPEC.md Section 9)
enum ENUM_TA_WINDOW_TYPE
{
   TA_WINDOW_MAIN = 0,
   TA_WINDOW_CHILD,
   TA_WINDOW_FLOATING,
   TA_WINDOW_DOCK,
   TA_WINDOW_POPUP,
   TA_WINDOW_MODAL,
   TA_WINDOW_OVERLAY,
   TA_WINDOW_TOOLTIP
};

interface IWindowManager
{
   // Lifecycle
   bool Init();
   void Shutdown();
   bool IsReady() const;

   // Window Lifecycle Operations
   UIControl* CreateWindowControl(const string title, const ENUM_TA_WINDOW_TYPE type, const int left, const int top, const int right, const int bottom);
   bool       DestroyWindowControl(const TAObjectId window_id);

   // Window Focus & Activity Operations
   TAObjectId GetActiveWindow() const;
   bool       SetActiveWindow(const TAObjectId window_id);
};

#endif // TA_IWINDOW_MANAGER_MQH
