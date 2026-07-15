//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : GUITypes.mqh                                                 |
//| Module   : 04_GUI/Core                                                  |
//| Task     : 301 & 302 - GUI Core & Widget Base                           |
//| Purpose  : Deklarasi tipe data, enum, dan SWidgetInfo Data Contract      |
//|            sesuai GUI_FRAMEWORK_SPEC.md & DATA_CONTRACT_SPEC.md.        |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_GUI_TYPES_MQH
#define TA_GUI_TYPES_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"
#include "../../00_Foundation/Types/TA_BaseTypes.mqh"
#include "../../00_Foundation/Types/TA_GlobalEnum.mqh"

// State interaksi UI (DATA_CONTRACT_SPEC.md Section 18)
enum ENUM_TA_UI_STATE
{
   TA_UI_STATE_NORMAL = 0,
   TA_UI_STATE_HOVER,
   TA_UI_STATE_PRESSED,
   TA_UI_STATE_DISABLED
};

// Mode Docking UI (GUI_FRAMEWORK_SPEC.md Section 7)
enum ENUM_TA_DOCK_STYLE
{
   TA_DOCK_NONE = 0,
   TA_DOCK_LEFT,
   TA_DOCK_RIGHT,
   TA_DOCK_TOP,
   TA_DOCK_BOTTOM,
   TA_DOCK_FILL
};

// Struktur batas koordinat persegi panjang (Bounds)
struct SUIRect
{
   int left;
   int top;
   int right;
   int bottom;

   void Reset()
   {
      left = 0; top = 0; right = 0; bottom = 0;
   }

   int Width()  const { return right - left; }
   int Height() const { return bottom - top; }

   bool IsEmpty() const { return (left == 0 && top == 0 && right == 0 && bottom == 0); }

   bool Contains(int x, int y) const
   {
      return (x >= left && x <= right && y >= top && y <= bottom);
   }
};

// Struktur SWidgetInfo (DATA_CONTRACT_SPEC.md Section 18 & GUI_FRAMEWORK_SPEC.md Section 7)
struct SWidgetInfo
{
   TAObjectId          widget_id;      // Foreign Key ke Object Registry
   string              name;           // Nama widget unik
   int                 type;           // Tipe widget (ENUM_TA_OBJECT_TYPE atau kustom)
   TAObjectId          parent_id;      // ID Parent widget (TA_INVALID_OBJECT_ID jika root)
   TAObjectId          children_ids[]; // Array ID anak widget
   bool                enabled;        // Status aktif widget
   bool                focused;        // Status fokus keyboard/input
   bool                hovered;        // Status sorotan mouse
   string              theme;          // Token tema yang aktif
   ENUM_TA_DOCK_STYLE  dock;           // Gaya docking layout
   SUIRect             bounds;         // Koordinat fisik relatif piksel
   string              style;          // Style token dari Theme Service
   string              tooltip;        // Teks petunjuk tooltip
   int                 z_order;        // Urutan render tumpang tindih
   ENUM_TA_UI_STATE    state;          // Status interaksi terkini

   void Reset()
   {
      widget_id = TA_INVALID_OBJECT_ID;
      name = "";
      type = 0;
      parent_id = TA_INVALID_OBJECT_ID;
      ArrayResize(children_ids, 0);
      enabled = true;
      focused = false;
      hovered = false;
      theme = "Default";
      dock = TA_DOCK_NONE;
      bounds.Reset();
      style = "";
      tooltip = "";
      z_order = 0;
      state = TA_UI_STATE_NORMAL;
   }
};

#endif // TA_GUI_TYPES_MQH
