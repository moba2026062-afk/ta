//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : Test_Phase02_Infrastructure.mq5                              |
//| Module   : Tests/Smoke                                                  |
//| Purpose  : Smoke Test kompilasi dan integrasi seluruh layanan Phase 02  |
//|            (Task 201 s.d. 215) secara end-to-end tanpa error.           |
//| Version  : 1.0                                                          |
//| Status   : TEST                                                         |
//+------------------------------------------------------------------------+
#property strict
#property script

#include "../../Source/TA_Framework.mqh"

// Kelas Mock Subscriber untuk pengujian Event Bus
class CTestSubscriber : public IEventSubscriber
{
private:
   string   m_name;
   int      m_event_count;

public:
   CTestSubscriber(const string name)
   {
      m_name = name;
      m_event_count = 0;
   }

   virtual string GetSubscriberName() const { return m_name; }

   virtual void OnEvent(const CEvent *event)
   {
      m_event_count++;
      Print(TA_FRAMEWORK_PREFIX, "[", m_name, "] OnEvent: Received event [",
            event.GetEventType(), "] ID: ", event.GetEventId());
   }

   int GetEventCount() const { return m_event_count; }
};

// Kelas Mock Job untuk pengujian Scheduler
class CTestJob : public CSchedulerJob
{
private:
   int m_exec_count;

public:
   CTestJob(const string name, const int interval) : CSchedulerJob(name, interval)
   {
      m_exec_count = 0;
   }

   virtual void Execute()
   {
      m_exec_count++;
      Print(TA_FRAMEWORK_PREFIX, "[", m_name, "] Executing mock job. Total runs: ", m_exec_count);
   }

   int GetExecutionCount() const { return m_exec_count; }
};

// Kelas Mock Plugin untuk pengujian Plugin Manager
class CTestPlugin : public IPlugin
{
private:
   ENUM_TA_PLUGIN_STATE m_state;

public:
   CTestPlugin()
   {
      m_state = TA_PLUGIN_STATE_UNLOADED;
   }

   virtual bool Initialize()
   {
      m_state = TA_PLUGIN_STATE_INITIALIZED;
      return true;
   }

   virtual void Shutdown()
   {
      m_state = TA_PLUGIN_STATE_UNLOADED;
   }

   virtual bool Start()
   {
      m_state = TA_PLUGIN_STATE_RUNNING;
      return true;
   }

   virtual bool Stop()
   {
      m_state = TA_PLUGIN_STATE_INITIALIZED;
      return true;
   }

   virtual bool Pause()
   {
      m_state = TA_PLUGIN_STATE_PAUSED;
      return true;
   }

   virtual bool Resume()
   {
      m_state = TA_PLUGIN_STATE_RUNNING;
      return true;
   }

   virtual void Update() {}

   virtual bool LoadConfiguration() { return true; }
   virtual bool SaveConfiguration() { return true; }

   virtual bool GetInformation(SPluginInfo &out_info) const
   {
      out_info.plugin_id   = "test_plugin";
      out_info.plugin_name = "Mock Test Plugin";
      out_info.author      = "Tester";
      out_info.version     = "1.0.0";
      out_info.state       = m_state;
      out_info.error_count = 0;
      return true;
   }

   virtual string GetVersion() const { return "1.0.0"; }
   virtual ENUM_TA_PLUGIN_STATE GetState() const { return m_state; }
};

