//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : ILayoutManager.mqh                                           |
//| Module   : 04_GUI/Layout                                                |
//| Task     : 305 - Layout Engine                                          |
//| Purpose  : Interface resmi Layout Manager (ILayoutManager)              |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_ILAYOUT_MANAGER_MQH
#define TA_ILAYOUT_MANAGER_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"
#include "../../00_Foundation/Types/TA_BaseTypes.mqh"
#include "../Widget/UIControl.mqh"

// Tipe-tipe Layout (GUI_FRAMEWORK_SPEC.md Section 11)
enum ENUM_TA_LAYOUT_TYPE
{
   TA_LAYOUT_ABSOLUTE = 0,
   TA_LAYOUT_DOCK,
   TA_LAYOUT_ANCHOR,
   TA_LAYOUT_GRID,
   TA_LAYOUT_STACK,
   TA_LAYOUT_FLOW,
   TA_LAYOUT_RESPONSIVE
};

interface ILayoutManager
{
   // Lifecycle
   bool Init();
   void Shutdown();
   bool IsReady() const;

   // Main layout arrangement function
   bool Arrange(UIControl* parent, const ENUM_TA_LAYOUT_TYPE layout, const int spacing = 2);
};

#endif // TA_ILAYOUT_MANAGER_MQH
