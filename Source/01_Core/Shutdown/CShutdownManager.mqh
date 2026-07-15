//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : CShutdownManager.mqh                                         |
//| Purpose  : Shutdown Manager terpusat untuk mengorkestrasikan proses     |
//|            deinisialisasi (OnDeinit) secara ketat dalam urutan terbalik.|
//| Version  : 1.6                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_SHUTDOWN_MANAGER_MQH
#define TA_SHUTDOWN_MANAGER_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"
#include "../Bootstrap/CBootLoader.mqh"

class CShutdownManager
{
public:
   // Menjalankan urutan penutupan aman (SHUTDOWN ORDER) untuk seluruh layanan
   static void Execute()
   {
      if(!CBootLoader::IsBooted())
      {
         Print(TA_FRAMEWORK_PREFIX, "ShutdownManager: Framework belum/tidak aktif. Lewati penutupan.");
         return;
      }

      Print(TA_FRAMEWORK_PREFIX, "=========================================");
      Print(TA_FRAMEWORK_PREFIX, "ShutdownManager: Memulai Proses Shutdown...");
      Print(TA_FRAMEWORK_PREFIX, "=========================================");

      // Ambil referensi dari BootLoader
      IConfiguration      *config        = CBootLoader::GetConfig();
      ILogger             *logger        = CBootLoader::GetLogger();
      IDiagnostics        *diagnostics   = CBootLoader::GetDiagnostics();
      IEventBus           *event_bus     = CBootLoader::GetEventBus();
      IScheduler          *scheduler     = CBootLoader::GetScheduler();
      IMemoryManager      *memory        = CBootLoader::GetMemory();
      ICacheManager       *cache         = CBootLoader::GetCache();
      IObjectRegistry     *registry      = CBootLoader::GetRegistry();
      IWorkspaceManager   *workspace     = CBootLoader::GetWorkspace();
      IThemeManager       *theme         = CBootLoader::GetTheme();
      IResourceManager    *resource      = CBootLoader::GetResource();
      IPluginManager      *plugin        = CBootLoader::GetPlugin();
      IStateMachine       *state_machine = CBootLoader::GetStateMachine();
      IPerformanceMonitor *performance   = CBootLoader::GetPerformance();
      IGUIManager         *gui_mgr       = CBootLoader::GetGUI();

      // Langkah 1: Transisi State ke SHUTDOWN dan TERMINATED
      if(state_machine != NULL && state_machine.IsReady())
      {
         state_machine.TransitionTo(TA_STATE_SHUTDOWN);
      }

      // Langkah 1.5: Matikan GUI Manager (Phase 3) sebelum melepaskan service di bawahnya
      if(gui_mgr != NULL && gui_mgr.IsReady())
      {
         gui_mgr.Shutdown();
         Print(TA_FRAMEWORK_PREFIX, "ShutdownManager: GUI Manager Stopped.");
      }

      // Langkah 2: Matikan Performance Monitor
      if(performance != NULL && performance.IsReady())
      {
         performance.Shutdown();
         Print(TA_FRAMEWORK_PREFIX, "ShutdownManager: Performance Monitor Stopped.");
      }

      // Langkah 3: Matikan Plugin Manager
      if(plugin != NULL && plugin.IsReady())
      {
         plugin.Shutdown();
         Print(TA_FRAMEWORK_PREFIX, "ShutdownManager: Plugin Manager Stopped.");
      }

      // Langkah 4: Matikan Resource Manager
      if(resource != NULL && resource.IsReady())
      {
         resource.Shutdown();
         Print(TA_FRAMEWORK_PREFIX, "ShutdownManager: Resource Manager Stopped.");
      }

      // Langkah 5: Matikan Theme Manager
      if(theme != NULL && theme.IsReady())
      {
         theme.Shutdown();
         Print(TA_FRAMEWORK_PREFIX, "ShutdownManager: Theme Manager Stopped.");
      }

      // Langkah 6: Matikan Workspace Manager
      if(workspace != NULL && workspace.IsReady())
      {
         workspace.Shutdown();
         Print(TA_FRAMEWORK_PREFIX, "ShutdownManager: Workspace Manager Stopped.");
      }

      // Langkah 7: Matikan Object Registry
      if(registry != NULL && registry.IsReady())
      {
         registry.Shutdown();
         Print(TA_FRAMEWORK_PREFIX, "ShutdownManager: Object Registry Stopped.");
      }

      // Langkah 8: Matikan Cache Manager
      if(cache != NULL && cache.IsReady())
      {
         cache.Shutdown();
         Print(TA_FRAMEWORK_PREFIX, "ShutdownManager: Cache Manager Stopped.");
      }

      // Langkah 9: Matikan Memory Manager
      if(memory != NULL && memory.IsReady())
      {
         memory.Shutdown();
         Print(TA_FRAMEWORK_PREFIX, "ShutdownManager: Memory Manager Stopped.");
      }

      // Langkah 10: Matikan Scheduler
      if(scheduler != NULL && scheduler.IsReady())
      {
         scheduler.Shutdown();
         Print(TA_FRAMEWORK_PREFIX, "ShutdownManager: Scheduler Service Stopped.");
      }

      // Langkah 11: Matikan Event Bus
      if(event_bus != NULL && event_bus.IsReady())
      {
         event_bus.Shutdown();
         Print(TA_FRAMEWORK_PREFIX, "ShutdownManager: Event Bus Stopped.");
      }

      // Langkah 12: Matikan Diagnostics
      if(diagnostics != NULL && diagnostics.IsReady())
      {
         string report_path = "Logs\\Performance\\shutdown_diagnostics.csv";
         string report_content;
         diagnostics.Export(report_path, report_content);
         diagnostics.Shutdown();
         Print(TA_FRAMEWORK_PREFIX, "ShutdownManager: Diagnostics Service Stopped.");
      }

      // Langkah 13: Matikan Logger (Flush sisa log)
      if(logger != NULL && logger.IsReady())
      {
         logger.Info(TA_LOG_CATEGORY_SYSTEM, "SHUTDOWN", __FUNCTION__,
                     "ShutdownManager: Seluruh antrean log berhasil diflush. Logger berhenti.");
         logger.Shutdown();
         Print(TA_FRAMEWORK_PREFIX, "ShutdownManager: Logger Service Stopped.");
      }

      // Langkah 14: Matikan Configuration
      if(config != NULL && config.IsReady())
      {
         config.Shutdown();
         Print(TA_FRAMEWORK_PREFIX, "ShutdownManager: Configuration Service Stopped.");
      }

      // Akhiri dengan Terminated state jika dimungkinkan
      if(state_machine != NULL && state_machine.IsReady())
      {
         state_machine.TransitionTo(TA_STATE_TERMINATED);
         state_machine.Shutdown();
         Print(TA_FRAMEWORK_PREFIX, "ShutdownManager: State Machine Stopped.");
      }

      // Langkah 15: Hapus seluruh alokasi memori layanan (Destroy)
      CBootLoader::Destroy();

      Print(TA_FRAMEWORK_PREFIX, "ShutdownManager: Shutdown COMPLETED.");
      Print(TA_FRAMEWORK_PREFIX, "=========================================");
   }
};

#endif // TA_SHUTDOWN_MANAGER_MQH