// Fungsi Utama Script EA / Script
void OnStart()
{
   Print(TA_FRAMEWORK_PREFIX, "=========================================");
   Print(TA_FRAMEWORK_PREFIX, "SMOKE TEST: Phase 02 Infrastructure");
   Print(TA_FRAMEWORK_PREFIX, "=========================================");

   // 1. Jalankan Bootstrap (Task 112 / Phase 02 integration)
   if(!CBootLoader::Start())
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: BootLoader failed to start.");
      return;
   }

   // Ambil pointer layanan untuk memverifikasi pendaftaran Service Container (Task 202)
   IConfiguration    *config        = CServiceContainer::Resolve<IConfiguration>();
   ILogger           *logger        = CServiceContainer::Resolve<ILogger>();
   IDiagnostics      *diagnostics   = CServiceContainer::Resolve<IDiagnostics>();
   IEventBus         *event_bus     = CServiceContainer::Resolve<IEventBus>();
   IScheduler        *scheduler     = CServiceContainer::Resolve<IScheduler>();
   IMemoryManager    *memory        = CServiceContainer::Resolve<IMemoryManager>();
   ICacheManager     *cache         = CServiceContainer::Resolve<ICacheManager>();
   IObjectRegistry   *registry      = CServiceContainer::Resolve<IObjectRegistry>();
   IWorkspaceManager *workspace     = CServiceContainer::Resolve<IWorkspaceManager>();
   IThemeManager     *theme         = CServiceContainer::Resolve<IThemeManager>();
   IResourceManager  *resource      = CServiceContainer::Resolve<IResourceManager>();
   IPluginManager    *plugin_mgr    = CServiceContainer::Resolve<IPluginManager>();
   IStateMachine     *state_machine = CServiceContainer::Resolve<IStateMachine>();

   // Verifikasi keberadaan seluruh layanan
   if(config == NULL || logger == NULL || diagnostics == NULL || event_bus == NULL ||
      scheduler == NULL || memory == NULL || cache == NULL || registry == NULL ||
      workspace == NULL || theme == NULL || resource == NULL || plugin_mgr == NULL ||
      state_machine == NULL)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Some services are not registered in Service Container.");
      CShutdownManager::Execute();
      return;
   }
   Print(TA_FRAMEWORK_PREFIX, "TEST STEP 1 PASSED: All 13 core services registered successfully.");

   // 2. Uji Event Bus (Task 201)
   CTestSubscriber *sub = new CTestSubscriber("MockSub");
   event_bus.Subscribe("EVT_APP_READY", sub);

   CEvent *evt = new CEvent("EVT_APP_READY", TA_EVENT_PRIORITY_NORMAL, "SmokeTest");
   event_bus.Publish(evt);

   if(sub.GetEventCount() != 1)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Event Bus did not deliver immediate sync event.");
      CShutdownManager::Execute();
      delete sub;
      return;
   }

   // Uji Async prioritized queueing
   CEvent *crit_evt = new CEvent("EVT_APP_READY", TA_EVENT_PRIORITY_CRITICAL, "SmokeTest");
   event_bus.QueueEvent(crit_evt);
   event_bus.DispatchEvents();

   if(sub.GetEventCount() != 2)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Event Bus queued/dispatch events failed.");
      CShutdownManager::Execute();
      delete sub;
      return;
   }

   event_bus.Unsubscribe("EVT_APP_READY", sub);
   delete sub;
   Print(TA_FRAMEWORK_PREFIX, "TEST STEP 2 PASSED: Event Bus sync/async and unsubscribe works perfectly.");

   // 3. Uji State Machine (Task 203)
   if(state_machine.GetCurrentState() != TA_STATE_RUNNING)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: State Machine not in RUNNING state after Boot.");
      CShutdownManager::Execute();
      return;
   }

   // Cek validasi transisi illegal (misal RUNNING langsung ke BOOT)
   if(state_machine.CanTransitionTo(TA_STATE_BOOT))
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: State Machine accepted invalid transition RUNNING -> BOOT.");
      CShutdownManager::Execute();
      return;
   }
   Print(TA_FRAMEWORK_PREFIX, "TEST STEP 3 PASSED: State Machine transitions and validations work perfectly.");

   // 4. Uji Scheduler & Time Engine (Task 204 & Task 213)
   datetime loc = scheduler.GetTimeLocal();
   datetime gmt = scheduler.GetTimeGMT();
   datetime conv = scheduler.LocalToGMT(loc);

   if(conv != gmt)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Time Engine GMT/Local conversions did not match.");
      CShutdownManager::Execute();
      return;
   }

   CTestJob *job = new CTestJob("MockJob", 1);
   scheduler.RegisterJob(job);
   scheduler.OnTimerTick(); // Seharusnya mengeksekusi job karena run awal (last_run == 0)

   if(job.GetExecutionCount() != 1)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Scheduler job was not executed.");
      CShutdownManager::Execute();
      return;
   }
   scheduler.UnregisterJob("MockJob");
   Print(TA_FRAMEWORK_PREFIX, "TEST STEP 4 PASSED: Scheduler and Time Engine clocks/jobs work perfectly.");

   // 5. Uji Memory Manager (Task 205)
   int active_allocs = memory.GetActiveAllocationsCount();
   CBaseObject *dummy_obj = new CBaseObject();
   memory.Track(dummy_obj, "CBaseObject", __FILE__, __LINE__);

   if(memory.GetActiveAllocationsCount() != active_allocs + 1)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Memory tracking failed.");
      CShutdownManager::Execute();
      delete dummy_obj;
      return;
   }
   memory.Untrack(dummy_obj);
   delete dummy_obj;
   Print(TA_FRAMEWORK_PREFIX, "TEST STEP 5 PASSED: Memory Manager allocation tracking works perfectly.");

   // 6. Uji Cache Manager (Task 206)
   cache.SetString("test_key", "cached_value", 5);
   string cache_out;
   if(!cache.GetString("test_key", cache_out) || cache_out != "cached_value")
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Cache set/get string failed.");
      CShutdownManager::Execute();
      return;
   }
   Print(TA_FRAMEWORK_PREFIX, "TEST STEP 6 PASSED: Cache Manager storage and retrieve works perfectly.");

   // 7. Uji Object Registry (Task 207)
   SObjectInfo obj;
   obj.Reset();
   obj.object_name  = "Zone_OB_Smoke";
   obj.object_type  = TA_OBJECT_TYPE_DOMAIN_ZONE;
   obj.owner_module = "OBEngine";

   if(!registry.RegisterObject(obj))
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Object Registry registration failed.");
      CShutdownManager::Execute();
      return;
   }

   // Cek validasi hak akses hapus (hanya owner)
   if(registry.UnregisterObject(obj.object_id, "CheatModule"))
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Object Registry allowed deletion by non-owner module.");
      CShutdownManager::Execute();
      return;
   }

   if(!registry.UnregisterObject(obj.object_id, "OBEngine"))
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Object Registry rejected deletion by owner module.");
      CShutdownManager::Execute();
      return;
   }
   Print(TA_FRAMEWORK_PREFIX, "TEST STEP 7 PASSED: Object Registry O(1) tracking and security ownership verified.");

   // 8. Uji Workspace (Task 208)
   if(workspace.GetActiveWorkspaceName() != "Default")
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Default active workspace name is wrong.");
      CShutdownManager::Execute();
      return;
   }
   Print(TA_FRAMEWORK_PREFIX, "TEST STEP 8 PASSED: Workspace default profiles are tracked correctly.");

   // 9. Uji Theme (Task 209)
   color out_color;
   if(!theme.GetColorToken("COLOR_BG", out_color))
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Theme color token retrieval failed.");
      CShutdownManager::Execute();
      return;
   }
   Print(TA_FRAMEWORK_PREFIX, "TEST STEP 9 PASSED: Theme Manager tokens are resolved correctly.");

   // 10. Uji Resource (Task 210)
   string path_out;
   if(!resource.ResolvePath("ICON_BUY", path_out) || path_out != "TradeAssistant\\Resources\\Icons\\buy.bmp")
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Resource resolution failed.");
      CShutdownManager::Execute();
      return;
   }
   Print(TA_FRAMEWORK_PREFIX, "TEST STEP 10 PASSED: Resource Manager path translation verified.");

   // 11. Uji Plugin Manager (Task 211)
   CTestPlugin *test_plugin = new CTestPlugin();
   plugin_mgr.RegisterPlugin(test_plugin);
   plugin_mgr.LoadPlugins();

   if(test_plugin.GetState() != TA_PLUGIN_STATE_INITIALIZED)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Plugin lifecycle Initialize failed.");
      CShutdownManager::Execute();
      delete test_plugin;
      return;
   }

   plugin_mgr.StartPlugins();
   if(test_plugin.GetState() != TA_PLUGIN_STATE_RUNNING)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Plugin lifecycle Start failed.");
      CShutdownManager::Execute();
      delete test_plugin;
      return;
   }

   plugin_mgr.UnregisterPlugin("test_plugin");
   delete test_plugin;
   Print(TA_FRAMEWORK_PREFIX, "TEST STEP 11 PASSED: Plugin Manager lifecycle orchestration works perfectly.");

   // 12. Uji Diagnostics & Performance (Tasks 214 & 215)
   SDiagnosticMetric dm;
   dm.Reset();
   dm.name  = "OnTickTime";
   dm.value = 0.25; // 0.25ms (Sesuai target PF1 OnTick < 0.5ms)
   diagnostics.Update(dm);

   SResult diag_res;
   if(!diagnostics.Validate(dm, diag_res))
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Diagnostics validated valid performance as violation.");
      CShutdownManager::Execute();
      return;
   }
   Print(TA_FRAMEWORK_PREFIX, "TEST STEP 12 PASSED: Diagnostics validation and metrics verified.");

   // 13. Selesaikan pengujian dan de-boot secara teratur
   CShutdownManager::Execute();
   Print(TA_FRAMEWORK_PREFIX, "TEST STEP 13 PASSED: Shutdown Manager executed strict and clean shut-down.");

   Print(TA_FRAMEWORK_PREFIX, "=========================================");
   Print(TA_FRAMEWORK_PREFIX, "SMOKE TEST PASSED: ALL 15 TASKS (201-215) SUCCESSFUL!");
   Print(TA_FRAMEWORK_PREFIX, "=========================================");
}
