//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : CResourceManager.mqh                                         |
//| Module   : 02_Services/Resource                                         |
//| Task     : 210 - Resource Manager                                       |
//| Purpose  : Implementasi konkrit Resource Manager (CResourceManager)     |
//|            untuk menyelesaikan jalur berkas resource (ikon, gambar, dll).|
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_CRESOURCE_MANAGER_MQH
#define TA_CRESOURCE_MANAGER_MQH

#include "IResourceManager.mqh"

struct SResourceEntry
{
   string resource_id;
   string file_path;
};

class CResourceManager : public CBaseObject, public IResourceManager
{
private:
   bool            m_is_ready;
   SResourceEntry  m_resources[];

   // Mencari index resource berdasarkan ID
   int FindResourceIndex(const string resource_id) const
   {
      int size = ArraySize(m_resources);
      for(int i = 0; i < size; i++)
      {
         if(m_resources[i].resource_id == resource_id)
            return i;
      }
      return -1;
   }

   // Memuat daftar resource standar bawaan
   void LoadDefaultResources()
   {
      ArrayResize(m_resources, 0);
      RegisterResource("ICON_BUY",     "TradeAssistant\\Resources\\Icons\\buy.bmp");
      RegisterResource("ICON_SELL",    "TradeAssistant\\Resources\\Icons\\sell.bmp");
      RegisterResource("ICON_WARNING", "TradeAssistant\\Resources\\Icons\\warning.bmp");
      RegisterResource("SOUND_ALERT",  "TradeAssistant\\Resources\\Sounds\\alert.wav");
   }

public:
   CResourceManager()
   {
      m_is_ready = false;
   }

   ~CResourceManager()
   {
      Shutdown();
   }

   // Lifecycle
   virtual bool Init()
   {
      if(m_is_ready)
         return true;

      LoadDefaultResources();
      m_is_ready = true;
      return true;
   }

   virtual void Shutdown()
   {
      if(!m_is_ready)
         return;

      ArrayResize(m_resources, 0);
      m_is_ready = false;
   }

   virtual bool IsReady() const { return m_is_ready; }

   // Resource Operations
   virtual bool RegisterResource(const string resource_id, const string file_path)
   {
      if(resource_id == "" || file_path == "")
         return false;

      int idx = FindResourceIndex(resource_id);
      if(idx != -1)
      {
         m_resources[idx].file_path = file_path; // Overwrite
         return true;
      }

      int size = ArraySize(m_resources);
      ArrayResize(m_resources, size + 1);
      m_resources[size].resource_id = resource_id;
      m_resources[size].file_path   = file_path;
      return true;
   }

   virtual bool ResolvePath(const string resource_id, string &out_path) const
   {
      if(!m_is_ready)
         return false;

      int idx = FindResourceIndex(resource_id);
      if(idx == -1)
      {
         out_path = "";
         return false;
      }

      out_path = m_resources[idx].file_path;
      return true;
   }
};

#endif // TA_CRESOURCE_MANAGER_MQH
