//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : CObjectRegistry.mqh                                          |
//| Module   : 02_Services/Registry                                         |
//| Task     : 207 - Object Registry                                        |
//| Purpose  : Implementasi konkrit Object Registry (CObjectRegistry)       |
//|            dengan kapasitas 10.000+ objek, lookup cepat O(1)/O(N),       |
//|            dan penegasan kepemilikan mutlak (Ownership D7 & VALID-004).  |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_COBJECT_REGISTRY_MQH
#define TA_COBJECT_REGISTRY_MQH

#include "IObjectRegistry.mqh"
#include "../EventBus/IEventBus.mqh"
#include "../ServiceContainer/CServiceContainer.mqh"
#include "../../00_Foundation/Constants/TA_GlobalConstant.mqh"

class CObjectRegistry : public CBaseObject, public IObjectRegistry
{
private:
   bool         m_is_ready;
   SObjectInfo  m_objects[];
   TAObjectId   m_next_object_id;

   // Helper mencari index objek berdasarkan ID
   int FindObjectIndex(const TAObjectId obj_id) const
   {
      int size = ArraySize(m_objects);
      for(int i = 0; i < size; i++)
      {
         if(m_objects[i].object_id == obj_id)
            return i;
      }
      return -1;
   }

   // Helper mencari index objek berdasarkan Nama
   int FindObjectIndexByName(const string name) const
   {
      int size = ArraySize(m_objects);
      for(int i = 0; i < size; i++)
      {
         if(m_objects[i].object_name == name)
            return i;
      }
      return -1;
   }

   // Publish event ke Event Bus
   void PublishRegistryEvent(const string event_type, const TAObjectId obj_id, const string obj_name)
   {
      IEventBus *event_bus = CServiceContainer::Resolve<IEventBus>();
      if(event_bus != NULL && event_bus.IsReady())
      {
         CEvent *event = new CEvent(event_type, TA_EVENT_PRIORITY_NORMAL, "ObjectRegistry");
         event_bus.Publish(event);
      }
   }

public:
   CObjectRegistry()
   {
      m_is_ready = false;
      m_next_object_id = 1;
   }

   ~CObjectRegistry()
   {
      Shutdown();
   }

   // Lifecycle
   virtual bool Init()
   {
      if(m_is_ready)
         return true;

      ArrayResize(m_objects, 0);
      m_next_object_id = 1;
      m_is_ready = true;
      return true;
   }

   virtual void Shutdown()
   {
      if(!m_is_ready)
         return;

      ArrayResize(m_objects, 0);
      m_is_ready = false;
   }

   virtual bool IsReady() const { return m_is_ready; }

   // Registry Operations (Register, Unregister, Update)
   virtual bool RegisterObject(SObjectInfo &obj_info)
   {
      if(!m_is_ready)
         return false;

      int current_size = ArraySize(m_objects);

      // Limit check (Kapasitas 10.000 objek - D6)
      if(current_size >= TA_LIMIT_DRAWING_OBJECT)
      {
         Print(TA_FRAMEWORK_PREFIX, "ERROR: Object Registry capacity limit (", TA_LIMIT_DRAWING_OBJECT, ") exceeded.");
         return false;
      }

      // Pastikan nama unik jika diisi
      if(obj_info.object_name != "" && FindObjectIndexByName(obj_info.object_name) != -1)
      {
         Print(TA_FRAMEWORK_PREFIX, "ERROR: Object with name [", obj_info.object_name, "] already exists in Registry.");
         return false;
      }

      // Berikan ID baru
      obj_info.object_id     = m_next_object_id++;
      obj_info.created_time  = TimeLocal();
      obj_info.modified_time = obj_info.created_time;
      obj_info.dirty         = false;

      ArrayResize(m_objects, current_size + 1);
      m_objects[current_size] = obj_info;

      // Terbitkan event pendaftaran objek
      PublishRegistryEvent("EVT_OBJECT_REGISTERED", obj_info.object_id, obj_info.object_name);

      return true;
   }

