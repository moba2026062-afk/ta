//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : CPluginManager.mqh                                           |
//| Module   : 02_Services/Plugin                                           |
//| Task     : 211 - Plugin Manager                                         |
//| Purpose  : Implementasi konkrit Plugin Manager (CPluginManager)         |
//|            dengan pemuatan daur hidup terarah dan integrasi Event Bus.  |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_CPLUGIN_MANAGER_MQH
#define TA_CPLUGIN_MANAGER_MQH

#include "IPluginManager.mqh"
#include "../EventBus/IEventBus.mqh"
#include "../ServiceContainer/CServiceContainer.mqh"

class CPluginManager : public CBaseObject, public IPluginManager
{
private:
   bool      m_is_ready;
   IPlugin  *m_plugins[];

   // Helper mencari index plugin berdasarkan ID
   int FindPluginIndex(const string plugin_id) const
   {
      int size = ArraySize(m_plugins);
      for(int i = 0; i < size; i++)
      {
         if(m_plugins[i] != NULL)
         {
            SPluginInfo info;
            m_plugins[i].GetInformation(info);
            if(info.plugin_id == plugin_id)
               return i;
         }
      }
      return -1;
   }

   // Helper menerbitkan event plugin ke Event Bus
   void PublishPluginEvent(const string event_type, const string plugin_id)
   {
      IEventBus *event_bus = CServiceContainer::Resolve<IEventBus>();
      if(event_bus != NULL && event_bus.IsReady())
      {
         CEvent *event = new CEvent(event_type, TA_EVENT_PRIORITY_NORMAL, "PluginManager");
         event_bus.Publish(event);
      }
   }

public:
   CPluginManager()
   {
      m_is_ready = false;
   }

   ~CPluginManager()
   {
      Shutdown();
   }

   // Lifecycle
   virtual bool Init()
   {
      if(m_is_ready)
         return true;

      ArrayResize(m_plugins, 0);
      m_is_ready = true;
      return true;
   }

   virtual void Shutdown()
   {
      if(!m_is_ready)
         return;

      StopPlugins();

      int size = ArraySize(m_plugins);
      for(int i = 0; i < size; i++)
      {
         if(m_plugins[i] != NULL)
         {
            m_plugins[i].Shutdown();
            // CPluginManager tidak memiliki pointer instans, tapi memanggil dekonstruksinya
            m_plugins[i] = NULL;
         }
      }
      ArrayResize(m_plugins, 0);
      m_is_ready = false;
   }

   virtual bool IsReady() const { return m_is_ready; }

   // Plugin Registration
   virtual bool RegisterPlugin(IPlugin *plugin)
   {
      if(!m_is_ready)
         return false;
      if(plugin == NULL)
         return false;

      SPluginInfo info;
      if(!plugin.GetInformation(info))
         return false;

      int idx = FindPluginIndex(info.plugin_id);
      if(idx != -1)
         return true; // Sudah terdaftar

      int size = ArraySize(m_plugins);
      ArrayResize(m_plugins, size + 1);
      m_plugins[size] = plugin;

      Print(TA_FRAMEWORK_PREFIX, "SUCCESS: Plugin [", info.plugin_name, "] terdaftar.");

      PublishPluginEvent("EVT_PLUGIN_REGISTERED", info.plugin_id);
      return true;
   }

   virtual bool UnregisterPlugin(const string plugin_id)
   {
      if(!m_is_ready)
         return false;

      int idx = FindPluginIndex(plugin_id);
      if(idx == -1)
         return true;

      SPluginInfo info;
      m_plugins[idx].GetInformation(info);

      m_plugins[idx].Stop();
      m_plugins[idx].Shutdown();

      int size = ArraySize(m_plugins);
      for(int i = idx; i < size - 1; i++)
      {
         m_plugins[i] = m_plugins[i + 1];
      }
      ArrayResize(m_plugins, size - 1);

      Print(TA_FRAMEWORK_PREFIX, "SUCCESS: Plugin [", info.plugin_name, "] dicabut.");

      PublishPluginEvent("EVT_PLUGIN_UNLOADED", plugin_id);
      return true;
   }

   // Orchestration (Load, Start, Stop)
   virtual bool LoadPlugins()
   {
      if(!m_is_ready)
         return false;

      bool all_success = true;
      int size = ArraySize(m_plugins);
      for(int i = 0; i < size; i++)
      {
         if(m_plugins[i] != NULL)
         {
            SPluginInfo info;
            m_plugins[i].GetInformation(info);
            if(m_plugins[i].Initialize())
            {
               PublishPluginEvent("EVT_PLUGIN_INITIALIZED", info.plugin_id);
            }
            else
            {
               Print(TA_FRAMEWORK_PREFIX, "ERROR: Gagal menginisialisasi Plugin: ", info.plugin_name);
               all_success = false;
               PublishPluginEvent("EVT_PLUGIN_ERROR", info.plugin_id);
            }
         }
      }
      return all_success;
   }

   virtual bool StartPlugins()
   {
      if(!m_is_ready)
         return false;

      bool all_success = true;
      int size = ArraySize(m_plugins);
      for(int i = 0; i < size; i++)
      {
         if(m_plugins[i] != NULL && m_plugins[i].GetState() == TA_PLUGIN_STATE_INITIALIZED)
         {
            SPluginInfo info;
            m_plugins[i].GetInformation(info);
            if(m_plugins[i].Start())
            {
               PublishPluginEvent("EVT_PLUGIN_STARTED", info.plugin_id);
            }
            else
            {
               Print(TA_FRAMEWORK_PREFIX, "ERROR: Gagal menjalankan Plugin: ", info.plugin_name);
               all_success = false;
               PublishPluginEvent("EVT_PLUGIN_ERROR", info.plugin_id);
            }
         }
      }
      return all_success;
   }

   virtual bool StopPlugins()
   {
      if(!m_is_ready)
         return false;

      bool all_success = true;
      int size = ArraySize(m_plugins);
      for(int i = 0; i < size; i++)
      {
         if(m_plugins[i] != NULL && m_plugins[i].GetState() == TA_PLUGIN_STATE_RUNNING)
         {
            SPluginInfo info;
            m_plugins[i].GetInformation(info);
            if(m_plugins[i].Stop())
            {
               PublishPluginEvent("EVT_PLUGIN_STOPPED", info.plugin_id);
            }
            else
            {
               Print(TA_FRAMEWORK_PREFIX, "ERROR: Gagal menghentikan Plugin: ", info.plugin_name);
               all_success = false;
            }
         }
      }
      return all_success;
   }

   // Query
   virtual int GetPluginsList(SPluginInfo &out_plugins[]) const
   {
      int size = ArraySize(m_plugins);
      ArrayResize(out_plugins, size);
      int count = 0;
      for(int i = 0; i < size; i++)
      {
         if(m_plugins[i] != NULL)
         {
            m_plugins[i].GetInformation(out_plugins[i]);
            count++;
         }
      }
      return count;
   }

   virtual IPlugin* GetPlugin(const string plugin_id) const
   {
      int idx = FindPluginIndex(plugin_id);
      if(idx == -1)
         return NULL;
      return m_plugins[idx];
   }
};

#endif // TA_CPLUGIN_MANAGER_MQH
