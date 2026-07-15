//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : CBootLoader.mqh                                              |
//| Module   : 01_Core/Bootstrap                                            |
//| Purpose  : Boot Loader terpusat untuk mengorkestrasikan urutan          |
//|            inisialisasi (OnInit) Framework secara ketat dan aman,       |
//|            mendukung seluruh layanan Phase 02 dan Phase 03.             |
//| Version  : 1.6                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_BOOT_LOADER_MQH
#define TA_BOOT_LOADER_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"
#include "../../00_Foundation/Types/TA_GlobalEnum.mqh"
#include "../../00_Foundation/Build/TA_BuildInfo.mqh"
#include "../../02_Services/ServiceContainer/CServiceContainer.mqh"
#include "../../02_Services/Configuration/CConfiguration.mqh"
#include "../../02_Services/Logger/CLogger.mqh"
#include "../../02_Services/Diagnostics/CDiagnostics.mqh"
#include "../../02_Services/EventBus/CEventBus.mqh"
#include "../../02_Services/Scheduler/CScheduler.mqh"
#include "../../02_Services/Memory/CMemoryManager.mqh"
#include "../../02_Services/Cache/CCacheManager.mqh"
#include "../../02_Services/Registry/CObjectRegistry.mqh"
#include "../../02_Services/Workspace/CWorkspaceManager.mqh"
#include "../../02_Services/Theme/CThemeManager.mqh"
#include "../../02_Services/Resource/CResourceManager.mqh"
#include "../../02_Services/Plugin/CPluginManager.mqh"
#include "../../02_Services/StateMachine/CStateMachine.mqh"
#include "../../02_Services/Performance/CPerformanceMonitor.mqh"
#include "../../04_GUI/Core/IGUIManager.mqh"
#include "../../04_GUI/Core/CGUIManager.mqh"
#include "../Startup/TA_StartupValidation.mqh"

class CBootLoader
{
private:
   static bool                 m_is_booted;
   static CConfiguration    *m_config_service;
   static CLogger           *m_logger_service;
   static CDiagnostics      *m_diagnostics_service;
   static CEventBus         *m_event_bus_service;
   static CScheduler        *m_scheduler_service;
   static CMemoryManager    *m_memory_service;
   static CCacheManager     *m_cache_service;
   static CObjectRegistry   *m_registry_service;
   static CWorkspaceManager *m_workspace_service;
   static CThemeManager     *m_theme_service;
   static CResourceManager  *m_resource_service;
   static CPluginManager    *m_plugin_service;
   static CStateMachine     *m_state_machine_service;
   static CPerformanceMonitor *m_performance_service;
   static CGUIManager       *m_gui_manager;

public:
   // Static Resolvers Fallback
   static IConfiguration*    GetConfig()         { return m_config_service; }
   static ILogger*           GetLogger()         { return m_logger_service; }
   static IDiagnostics*      GetDiagnostics()    { return m_diagnostics_service; }
   static IEventBus*         GetEventBus()       { return m_event_bus_service; }
   static IScheduler*        GetScheduler()      { return m_scheduler_service; }
   static IMemoryManager*    GetMemory()         { return m_memory_service; }
   static ICacheManager*     GetCache()          { return m_cache_service; }
   static IObjectRegistry*   GetRegistry()       { return m_registry_service; }
   static IWorkspaceManager* GetWorkspace()      { return m_workspace_service; }
   static IThemeManager*     GetTheme()          { return m_theme_service; }
   static IResourceManager*  GetResource()       { return m_resource_service; }
   static IPluginManager*    GetPlugin()         { return m_plugin_service; }
   static IStateMachine*     GetStateMachine()   { return m_state_machine_service; }
   static IPerformanceMonitor* GetPerformance()  { return m_performance_service; }
   static IGUIManager*       GetGUI()            { return m_gui_manager; }

   static bool IsBooted() { return m_is_booted; }

