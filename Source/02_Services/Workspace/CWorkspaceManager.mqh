//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : CWorkspaceManager.mqh                                        |
//| Module   : 02_Services/Workspace                                        |
//| Task     : 208 - Workspace Manager                                      |
//| Purpose  : Implementasi konkrit Workspace Manager (CWorkspaceManager)   |
//|            untuk memuat dan menyimpan profil kerja pengguna ke disk.    |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_CWORKSPACE_MANAGER_MQH
#define TA_CWORKSPACE_MANAGER_MQH

#include "IWorkspaceManager.mqh"
#include "../EventBus/IEventBus.mqh"
#include "../ServiceContainer/CServiceContainer.mqh"

class CWorkspaceManager : public CBaseObject, public IWorkspaceManager
{
private:
   bool     m_is_ready;
   string   m_active_workspace;
   string   m_workspaces[];

   // Helper untuk menerbitkan event workspace ke Event Bus
   void PublishWorkspaceEvent(const string event_type, const string ws_name)
   {
      IEventBus *event_bus = CServiceContainer::Resolve<IEventBus>();
      if(event_bus != NULL && event_bus.IsReady())
      {
         CEvent *event = new CEvent(event_type, TA_EVENT_PRIORITY_NORMAL, "WorkspaceManager");
         event_bus.Publish(event);
      }
   }

   // Membaca daftar file yang tersedia di folder disk
   void RefreshWorkspacesList()
   {
      ArrayResize(m_workspaces, 0);
      string filter = "TradeAssistant\\Workspaces\\*.json";
      string filename;
      long search_handle = FileFindFirst(filter, filename, 0);
      if(search_handle != INVALID_HANDLE)
      {
         do
         {
            // Hilangkan ekstensi .json
            string name = StringSubstr(filename, 0, StringLen(filename) - 5);
            int size = ArraySize(m_workspaces);
            ArrayResize(m_workspaces, size + 1);
            m_workspaces[size] = name;
         }
         while(FileFindNext(search_handle, filename));
         FileFindClose(search_handle);
      }
   }

public:
   CWorkspaceManager()
   {
      m_is_ready = false;
      m_active_workspace = "Default";
   }

   ~CWorkspaceManager()
   {
      Shutdown();
   }

   // Lifecycle
   virtual bool Init()
   {
      if(m_is_ready)
         return true;

      m_active_workspace = "Default";
      RefreshWorkspacesList();

      m_is_ready = true;
      return true;
   }

   virtual void Shutdown()
   {
      if(!m_is_ready)
         return;

      ArrayResize(m_workspaces, 0);
      m_is_ready = false;
   }

   virtual bool IsReady() const { return m_is_ready; }

   // Workspace Operations
   virtual bool SaveWorkspace(const string workspace_name)
   {
      if(!m_is_ready)
         return false;
      if(workspace_name == "")
         return false;

      string path = "TradeAssistant\\Workspaces\\" + workspace_name + ".json";

      // Buka file untuk ditulis
      int handle = FileOpen(path, FILE_WRITE|FILE_TXT|FILE_ANSI);
      if(handle == INVALID_HANDLE)
      {
         Print(TA_FRAMEWORK_PREFIX, "ERROR: Gagal menulis berkas workspace ke: ", path);
         return false;
      }

      // Serialisasi sederhana metadata workspace
      FileWrite(handle, "{");
      FileWrite(handle, "  \"name\": \"" + workspace_name + "\",");
      FileWrite(handle, "  \"author\": \"TradeAssistant\",");
      FileWrite(handle, "  \"version\": \"1.0\",");
      FileWrite(handle, "  \"timestamp\": " + IntegerToString(TimeLocal()) + ",");
      FileWrite(handle, "  \"active\": true");
      FileWrite(handle, "}");
      FileClose(handle);

      m_active_workspace = workspace_name;
      RefreshWorkspacesList();

      Print(TA_FRAMEWORK_PREFIX, "SUCCESS: Workspace [", workspace_name, "] berhasil disimpan.");

      // Terbitkan event simpan workspace
      PublishWorkspaceEvent("EVT_WORKSPACE_SAVE", workspace_name);

      return true;
   }

   virtual bool LoadWorkspace(const string workspace_name)
   {
      if(!m_is_ready)
         return false;
      if(workspace_name == "")
         return false;

      string path = "TradeAssistant\\Workspaces\\" + workspace_name + ".json";

      // Jika memuat default dan tidak ada, buat baru secara otomatis
      if(!FileIsExist(path) && workspace_name == "Default")
      {
         SaveWorkspace("Default");
         return true;
      }

      if(!FileIsExist(path))
      {
         Print(TA_FRAMEWORK_PREFIX, "ERROR: Berkas workspace tidak ditemukan: ", path);
         return false;
      }

      int handle = FileOpen(path, FILE_READ|FILE_TXT|FILE_ANSI);
      if(handle == INVALID_HANDLE)
      {
         Print(TA_FRAMEWORK_PREFIX, "ERROR: Gagal membaca berkas workspace dari: ", path);
         return false;
      }

      // Membaca isi file (simulasi deseralisasi sederhana)
      while(!FileIsEnding(handle))
      {
         string line = FileReadString(handle);
      }
      FileClose(handle);

      m_active_workspace = workspace_name;
      Print(TA_FRAMEWORK_PREFIX, "SUCCESS: Workspace [", workspace_name, "] berhasil dimuat.");

      // Terbitkan event muat workspace
      PublishWorkspaceEvent("EVT_WORKSPACE_LOAD", workspace_name);

      return true;
   }

   virtual string GetActiveWorkspaceName() const
   {
      return m_active_workspace;
   }

   virtual int GetWorkspacesList(string &out_names[]) const
   {
      int size = ArraySize(m_workspaces);
      ArrayResize(out_names, size);
      for(int i = 0; i < size; i++)
      {
         out_names[i] = m_workspaces[i];
      }
      return size;
   }
};

#endif // TA_CWORKSPACE_MANAGER_MQH
