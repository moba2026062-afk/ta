//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : CWindow.mqh                                                  |
//| Module   : 04_GUI/Window                                                |
//| Task     : 303 - Window Manager                                         |
//| Purpose  : Kelas representasi konkrit Window (CWindow) yang diturunkan  |
//|            dari UIControl.                                              |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_CWINDOW_MQH
#define TA_CWINDOW_MQH

#include "../Widget/UIControl.mqh"
#include "IWindowManager.mqh"

class CWindow : public UIControl
{
private:
   ENUM_TA_WINDOW_TYPE m_window_type;
   string              m_title;

public:
   CWindow() : UIControl()
   {
      m_window_type = TA_WINDOW_MAIN;
      m_title = "";
   }

   virtual ~CWindow()
   {
   }

   // Metode inisialisasi window khusus
   bool Create(const TAObjectId widget_id, const string title, const ENUM_TA_WINDOW_TYPE type, const int left, const int top, const int right, const int bottom)
   {
      m_window_type = type;
      m_title = title;

      // Kelas dasar UIControl::Create mendaftarkan diri ke Object Registry secara otomatis!
      return UIControl::Create(widget_id, title, (int)type, TA_INVALID_OBJECT_ID, left, top, right, bottom);
   }

   ENUM_TA_WINDOW_TYPE GetWindowType() const { return m_window_type; }
   string              GetTitle()      const { return m_title; }
};

#endif // TA_CWINDOW_MQH
