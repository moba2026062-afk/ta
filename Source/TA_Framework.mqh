//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : TA_Framework.mqh                                             |
//| Module   : Source (Root Include)                                        |
//| Purpose  : Central Include resmi TradeAssistant Framework -- menyatukan |
//|            seluruh berkas header, types, services, bootstrap, dan       |
//|            shutdown agar dapat diimpor sekali jalan oleh Expert Advisor.|
//| Version  : 1.7                                                          |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| RECONCILIATION NOTE (v1.6 -> v1.7, Sesi 38, Phase 03 Integration) :     |
//|     Ditambahkan ekspor seluruh header tipe dan interface dari           |
//|     Phase 03 (GUI Framework) serta makro jalan pintas TA_GetGUI()       |
//|     sehingga module luar dapat memanfaatkan GUI API secara aman.       |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_FRAMEWORK_ENTRY_POINT_MQH
#define TA_FRAMEWORK_ENTRY_POINT_MQH

//==========================================================================
// STEP 1 - FOUNDATION LAYER (00_Foundation/)
//==========================================================================
#include "00_Foundation/Common/TA_Namespace.mqh"
#include "00_Foundation/Types/TA_BaseTypes.mqh"
#include "00_Foundation/Types/TA_GlobalEnum.mqh"
#include "00_Foundation/Types/TA_CommonStruct.mqh"
#include "00_Foundation/Constants/TA_GlobalConstant.mqh"
#include "00_Foundation/Utility/TA_StringUtil.mqh"
#include "00_Foundation/Utility/TA_MathUtil.mqh"
#include "00_Foundation/Utility/TA_ArrayUtil.mqh"
#include "00_Foundation/Error/TA_ErrorEnum.mqh"
#include "00_Foundation/Error/TA_ErrorCode.mqh"
#include "00_Foundation/Error/TA_ErrorContract.mqh"
#include "00_Foundation/Build/TA_BuildInfo.mqh"
#include "00_Foundation/Version/TA_VersionInfo.mqh"

//==========================================================================
// STEP 2 - CORE INTERFACES & SERVICES LAYER (02_Services/)
//==========================================================================
#include "02_Services/ServiceContainer/CServiceContainer.mqh"
#include "02_Services/Configuration/IConfiguration.mqh"
#include "02_Services/Logger/ILogger.mqh"
#include "02_Services/Diagnostics/IDiagnostics.mqh"
#include "02_Services/EventBus/IEventBus.mqh"
#include "02_Services/Scheduler/IScheduler.mqh"
#include "02_Services/Memory/IMemoryManager.mqh"
#include "02_Services/Cache/ICacheManager.mqh"
#include "02_Services/Registry/IObjectRegistry.mqh"
#include "02_Services/Workspace/IWorkspaceManager.mqh"
#include "02_Services/Theme/IThemeManager.mqh"
#include "02_Services/Resource/IResourceManager.mqh"
#include "02_Services/Plugin/IPluginManager.mqh"
#include "02_Services/StateMachine/IStateMachine.mqh"
#include "02_Services/Performance/IPerformanceMonitor.mqh"

//==========================================================================
// STEP 2.5 - GUI INTERFACES & TYPES LAYER (04_GUI/)
//==========================================================================
#include "04_GUI/Core/GUITypes.mqh"
#include "04_GUI/Core/IGUIManager.mqh"
#include "04_GUI/Widget/UIControl.mqh"
#include "04_GUI/Widget/IWidgetManager.mqh"
#include "04_GUI/Window/IWindowManager.mqh"
#include "04_GUI/Panel/IPanelManager.mqh"
#include "04_GUI/Layout/ILayoutManager.mqh"

//==========================================================================
// STEP 3 - BOOTSTRAP & SHUTDOWN KERNEL LAYER (01_Core/)
//==========================================================================
#include "01_Core/Startup/TA_StartupValidation.mqh"
#include "01_Core/Bootstrap/CBootLoader.mqh"
#include "01_Core/Shutdown/CShutdownManager.mqh"

//==========================================================================
// STEP 4 - SHORTCUT MAKRO AKSES LAYANAN GLOBAL
//==========================================================================
#define TA_GetConfig()        CBootLoader::GetConfig()
#define TA_GetLogger()        CBootLoader::GetLogger()
#define TA_GetDiagnostics()   CBootLoader::GetDiagnostics()
#define TA_GetEventBus()      CBootLoader::GetEventBus()
#define TA_GetScheduler()     CBootLoader::GetScheduler()
#define TA_GetMemory()        CBootLoader::GetMemory()
#define TA_GetCache()         CBootLoader::GetCache()
#define TA_GetRegistry()      CBootLoader::GetRegistry()
#define TA_GetWorkspace()     CBootLoader::GetWorkspace()
#define TA_GetTheme()         CBootLoader::GetTheme()
#define TA_GetResource()      CBootLoader::GetResource()
#define TA_GetPlugin()        CBootLoader::GetPlugin()
#define TA_GetStateMachine()  CBootLoader::GetStateMachine()
#define TA_GetPerformance()   CBootLoader::GetPerformance()
#define TA_GetGUI()           CBootLoader::GetGUI()

#endif // TA_FRAMEWORK_ENTRY_POINT_MQH
