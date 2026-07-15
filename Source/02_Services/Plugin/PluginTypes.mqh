//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : PluginTypes.mqh                                              |
//| Module   : 02_Services/Plugin                                           |
//| Task     : 211 - Plugin Manager                                         |
//| Purpose  : Deklarasi tipe dan struktur metadata Plugin                  |
//|            sesuai dengan PLUGIN_SDK_SPEC.md.                            |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_PLUGIN_TYPES_MQH
#define TA_PLUGIN_TYPES_MQH

enum ENUM_TA_PLUGIN_STATE
{
   TA_PLUGIN_STATE_UNLOADED = 0,
   TA_PLUGIN_STATE_LOADED,
   TA_PLUGIN_STATE_INITIALIZED,
   TA_PLUGIN_STATE_RUNNING,
   TA_PLUGIN_STATE_PAUSED,
   TA_PLUGIN_STATE_ERROR
};

struct SPluginInfo
{
   string                 plugin_id;
   string                 plugin_name;
   string                 author;
   string                 version;
   ENUM_TA_PLUGIN_STATE   state;
   int                    error_count;
};

#endif // TA_PLUGIN_TYPES_MQH
