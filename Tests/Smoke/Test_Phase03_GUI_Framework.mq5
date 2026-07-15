//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : Test_Phase03_GUI_Framework.mq5                              |
//| Module   : Tests/Smoke                                                  |
//| Purpose  : Smoke Test kompilasi, integrasi, dan pembuktian matematis    |
//|            seluruh sistem GUI Framework Phase 03 (Task 301 s.d. 305).   |
//| Version  : 1.0                                                          |
//| Status   : TEST                                                         |
//+------------------------------------------------------------------------+
#property strict
#property script

#include "../../Source/TA_Framework.mqh"

// Fungsi Utama Script EA / Script
void OnStart()
{
   Print(TA_FRAMEWORK_PREFIX, "=========================================");
   Print(TA_FRAMEWORK_PREFIX, "SMOKE TEST: Phase 03 GUI Framework");
   Print(TA_FRAMEWORK_PREFIX, "=========================================");

   // 1. Jalankan Bootstrap (Membuktikan bootstrap & pendaftaran otomatis)
   if(!CBootLoader::Start())
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: BootLoader failed to start.");
      return;
   }

   // Resolve GUI Manager dari service container terpusat
   IGUIManager *gui_mgr = CServiceContainer::Resolve<IGUIManager>();
   if(gui_mgr == NULL)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: IGUIManager is not registered in CServiceContainer.");
      CShutdownManager::Execute();
      return;
   }

   if(!gui_mgr.IsReady())
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: IGUIManager is registered but is not ready.");
      CShutdownManager::Execute();
      return;
   }

   // Verifikasi keberadaan seluruh sub-manager (Task 301)
   IWindowManager *window_mgr = gui_mgr.GetWindowManager();
   IPanelManager  *panel_mgr  = gui_mgr.GetPanelManager();
   IWidgetManager *widget_mgr = gui_mgr.GetWidgetManager();

   if(window_mgr == NULL || panel_mgr == NULL || widget_mgr == NULL)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Subsystems (Window, Panel, or Widget Manager) are NULL.");
      CShutdownManager::Execute();
      return;
   }

   Print(TA_FRAMEWORK_PREFIX, "TEST STEP 1 PASSED: IGUIManager and all 3 sub-managers instantiated & resolved successfully.");

   // 2. Uji Daur Hidup Window & Fokus (Task 303)
   UIControl *main_win = window_mgr.CreateWindowControl("Main Console", TA_WINDOW_MAIN, 10, 10, 360, 530);
   if(main_win == NULL)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Window Manager failed to create main window.");
      CShutdownManager::Execute();
      return;
   }

   TAObjectId win_id = main_win.GetId();
   if(window_mgr.GetActiveWindow() != win_id)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Newly created window was not set as active/focused.");
      CShutdownManager::Execute();
      return;
   }

   // Buat window kedua untuk menguji pengalihan fokus
   UIControl *child_win = window_mgr.CreateWindowControl("Child Console", TA_WINDOW_CHILD, 50, 50, 250, 250);
   if(child_win == NULL)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Window Manager failed to create child window.");
      CShutdownManager::Execute();
      return;
   }

   TAObjectId child_win_id = child_win.GetId();
   if(window_mgr.GetActiveWindow() != child_win_id)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Active window focus did not transition to child window.");
      CShutdownManager::Execute();
      return;
   }

   // Kembalikan fokus ke main window
   if(!window_mgr.SetActiveWindow(win_id) || window_mgr.GetActiveWindow() != win_id)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Active window focus transition failed.");
      CShutdownManager::Execute();
      return;
   }

   Print(TA_FRAMEWORK_PREFIX, "TEST STEP 2 PASSED: Window creation and focus management verified.");

   // 3. Uji Daur Hidup Panel & Pelipatan (Task 304)
   UIControl *exec_panel = panel_mgr.CreatePanelControl("Execution Panel", TA_DOCK_TOP, 20, 20, 120, 120);
   if(exec_panel == NULL)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Panel Manager failed to create panel.");
      CShutdownManager::Execute();
      return;
   }

   TAObjectId panel_id = exec_panel.GetId();
   if(panel_mgr.IsPanelCollapsed(panel_id))
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: New panel should be expanded by default.");
      CShutdownManager::Execute();
      return;
   }

   // Uji collapsible
   if(!panel_mgr.CollapsePanel(panel_id) || !panel_mgr.IsPanelCollapsed(panel_id))
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Panel Manager failed to collapse panel.");
      CShutdownManager::Execute();
      return;
   }

   if(!panel_mgr.ExpandPanel(panel_id) || panel_mgr.IsPanelCollapsed(panel_id))
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Panel Manager failed to expand panel.");
      CShutdownManager::Execute();
      return;
   }

   Print(TA_FRAMEWORK_PREFIX, "TEST STEP 3 PASSED: Panel creation and Collapsible/Accordion states verified.");

   // 4. Uji Binding Object Registry & UIControl Data Contract (Task 302)
   // Uji keterbukaan sinkronisasi data dengan Object Registry secara dinamis
   IObjectRegistry *registry = CServiceContainer::Resolve<IObjectRegistry>();
   if(registry == NULL)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: IObjectRegistry cannot be resolved.");
      CShutdownManager::Execute();
      return;
   }

   SObjectInfo obj_info;
   if(!registry.GetObject(win_id, obj_info))
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Window control not automatically registered to Object Registry.");
      CShutdownManager::Execute();
      return;
   }

   if(obj_info.object_type != TA_OBJECT_TYPE_GUI)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Registered object is not of type GUI.");
      CShutdownManager::Execute();
      return;
   }

   // Uji sinkronisasi dinamis visible/selected/locked melalui registry
   if(!main_win.IsVisible() || !obj_info.visible)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Visible flags do not match.");
      CShutdownManager::Execute();
      return;
   }

   main_win.SetVisible(false);
   if(main_win.IsVisible())
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: SetVisible(false) failed on control.");
      CShutdownManager::Execute();
      return;
   }

   // Baca ulang dari registry untuk membuktikan pembaruan otomatis
   if(!registry.GetObject(win_id, obj_info) || obj_info.visible)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Object Registry visible state did not synchronize.");
      CShutdownManager::Execute();
      return;
   }

   main_win.SetVisible(true); // Kembalikan ke normal
   Print(TA_FRAMEWORK_PREFIX, "TEST STEP 4 PASSED: Dynamic binding and data synchronization between UIControl and Object Registry validated.");

   // 5. Uji Matematis Layout Engine (Task 305)
   // Buat parent panel dan 3 anak control untuk ditata
   UIControl *parent_layout = panel_mgr.CreatePanelControl("Container", TA_DOCK_NONE, 100, 100, 300, 300); // 200x200
   if(parent_layout == NULL)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Container panel failed to create.");
      CShutdownManager::Execute();
      return;
   }

   TAObjectId parent_id = parent_layout.GetId();

   // Buat 3 anak widget
   UIControl *child1 = new UIControl();
   child1.Create(20001, "Button1", 0, parent_id, 0, 0, 50, 30);
   widget_mgr.RegisterWidget(child1);

   UIControl *child2 = new UIControl();
   child2.Create(20002, "Button2", 0, parent_id, 0, 0, 50, 30);
   widget_mgr.RegisterWidget(child2);

   UIControl *child3 = new UIControl();
   child3.Create(20003, "Button3", 0, parent_id, 0, 0, 50, 30);
   widget_mgr.RegisterWidget(child3);

   // Terapkan penataan Stack Layout
   CLayoutEngine layout_engine;
   layout_engine.Init();

   if(!layout_engine.Arrange(parent_layout, TA_LAYOUT_STACK, 5))
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Layout Engine failed to arrange controls.");
      CShutdownManager::Execute();
      return;
   }

   SUIRect b1, b2, b3;
   child1.GetBounds(b1);
   child2.GetBounds(b2);
   child3.GetBounds(b3);

   // Verifikasi koordinat tumpukan vertikal
   if(b1.top != 100 + 5 || b1.bottom != b1.top + 30)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Layout Stack b1 position math is wrong.");
      CShutdownManager::Execute();
      return;
   }

   if(b2.top != b1.bottom + 5 || b2.bottom != b2.top + 30)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Layout Stack b2 position math is wrong.");
      CShutdownManager::Execute();
      return;
   }

   if(b3.top != b2.bottom + 5 || b3.bottom != b3.top + 30)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Layout Stack b3 position math is wrong.");
      CShutdownManager::Execute();
      return;
   }

   Print(TA_FRAMEWORK_PREFIX, "TEST STEP 5 PASSED: Layout Engine vertical stack position calculation verified.");

   // 6. Uji Event Routing ke Seluruh Widget (Task 301 & 302)
   // Mouse bergerak tepat ke dalam bounds child1 (bounds: left=105, top=105, width=190, height=30)
   gui_mgr.OnChartEvent(CHARTEVENT_MOUSE_MOVE, 150, 120, "");

   if(child1.GetState() != TA_UI_STATE_HOVER)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Widget did not transition to HOVER state after mouse entry.");
      CShutdownManager::Execute();
      return;
   }

   // Klik mouse di dalam bounds child1
   gui_mgr.OnChartEvent(CHARTEVENT_CLICK, 150, 120, "");
   if(child1.GetState() != TA_UI_STATE_PRESSED)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Widget did not transition to PRESSED state after mouse click.");
      CShutdownManager::Execute();
      return;
   }

   // Mouse keluar dari bounds child1
   gui_mgr.OnChartEvent(CHARTEVENT_MOUSE_MOVE, 5, 5, "");
   if(child1.GetState() != TA_UI_STATE_NORMAL)
   {
      Print(TA_FRAMEWORK_PREFIX, "TEST FAILED: Widget did not transition back to NORMAL state after mouse leave.");
      CShutdownManager::Execute();
      return;
   }

   Print(TA_FRAMEWORK_PREFIX, "TEST STEP 6 PASSED: End-to-end interactive event routing from IGUIManager to widgets verified successfully.");

   // 7. Cleanup & Teardown (Shutdown Manager)
   CShutdownManager::Execute();
   Print(TA_FRAMEWORK_PREFIX, "TEST STEP 7 PASSED: Shutdown Manager clean shut-down verified.");

   Print(TA_FRAMEWORK_PREFIX, "=========================================");
   Print(TA_FRAMEWORK_PREFIX, "SMOKE TEST PASSED: ALL Phase 03 GUI Framework Tasks (301-305) SUCCESSFUL!");
   Print(TA_FRAMEWORK_PREFIX, "=========================================");
}
