//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : CGUIManager.mqh                                              |
//| Module   : 04_GUI/Core                                                  |
//| Task     : 301 - GUI Core                                               |
//| Purpose  : Implementasi konkrit GUI Manager Utama (CGUIManager)          |
//|            sebagai dirigen pusat subsistem antarmuka Layer GUI.         |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_CGUI_MANAGER_MQH
#define TA_CGUI_MANAGER_MQH

#include "IGUIManager.mqh"
#include "../Widget/CWidgetManager.mqh"
#include "../Window/CWindowManager.mqh"
#include "../Panel/CPanelManager.mqh"
#include "../../02_Services/Logger/ILogger.mqh"
#include "../../02_Services/ServiceContainer/CServiceContainer.mqh"

class CGUIManager : public CBaseObject, public IGUIManager
{
private:
   bool              m_is_ready;
   IWindowManager*   m_window_manager;
   IPanelManager*    m_panel_manager;
   IWidgetManager*   m_widget_manager;

public:
   CGUIManager()
   {
      m_is_ready = false;
      m_window_manager = NULL;
      m_panel_manager = NULL;
      m_widget_manager = NULL;
   }

   ~CGUIManager()
   {
      Shutdown();
   }

   // Lifecycle
   virtual bool Init()
   {
      if(m_is_ready)
         return true;

      Print(TA_FRAMEWORK_PREFIX, "GUI Manager: Memulai inisialisasi Subsistem GUI...");

      // 1. Alokasikan Widget Manager (Task 302)
      CWidgetManager *widget_mgr = new CWidgetManager();
      m_widget_manager = (IWidgetManager*)widget_mgr;
      if(m_widget_manager == NULL || !m_widget_manager.Init())
      {
         Print(TA_FRAMEWORK_PREFIX, "ERROR: GUI Manager gagal menginisialisasi Widget Manager.");
         Shutdown();
         return false;
      }

      // 2. Alokasikan Window Manager (Task 303)
      CWindowManager *window_mgr = new CWindowManager();
      m_window_manager = (IWindowManager*)window_mgr;
      if(m_window_manager == NULL || !m_window_manager.Init())
      {
         Print(TA_FRAMEWORK_PREFIX, "ERROR: GUI Manager gagal menginisialisasi Window Manager.");
         Shutdown();
         return false;
      }

      // 3. Alokasikan Panel Manager (Task 304)
      CPanelManager *panel_mgr = new CPanelManager();
      m_panel_manager = (IPanelManager*)panel_mgr;
      if(m_panel_manager == NULL || !m_panel_manager.Init())
      {
         Print(TA_FRAMEWORK_PREFIX, "ERROR: GUI Manager gagal menginisialisasi Panel Manager.");
         Shutdown();
         return false;
      }

      m_is_ready = true;
      Print(TA_FRAMEWORK_PREFIX, "SUCCESS: GUI Manager berhasil diinisialisasi sepenuhnya.");
      return true;
   }

   virtual void Shutdown()
   {
      if(!m_is_ready && m_window_manager == NULL && m_panel_manager == NULL && m_widget_manager == NULL)
         return;

      Print(TA_FRAMEWORK_PREFIX, "GUI Manager: Mematikan Subsistem GUI...");

      // Hentikan sub-manajer dalam urutan terbalik
      if(m_panel_manager != NULL)
      {
         m_panel_manager.Shutdown();
         delete m_panel_manager;
         m_panel_manager = NULL;
      }

      if(m_window_manager != NULL)
      {
         m_window_manager.Shutdown();
         delete m_window_manager;
         m_window_manager = NULL;
      }

      if(m_widget_manager != NULL)
      {
         m_widget_manager.Shutdown();
         delete m_widget_manager;
         m_widget_manager = NULL;
      }

      m_is_ready = false;
      Print(TA_FRAMEWORK_PREFIX, "SUCCESS: GUI Manager berhasil dihentikan secara aman.");
   }

   virtual bool IsReady() const { return m_is_ready; }

   // Subsystem Accessors
   virtual IWindowManager* GetWindowManager() const { return m_window_manager; }
   virtual IPanelManager*  GetPanelManager() const    { return m_panel_manager; }
   virtual IWidgetManager* GetWidgetManager() const  { return m_widget_manager; }

   // Main Event loop routing for Chart Events (Mouse, Keyboard, etc.)
   virtual void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
   {
      if(!m_is_ready)
         return;

      // Teruskan event ke Window Manager, Panel Manager, dan Widget Manager
      if(m_widget_manager != NULL)
      {
         m_widget_manager.OnChartEvent(id, lparam, dparam, sparam);
      }
   }

   // Update loop for animations, dirty region rendering, and layout refreshes
   virtual void Update()
   {
      if(!m_is_ready)
         return;

      if(m_widget_manager != NULL)
      {
         m_widget_manager.Update();
      }
   }
};

#endif // TA_CGUI_MANAGER_MQH
