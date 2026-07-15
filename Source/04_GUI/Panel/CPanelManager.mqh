//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : CPanelManager.mqh                                             |
//| Module   : 04_GUI/Panel                                                 |
//| Task     : 304 - Panel Manager                                          |
//| Purpose  : Implementasi konkrit Panel Manager (CPanelManager)           |
//|            yang mengatur alokasi panel, status pelipatan panel,          |
//|            dan penerbitan event reposisi panel.                         |
//| Version  : 1.1 (RESOLVED DOUBLE-DELETE / LIFECYCLE OWNERSHIP)           |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_CPANEL_MANAGER_MQH
#define TA_CPANEL_MANAGER_MQH

#include "IPanelManager.mqh"
#include "CPanel.mqh"
#include "../Core/IGUIManager.mqh"
#include "../../02_Services/EventBus/IEventBus.mqh"
#include "../../02_Services/ServiceContainer/CServiceContainer.mqh"

class CPanelManager : public CBaseObject, public IPanelManager
{
private:
   bool        m_is_ready;
   CPanel*     m_panels[];
   int         m_next_panel_id; // Pengidentifikasi sekuensial yang aman (menghindari kolisi)

   // Menerbitkan event panel di-resize akibat pelipatan (GUI_LAYOUT_BLUEPRINT.md Section 4)
   void PublishPanelResizedEvent(const TAObjectId panel_id)
   {
      IEventBus *event_bus = CServiceContainer::Resolve<IEventBus>();
      if(event_bus != NULL && event_bus.IsReady())
      {
         CEvent *event = new CEvent("EVT_PANEL_RESIZED", TA_EVENT_PRIORITY_NORMAL, "PanelManager");
         event_bus.Publish(event);
      }
   }

public:
   CPanelManager()
   {
      m_is_ready = false;
      m_next_panel_id = 10000; // Mulai dari base ID 10000 untuk Panel
   }

   ~CPanelManager()
   {
      Shutdown();
   }

   // Lifecycle
   virtual bool Init()
   {
      if(m_is_ready)
         return true;

      ArrayResize(m_panels, 0);
      m_next_panel_id = 10000;
      m_is_ready = true;
      return true;
   }

   virtual void Shutdown()
   {
      if(!m_is_ready)
         return;

      // KEPUTUSAN LIFECYCLE: CWidgetManager adalah pemilik eksklusif yang bertanggung jawab
      // mendealokasikan seluruh memori UIControl pada saat Shutdown.
      // CPanelManager hanya melepas referensi pointernya tanpa memanggil delete ganda (mencegah Access Violation).
      int size = ArraySize(m_panels);
      for(int i = 0; i < size; i++)
      {
         m_panels[i] = NULL;
      }
      ArrayResize(m_panels, 0);
      m_is_ready = false;
   }

   virtual bool IsReady() const { return m_is_ready; }

   // Panel Lifecycle Operations
   virtual UIControl* CreatePanelControl(const string name, const ENUM_TA_DOCK_STYLE dock, const int left, const int top, const int right, const int bottom)
   {
      if(!m_is_ready)
         return NULL;

      // Alokasikan ID sekuensial unik untuk mencegah tabrakan ID
      TAObjectId panel_id = m_next_panel_id++;

      CPanel *panel = new CPanel();
      if(!panel.Create(panel_id, name, dock, left, top, right, bottom))
      {
         delete panel;
         return NULL;
      }

      // Hubungkan/Daftarkan ke Widget Manager global agar terjangkau event loop
      IGUIManager *gui_mgr = CServiceContainer::Resolve<IGUIManager>();
      if(gui_mgr != NULL && gui_mgr.IsReady())
      {
         IWidgetManager *widget_mgr = gui_mgr.GetWidgetManager();
         if(widget_mgr != NULL)
         {
            if(!widget_mgr.RegisterWidget((UIControl*)panel))
            {
               Print(TA_FRAMEWORK_PREFIX, "ERROR: Panel Manager gagal mendaftarkan panel ke Widget Manager.");
               delete panel;
               return NULL;
            }
         }
      }

      int size = ArraySize(m_panels);
      ArrayResize(m_panels, size + 1);
      m_panels[size] = panel;

      return (UIControl*)panel;
   }

   virtual bool DestroyPanelControl(const TAObjectId panel_id)
   {
      if(!m_is_ready || panel_id == TA_INVALID_OBJECT_ID)
         return false;

      // Unregister dari Widget Manager global terlebih dahulu
      IGUIManager *gui_mgr = CServiceContainer::Resolve<IGUIManager>();
      if(gui_mgr != NULL && gui_mgr.IsReady())
      {
         IWidgetManager *widget_mgr = gui_mgr.GetWidgetManager();
         if(widget_mgr != NULL)
         {
            widget_mgr.UnregisterWidget(panel_id);
         }
      }

      int size = ArraySize(m_panels);
      for(int i = 0; i < size; i++)
      {
         if(m_panels[i] != NULL && m_panels[i].GetId() == panel_id)
         {
            // Karena dihancurkan secara eksplisit secara dinamis pada runtime,
            // kita lakukan delete di sini karena kepemilikannya dilepas dari Widget Manager.
            delete m_panels[i];
            m_panels[i] = NULL;

            // Geser elemen sisa
            for(int j = i; j < size - 1; j++)
            {
               m_panels[j] = m_panels[j + 1];
            }
            ArrayResize(m_panels, size - 1);

            return true;
         }
      }
      return false;
   }

   // Accordion / Collapsible Operations
   virtual bool CollapsePanel(const TAObjectId panel_id)
   {
      if(!m_is_ready || panel_id == TA_INVALID_OBJECT_ID)
         return false;

      int size = ArraySize(m_panels);
      for(int i = 0; i < size; i++)
      {
         if(m_panels[i] != NULL && m_panels[i].GetId() == panel_id)
         {
            if(m_panels[i].IsCollapsed())
               return true;

            m_panels[i].SetCollapsed(true);
            Print(TA_FRAMEWORK_PREFIX, "Panel Manager: Panel '", m_panels[i].GetName(), "' dilipat (collapsed).");
            PublishPanelResizedEvent(panel_id);
            return true;
         }
      }
      return false;
   }

   virtual bool ExpandPanel(const TAObjectId panel_id)
   {
      if(!m_is_ready || panel_id == TA_INVALID_OBJECT_ID)
         return false;

      int size = ArraySize(m_panels);
      for(int i = 0; i < size; i++)
      {
         if(m_panels[i] != NULL && m_panels[i].GetId() == panel_id)
         {
            if(!m_panels[i].IsCollapsed())
               return true;

            m_panels[i].SetCollapsed(false);
            Print(TA_FRAMEWORK_PREFIX, "Panel Manager: Panel '", m_panels[i].GetName(), "' dibuka (expanded).");
            PublishPanelResizedEvent(panel_id);
            return true;
         }
      }
      return false;
   }

   virtual bool IsPanelCollapsed(const TAObjectId panel_id) const
   {
      if(!m_is_ready || panel_id == TA_INVALID_OBJECT_ID)
         return false;

      int size = ArraySize(m_panels);
      for(int i = 0; i < size; i++)
      {
         if(m_panels[i] != NULL && m_panels[i].GetId() == panel_id)
         {
            return m_panels[i].IsCollapsed();
         }
      }
      return false;
   }
};

#endif // TA_CPANEL_MANAGER_MQH
