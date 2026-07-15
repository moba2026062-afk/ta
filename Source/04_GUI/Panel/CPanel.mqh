//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : CPanel.mqh                                                   |
//| Module   : 04_GUI/Panel                                                 |
//| Task     : 304 - Panel Manager                                          |
//| Purpose  : Kelas representasi konkrit Panel (CPanel) yang diturunkan    |
//|            dari UIControl.                                              |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_CPANEL_MQH
#define TA_CPANEL_MQH

#include "../Widget/UIControl.mqh"
#include "IPanelManager.mqh"

class CPanel : public UIControl
{
private:
   bool m_is_collapsed;

public:
   CPanel() : UIControl()
   {
      m_is_collapsed = false;
   }

   virtual ~CPanel()
   {
   }

   // Metode inisialisasi panel khusus
   bool Create(const TAObjectId widget_id, const string name, const ENUM_TA_DOCK_STYLE dock, const int left, const int top, const int right, const int bottom)
   {
      m_is_collapsed = false;
      m_info.dock = dock;

      // Kelas dasar UIControl::Create mendaftarkan diri ke Object Registry secara otomatis!
      return UIControl::Create(widget_id, name, 0, TA_INVALID_OBJECT_ID, left, top, right, bottom);
   }

   // Collapsible operations
   bool IsCollapsed() const { return m_is_collapsed; }
   void SetCollapsed(bool collapsed) { m_is_collapsed = collapsed; }
};

#endif // TA_CPANEL_MQH
