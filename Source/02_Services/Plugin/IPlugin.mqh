//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : IPlugin.mqh                                                  |
//| Module   : 02_Services/Plugin                                           |
//| Task     : 211 - Plugin Manager                                         |
//| Purpose  : Interface resmi yang wajib diimplementasikan oleh setiap     |
//|            Plugin pihak ketiga (IPlugin) sesuai PLUGIN_SDK_SPEC.md.      |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_IPLUGIN_MQH
#define TA_IPLUGIN_MQH

#include "PluginTypes.mqh"

interface IPlugin
{
   bool Initialize();
   void Shutdown();
   bool Start();
   bool Stop();
   bool Pause();
   bool Resume();
   void Update();

   bool LoadConfiguration();
   bool SaveConfiguration();

   bool                 GetInformation(SPluginInfo &out_info) const;
   string               GetVersion() const;
   ENUM_TA_PLUGIN_STATE GetState() const;
};

#endif // TA_IPLUGIN_MQH
