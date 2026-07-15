//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : IPluginManager.mqh                                           |
//| Module   : 02_Services/Plugin                                           |
//| Task     : 211 - Plugin Manager                                         |
//| Purpose  : Interface resmi Plugin Manager (IPluginManager)              |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_IPLUGIN_MANAGER_MQH
#define TA_IPLUGIN_MANAGER_MQH

#include "IPlugin.mqh"

interface IPluginManager
{
   // Lifecycle
   bool Init();
   void Shutdown();
   bool IsReady() const;

   // Plugin Registration
   bool RegisterPlugin(IPlugin *plugin);
   bool UnregisterPlugin(const string plugin_id);

   // Orchestration
   bool LoadPlugins();
   bool StartPlugins();
   bool StopPlugins();

   // Query
   int  GetPluginsList(SPluginInfo &out_plugins[]) const;
   IPlugin* GetPlugin(const string plugin_id) const;
};

#endif // TA_IPLUGIN_MANAGER_MQH
