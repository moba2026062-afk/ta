//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : StateMachineTypes.mqh                                        |
//| Module   : 02_Services/StateMachine                                     |
//| Task     : 203 - State Machine Service                                  |
//| Purpose  : Tipe dasar dan status aplikasi (Framework States)            |
//|            sesuai dengan STATE_MACHINE_SPEC.md Section 4.               |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_STATE_MACHINE_TYPES_MQH
#define TA_STATE_MACHINE_TYPES_MQH

enum ENUM_TA_FRAMEWORK_STATE
{
   TA_STATE_BOOT = 0,
   TA_STATE_INITIALIZING,
   TA_STATE_LOADING_CONFIGURATION,
   TA_STATE_LOADING_SERVICES,
   TA_STATE_LOADING_PLUGINS,
   TA_STATE_LOADING_WORKSPACE,
   TA_STATE_READY,
   TA_STATE_RUNNING,
   TA_STATE_PAUSED,
   TA_STATE_SAVING,
   TA_STATE_SHUTDOWN,
   TA_STATE_TERMINATED,
   TA_STATE_ERROR
};

// Helper untuk konversi state enum ke string (STATE_MACHINE_SPEC.md Section 14)
string TA_FrameworkStateToString(const ENUM_TA_FRAMEWORK_STATE state)
{
   switch(state)
   {
      case TA_STATE_BOOT:                  return "BOOT";
      case TA_STATE_INITIALIZING:          return "INITIALIZING";
      case TA_STATE_LOADING_CONFIGURATION: return "LOADING_CONFIGURATION";
      case TA_STATE_LOADING_SERVICES:      return "LOADING_SERVICES";
      case TA_STATE_LOADING_PLUGINS:       return "LOADING_PLUGINS";
      case TA_STATE_LOADING_WORKSPACE:      return "LOADING_WORKSPACE";
      case TA_STATE_READY:                  return "READY";
      case TA_STATE_RUNNING:                return "RUNNING";
      case TA_STATE_PAUSED:                 return "PAUSED";
      case TA_STATE_SAVING:                 return "SAVING";
      case TA_STATE_SHUTDOWN:               return "SHUTDOWN";
      case TA_STATE_TERMINATED:             return "TERMINATED";
      case TA_STATE_ERROR:                  return "ERROR";
      default:                              return "UNKNOWN";
   }
}

#endif // TA_STATE_MACHINE_TYPES_MQH
