//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : CServiceContainer.mqh                                        |
//| Module   : 02_Services/ServiceContainer                                 |
//| Task     : 202 - Service Container                                      |
//| Purpose  : Implementasi Service Container statis terpusat               |
//|            sesuai dengan SERVICE_CONTAINER_SPEC.md.                     |
//| Version  : 1.5                                                          |
//| Status   : IMPLEMENTATION (Type-safe using CBaseObject)                 |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_CSERVICE_CONTAINER_MQH
#define TA_CSERVICE_CONTAINER_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"
#include "../../00_Foundation/Types/TA_BaseTypes.mqh"

class CServiceContainer
{
private:
   static string        m_names[];
   static CBaseObject  *m_instances[];

public:
   // Mendaftarkan service instans menggunakan nama tipe TInterface secara dinamis
   template<typename T>
   static bool Register(T *instance)
   {
      string type_name = typename(T);
      return RegisterByName(type_name, (CBaseObject*)instance);
   }

   // Menyelesaikan/mengambil pointer service berdasarkan nama tipe TInterface
   template<typename T>
   static T* Resolve()
   {
      string type_name = typename(T);
      return (T*)ResolveByName(type_name);
   }

   // Registrasi berbasis string key untuk fleksibilitas tingkat rendah
   static bool RegisterByName(const string service_name, CBaseObject *instance)
   {
      if(service_name == "" || instance == NULL)
         return false;

      int size = ArraySize(m_names);
      for(int i = 0; i < size; i++)
      {
         if(m_names[i] == service_name)
         {
            m_instances[i] = instance; // Overwrite jika sudah ada
            return true;
         }
      }

      ArrayResize(m_names, size + 1);
      ArrayResize(m_instances, size + 1);
      m_names[size]      = service_name;
      m_instances[size]  = instance;
      return true;
   }

   // Resolusi berbasis string key untuk fleksibilitas tingkat rendah
   static CBaseObject* ResolveByName(const string service_name)
   {
      int size = ArraySize(m_names);
      for(int i = 0; i < size; i++)
      {
         if(m_names[i] == service_name)
         {
            return m_instances[i];
         }
      }
      return NULL;
   }

   // Membersihkan seluruh registry (Shutdown)
   static void ClearRegistry()
   {
      ArrayResize(m_names, 0);
      ArrayResize(m_instances, 0);
   }

   // Mendapatkan jumlah service yang terdaftar
   static int GetServiceCount()
   {
      return ArraySize(m_names);
   }

   // Mendapatkan nama service pada index tertentu (untuk debugging/diagnostics)
   static string GetServiceName(const int index)
   {
      if(index < 0 || index >= ArraySize(m_names))
         return "";
      return m_names[index];
   }
};

// Inisialisasi static members
string       CServiceContainer::m_names[];
CBaseObject *CServiceContainer::m_instances[];

#endif // TA_CSERVICE_CONTAINER_MQH