   // Startup Orchestration (STARTUP ORDER - SERVICE_CONTAINER_SPEC.md Section 13)
   static bool Start()
   {
      if(m_is_booted)
      {
         Print(TA_FRAMEWORK_PREFIX, "BootLoader: Sudah booted, inisialisasi ganda diabaikan.");
         return true;
      }

      Print(TA_FRAMEWORK_PREFIX, "=========================================");
      Print(TA_FRAMEWORK_PREFIX, "BootLoader: Memulai Bootstrap Urutan...");
      Print(TA_FRAMEWORK_PREFIX, "=========================================");

      // Pre-flight checks
      SResult val_res = CStartupValidation::PerformPreFlightChecks();
      if(!val_res.IsSuccess())
      {
         Print(TA_FRAMEWORK_PREFIX, "FATAL: " + val_res.message);
         return false;
      }

      SBuildInfo build = TA_GetBuildInfo();

      // Alokasikan instans baru untuk seluruh layanan Phase 02 & Phase 03
      m_config_service        = new CConfiguration();
      m_logger_service        = new CLogger();
      m_diagnostics_service   = new CDiagnostics();
      m_event_bus_service     = new CEventBus();
      m_scheduler_service     = new CScheduler();
      m_memory_service        = new CMemoryManager();
      m_cache_service         = new CCacheManager();
      m_registry_service      = new CObjectRegistry();
      m_workspace_service     = new CWorkspaceManager();
      m_theme_service         = new CThemeManager();
      m_resource_service      = new CResourceManager();
      m_plugin_service        = new CPluginManager();
      m_state_machine_service = new CStateMachine();
      m_performance_service   = new CPerformanceMonitor();
      m_gui_manager           = new CGUIManager();

      // Registrasi ke Service Container terpusat (Task 202)
      CServiceContainer::Register<IConfiguration>(m_config_service);
      CServiceContainer::Register<ILogger>(m_logger_service);
      CServiceContainer::Register<IDiagnostics>(m_diagnostics_service);
      CServiceContainer::Register<IEventBus>(m_event_bus_service);
      CServiceContainer::Register<IScheduler>(m_scheduler_service);
      CServiceContainer::Register<IMemoryManager>(m_memory_service);
      CServiceContainer::Register<ICacheManager>(m_cache_service);
      CServiceContainer::Register<IObjectRegistry>(m_registry_service);
      CServiceContainer::Register<IWorkspaceManager>(m_workspace_service);
      CServiceContainer::Register<IThemeManager>(m_theme_service);
      CServiceContainer::Register<IResourceManager>(m_resource_service);
      CServiceContainer::Register<IPluginManager>(m_plugin_service);
      CServiceContainer::Register<IStateMachine>(m_state_machine_service);
      CServiceContainer::Register<IPerformanceMonitor>(m_performance_service);
      CServiceContainer::Register<IGUIManager>(m_gui_manager);

      // Inisialisasi sekuensial berdasarkan dependensi
      if(!m_config_service.Init())         return false;

      SLoggerConfig log_config;
      log_config.Reset();
      log_config.framework_version = build.version;
      log_config.dev_mode          = false;
      log_config.min_level         = TA_LOG_LEVEL_INFO;
      if(!m_logger_service.Init(log_config)) return false;
      m_logger_service.UpdateFromConfig(m_config_service);

      if(!m_diagnostics_service.Init())   return false;
      if(!m_event_bus_service.Init())     return false;
      if(!m_scheduler_service.Init())     return false;
      if(!m_memory_service.Init())        return false;
      if(!m_cache_service.Init())         return false;
      if(!m_registry_service.Init())      return false;
      if(!m_workspace_service.Init())     return false;
      if(!m_theme_service.Init())         return false;
      if(!m_resource_service.Init())      return false;
      if(!m_plugin_service.Init())        return false;
      if(!m_state_machine_service.Init()) return false;
      if(!m_performance_service.Init())   return false;
      if(!m_gui_manager.Init())           return false; // Inisialisasi GUI Manager (Task 301)

      // Jalankan transisi state machine terstruktur (Task 203)
      m_state_machine_service.TransitionTo(TA_STATE_INITIALIZING);
      m_state_machine_service.TransitionTo(TA_STATE_LOADING_CONFIGURATION);
      m_state_machine_service.TransitionTo(TA_STATE_LOADING_SERVICES);

      // Load plugins dan workspace
      m_state_machine_service.TransitionTo(TA_STATE_LOADING_PLUGINS);
      m_plugin_service.LoadPlugins();

      m_state_machine_service.TransitionTo(TA_STATE_LOADING_WORKSPACE);
      m_workspace_service.LoadWorkspace("Default");

      m_state_machine_service.TransitionTo(TA_STATE_READY);
      m_state_machine_service.TransitionTo(TA_STATE_RUNNING);

      // Berhasil
      m_logger_service.Info(TA_LOG_CATEGORY_SYSTEM, "BOOT", __FUNCTION__,
                            "Bootstrap seluruh layanan Phase 02 & 03 (GUI) berhasil dirampungkan.");

      m_is_booted = true;
      return true;
   }