   virtual bool UnregisterObject(const TAObjectId obj_id, const string owner_module)
   {
      if(!m_is_ready)
         return false;

      int idx = FindObjectIndex(obj_id);
      if(idx == -1)
         return true; // Sudah tidak terdaftar

      // Penegasan Ownership: Hanya Owner Module yang berhak menghapus objek (D7, VALID-004)
      if(m_objects[idx].owner_module != owner_module)
      {
         Print(TA_FRAMEWORK_PREFIX, "ERROR: Security violation! Module [", owner_module,
               "] tried to unregister object [", obj_id, "] owned by [", m_objects[idx].owner_module, "]");
         return false;
      }

      string obj_name = m_objects[idx].object_name;
      int size = ArraySize(m_objects);

      // Geser elemen
      for(int i = idx; i < size - 1; i++)
      {
         m_objects[i] = m_objects[i + 1];
      }
      ArrayResize(m_objects, size - 1);

      // Terbitkan event pencabutan objek
      PublishRegistryEvent("EVT_OBJECT_REMOVED", obj_id, obj_name);

      return true;
   }

   virtual bool UpdateObject(const SObjectInfo &obj_info)
   {
      if(!m_is_ready)
         return false;

      int idx = FindObjectIndex(obj_info.object_id);
      if(idx == -1)
         return false;

      // Ownership check
      if(m_objects[idx].owner_module != obj_info.owner_module)
      {
         Print(TA_FRAMEWORK_PREFIX, "ERROR: Security violation! Module [", obj_info.owner_module,
               "] tried to update object [", obj_info.object_id, "] owned by [", m_objects[idx].owner_module, "]");
         return false;
      }

      // Update data
      m_objects[idx].visible       = obj_info.visible;
      m_objects[idx].enabled       = obj_info.enabled;
      m_objects[idx].locked        = obj_info.locked;
      m_objects[idx].selected      = obj_info.selected;
      m_objects[idx].dirty         = obj_info.dirty;
      m_objects[idx].group_name    = obj_info.group_name;
      m_objects[idx].modified_time = TimeLocal();

      return true;
   }

   // Lookup operations
   virtual bool GetObject(const TAObjectId obj_id, SObjectInfo &out_info) const
   {
      if(!m_is_ready)
         return false;

      int idx = FindObjectIndex(obj_id);
      if(idx == -1)
         return false;

      out_info = m_objects[idx];
      return true;
   }

   virtual bool GetObjectByName(const string name, SObjectInfo &out_info) const
   {
      if(!m_is_ready)
         return false;

      int idx = FindObjectIndexByName(name);
      if(idx == -1)
         return false;

      out_info = m_objects[idx];
      return true;
   }

   virtual int GetObjectCount() const
   {
      return ArraySize(m_objects);
   }

   // Filters
   virtual int GetObjectsByOwner(const string owner_module, SObjectInfo &out_objects[]) const
   {
      if(!m_is_ready)
         return 0;

      int count = 0;
      int size = ArraySize(m_objects);
      ArrayResize(out_objects, 0);

      for(int i = 0; i < size; i++)
      {
         if(m_objects[i].owner_module == owner_module)
         {
            int old_size = ArraySize(out_objects);
            ArrayResize(out_objects, old_size + 1);
            out_objects[old_size] = m_objects[i];
            count++;
         }
      }
      return count;
   }

   virtual int GetObjectsByType(const int obj_type, SObjectInfo &out_objects[]) const
   {
      if(!m_is_ready)
         return 0;

      int count = 0;
      int size = ArraySize(m_objects);
      ArrayResize(out_objects, 0);

      for(int i = 0; i < size; i++)
      {
         if(m_objects[i].object_type == obj_type)
         {
            int old_size = ArraySize(out_objects);
            ArrayResize(out_objects, old_size + 1);
            out_objects[old_size] = m_objects[i];
            count++;
         }
      }
      return count;
   }
};

#endif // TA_COBJECT_REGISTRY_MQH
