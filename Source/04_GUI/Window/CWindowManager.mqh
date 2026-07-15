//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : CWindowManager.mqh                                           |
//| Module   : 04_GUI/Window                                                |
//| Task     : 303 - Window Manager                                         |
//| Purpose  : Implementasi konkrit Window Manager (CWindowManager)         |
//|            yang mengatur alokasi window, fokus window aktif, dan        |
//|            penerbitan event fokus.                                      |
//| Version  : 1.1 (RESOLVED DOUBLE-DELETE / LIFECYCLE OWNERSHIP)           |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_CWINDOW_MANAGER_MQH
#define TA_CWINDOW_MANAGER_MQH

#include "IWindowManager.mqh"
#include "CWindow.mqh"
#include "../Core/IGUIManager.mqh"
#include "../../02_Services/EventBus/IEventBus.mqh"
#include "../../02_Services/ServiceContainer/CServiceContainer.mqh"

class CWindowManager : public CBaseObject, public IWindowManager
{
private:
   bool        m_is_ready;
   CWindow*    m_windows[];
   TAObjectId  m_active_window_id;
   int         m_next_window_id; // Pengidentifikasi sekuensial yang aman (menghindari kolisi)

   // Menerbitkan event fokus berubah (GUI_FRAMEWORK_SPEC.md Section 14)
   void PublishFocusChangedEvent(const TAObjectId old_id, const TAObjectId new_id)
   {
      IEventBus *event_bus = CServiceContainer::Resolve<IEventBus>();
      if(event_bus != NULL && event_bus.IsReady())
      {
         CEvent *event = new CEvent("EVT_FOCUS_CHANGED", TA_EVENT_PRIORITY_NORMAL, "WindowManager");
         event_bus.Publish(event);
      }
   }

public:
   CWindowManager()
   {
      m_is_ready = false;
      m_active_window_id = TA_INVALID_OBJECT_ID;
      m_next_window_id = 5000; // Mulai dari base ID 5000 untuk Window
   }

   ~CWindowManager()
   {
      Shutdown();
   }

   // Lifecycle
   virtual bool Init()
   {
      if(m_is_ready)
         return true;

      ArrayResize(m_windows, 0);
      m_active_window_id = TA_INVALID_OBJECT_ID;
      m_next_window_id = 5000;
      m_is_ready = true;
      return true;
   }

   virtual void Shutdown()
   {
      if(!m_is_ready)
         return;

      // KEPUTUSAN LIFECYCLE: CWidgetManager adalah pemilik eksklusif yang bertanggung jawab
      // mendealokasikan seluruh memori UIControl pada saat Shutdown.
      // CWindowManager hanya melepas referensi pointernya tanpa memanggil delete ganda (mencegah Access Violation).
      int size = ArraySize(m_windows);
      for(int i = 0; i < size; i++)
      {
         m_windows[i] = NULL;
      }
      ArrayResize(m_windows, 0);
      m_active_window_id = TA_INVALID_OBJECT_ID;
      m_is_ready = false;
   }

   virtual bool IsReady() const { return m_is_ready; }

   // Window Lifecycle Operations
   virtual UIControl* CreateWindowControl(const string title, const ENUM_TA_WINDOW_TYPE type, const int left, const int top, const int right, const int bottom)
   {
      if(!m_is_ready)
         return NULL;

      // Alokasikan ID sekuensial unik untuk mencegah tabrakan ID
      TAObjectId window_id = m_next_window_id++;

      CWindow *window = new CWindow();
      if(!window.Create(window_id, title, type, left, top, right, bottom))
      {
         delete window;
         return NULL;
      }

      // Hubungkan/Daftarkan ke Widget Manager global agar terjangkau event loop
      IGUIManager *gui_mgr = CServiceContainer::Resolve<IGUIManager>();
      if(gui_mgr != NULL && gui_mgr.IsReady())
      {
         IWidgetManager *widget_mgr = gui_mgr.GetWidgetManager();
         if(widget_mgr != NULL)
         {
            if(!widget_mgr.RegisterWidget((UIControl*)window))
            {
               Print(TA_FRAMEWORK_PREFIX, "ERROR: Window Manager gagal mendaftarkan window ke Widget Manager.");
               delete window;
               return NULL;
            }
         }
      }

      int size = ArraySize(m_windows);
      ArrayResize(m_windows, size + 1);
      m_windows[size] = window;

      // Fokuskan window yang baru dibuat secara default jika belum ada window aktif
      if(m_active_window_id == TA_INVALID_OBJECT_ID)
      {
         SetActiveWindow(window_id);
      }

      return (UIControl*)window;
   }

   virtual bool DestroyWindowControl(const TAObjectId window_id)
   {
      if(!m_is_ready || window_id == TA_INVALID_OBJECT_ID)
         return false;

      // Unregister dari Widget Manager global terlebih dahulu
      IGUIManager *gui_mgr = CServiceContainer::Resolve<IGUIManager>();
      if(gui_mgr != NULL && gui_mgr.IsReady())
      {
         IWidgetManager *widget_mgr = gui_mgr.GetWidgetManager();
         if(widget_mgr != NULL)
         {
            widget_mgr.UnregisterWidget(window_id);
         }
      }

      int size = ArraySize(m_windows);
      for(int i = 0; i < size; i++)
      {
         if(m_windows[i] != NULL && m_windows[i].GetId() == window_id)
         {
            // Karena dihancurkan secara eksplisit secara dinamis pada runtime,
            // kita lakukan delete di sini karena kepemilikannya dilepas dari Widget Manager.
            delete m_windows[i];
            m_windows[i] = NULL;

            // Geser elemen sisa
            for(int j = i; j < size - 1; j++)
            {
               m_windows[j] = m_windows[j + 1];
            }
            ArrayResize(m_windows, size - 1);

            // Jika window yang aktif dihancurkan, reset fokus aktif
            if(m_active_window_id == window_id)
            {
               m_active_window_id = TA_INVALID_OBJECT_ID;
               PublishFocusChangedEvent(window_id, TA_INVALID_OBJECT_ID);
            }

            return true;
         }
      }
      return false;
   }

   // Window Focus & Activity Operations
   virtual TAObjectId GetActiveWindow() const
   {
      return m_active_window_id;
   }

   virtual bool SetActiveWindow(const TAObjectId window_id)
   {
      if(!m_is_ready)
         return false;

      if(m_active_window_id == window_id)
         return true;

      // Verifikasi bahwa ID tersebut adalah window yang valid
      bool found = false;
      int size = ArraySize(m_windows);
      for(int i = 0; i < size; i++)
      {
         if(m_windows[i] != NULL && m_windows[i].GetId() == window_id)
         {
            found = true;
            break;
         }
      }

      if(!found && window_id != TA_INVALID_OBJECT_ID)
         return false;

      TAObjectId old_id = m_active_window_id;
      m_active_window_id = window_id;

      Print(TA_FRAMEWORK_PREFIX, "Window Manager: Fokus window aktif beralih dari ", old_id, " ke ", window_id);
      PublishFocusChangedEvent(old_id, window_id);

      return true;
   }
};

#endif // TA_CWINDOW_MANAGER_MQH