   static void Destroy()
   {
      CServiceContainer::ClearRegistry();

      if(m_gui_manager != NULL)           { delete m_gui_manager;           m_gui_manager = NULL; }
      if(m_performance_service != NULL)   { delete m_performance_service;   m_performance_service = NULL; }
      if(m_state_machine_service != NULL) { delete m_state_machine_service; m_state_machine_service = NULL; }
      if(m_plugin_service != NULL)        { delete m_plugin_service;        m_plugin_service = NULL; }
      if(m_resource_service != NULL)      { delete m_resource_service;      m_resource_service = NULL; }
      if(m_theme_service != NULL)          { delete m_theme_service;          m_theme_service = NULL; }
      if(m_workspace_service != NULL)      { delete m_workspace_service;      m_workspace_service = NULL; }
      if(m_registry_service != NULL)       { delete m_registry_service;       m_registry_service = NULL; }
      if(m_cache_service != NULL)          { delete m_cache_service;          m_cache_service = NULL; }
      if(m_memory_service != NULL)         { delete m_memory_service;         m_memory_service = NULL; }
      if(m_scheduler_service != NULL)      { delete m_scheduler_service;      m_scheduler_service = NULL; }
      if(m_event_bus_service != NULL)      { delete m_event_bus_service;      m_event_bus_service = NULL; }
      if(m_diagnostics_service != NULL)   { delete m_diagnostics_service;   m_diagnostics_service = NULL; }
      if(m_logger_service != NULL)         { delete m_logger_service;         m_logger_service = NULL; }
      if(m_config_service != NULL)         { delete m_config_service;         m_config_service = NULL; }

      m_is_booted = false;
   }
};

// Inisialisasi static members
bool               CBootLoader::m_is_booted = false;
CConfiguration    *CBootLoader::m_config_service = NULL;
CLogger           *CBootLoader::m_logger_service = NULL;
CDiagnostics      *CBootLoader::m_diagnostics_service = NULL;
CEventBus         *CBootLoader::m_event_bus_service = NULL;
CScheduler        *CBootLoader::m_scheduler_service = NULL;
CMemoryManager    *CBootLoader::m_memory_service = NULL;
CCacheManager     *CBootLoader::m_cache_service = NULL;
CObjectRegistry   *CBootLoader::m_registry_service = NULL;
CWorkspaceManager *CBootLoader::m_workspace_service = NULL;
CThemeManager     *CBootLoader::m_theme_service = NULL;
CResourceManager  *CBootLoader::m_resource_service = NULL;
CPluginManager    *CBootLoader::m_plugin_service = NULL;
CStateMachine     *CBootLoader::m_state_machine_service = NULL;
CPerformanceMonitor *CBootLoader::m_performance_service = NULL;
CGUIManager       *CBootLoader::m_gui_manager = NULL;

#endif // TA_BOOT_LOADER_MQH
