//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : CCacheManager.mqh                                            |
//| Module   : 02_Services/Cache                                            |
//| Task     : 206 - Cache Manager                                          |
//| Purpose  : Implementasi konkrit Cache Manager (CCacheManager)            |
//|            dengan TTL, eviksi otomatis, dan strong typing helpers.      |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_CCACHE_MANAGER_MQH
#define TA_CCACHE_MANAGER_MQH

#include "ICacheManager.mqh"
#include "../../00_Foundation/Common/TA_Namespace.mqh"

struct SCacheEntry
{
   string   key;
   string   value;
   datetime expire_time; // 0 berarti tidak pernah kedaluwarsa
};

class CCacheManager : public CBaseObject, public ICacheManager
{
private:
   bool         m_is_ready;
   SCacheEntry  m_entries[];

   // Mencari index entri berdasarkan Key
   int FindKeyIndex(const string key) const
   {
      int size = ArraySize(m_entries);
      for(int i = 0; i < size; i++)
      {
         if(m_entries[i].key == key)
            return i;
      }
      return -1;
   }

public:
   CCacheManager()
   {
      m_is_ready = false;
   }

   ~CCacheManager()
   {
      Shutdown();
   }

   // Lifecycle
   virtual bool Init()
   {
      if(m_is_ready)
         return true;

      ArrayResize(m_entries, 0);
      m_is_ready = true;
      return true;
   }

   virtual void Shutdown()
   {
      if(!m_is_ready)
         return;

      ArrayResize(m_entries, 0);
      m_is_ready = false;
   }

   virtual bool IsReady() const { return m_is_ready; }

   // Cache Operations (Strings)
   virtual bool SetString(const string key, const string value, const int ttl_seconds = 0)
   {
      if(!m_is_ready)
         return false;
      if(key == "")
         return false;

      datetime expire = 0;
      if(ttl_seconds > 0)
         expire = TimeLocal() + ttl_seconds;

      int idx = FindKeyIndex(key);
      if(idx != -1)
      {
         m_entries[idx].value       = value;
         m_entries[idx].expire_time = expire;
         return true;
      }

      int size = ArraySize(m_entries);
      ArrayResize(m_entries, size + 1);
      m_entries[size].key         = key;
      m_entries[size].value       = value;
      m_entries[size].expire_time = expire;
      return true;
   }

   virtual bool GetString(const string key, string &out_value)
   {
      if(!m_is_ready)
         return false;

      int idx = FindKeyIndex(key);
      if(idx == -1)
         return false;

      // Cek kedaluwarsa (TTL)
      if(m_entries[idx].expire_time > 0 && TimeLocal() >= m_entries[idx].expire_time)
      {
         Delete(key); // Evict instan
         return false;
      }

      out_value = m_entries[idx].value;
      return true;
   }

   // Cache Operations (Doubles)
   virtual bool SetDouble(const string key, const double value, const int ttl_seconds = 0)
   {
      return SetString(key, DoubleToString(value, 8), ttl_seconds);
   }

   virtual bool GetDouble(const string key, double &out_value)
   {
      string str_val = "";
      if(!GetString(key, str_val))
         return false;
      out_value = StringToDouble(str_val);
      return true;
   }

   // Cache Operations (Integers)
   virtual bool SetInt(const string key, const int value, const int ttl_seconds = 0)
   {
      return SetString(key, IntegerToString(value), ttl_seconds);
   }

   virtual bool GetInt(const string key, int &out_value)
   {
      string str_val = "";
      if(!GetString(key, str_val))
         return false;
      out_value = (int)StringToInteger(str_val);
      return true;
   }

   // Delete single key
   virtual bool Delete(const string key)
   {
      if(!m_is_ready)
         return false;

      int idx = FindKeyIndex(key);
      if(idx == -1)
         return true;

      int size = ArraySize(m_entries);
      for(int i = idx; i < size - 1; i++)
      {
         m_entries[i] = m_entries[i + 1];
      }
      ArrayResize(m_entries, size - 1);
      return true;
   }

   // Clear all entries
   virtual void Clear()
   {
      ArrayResize(m_entries, 0);
   }

   // EvictExpired - Menghapus seluruh entri yang kedaluwarsa secara proaktif
   virtual int EvictExpired()
   {
      if(!m_is_ready)
         return 0;

      int evicted_count = 0;
      datetime now = TimeLocal();
      int size = ArraySize(m_entries);

      for(int i = size - 1; i >= 0; i--)
      {
         if(m_entries[i].expire_time > 0 && now >= m_entries[i].expire_time)
         {
            // Hapus dengan menggeser elemen
            for(int j = i; j < ArraySize(m_entries) - 1; j++)
            {
               m_entries[j] = m_entries[j + 1];
            }
            ArrayResize(m_entries, ArraySize(m_entries) - 1);
            evicted_count++;
         }
      }

      return evicted_count;
   }
};

#endif // TA_CCACHE_MANAGER_MQH
