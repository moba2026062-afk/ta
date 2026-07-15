//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : CMemoryManager.mqh                                           |
//| Module   : 02_Services/Memory                                           |
//| Task     : 205 - Memory Manager                                         |
//| Purpose  : Implementasi konkrit Memory Manager (CMemoryManager)         |
//|            untuk melacak alokasi pointer aktif dan deteksi kebocoran.    |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_CMEMORY_MANAGER_MQH
#define TA_CMEMORY_MANAGER_MQH

#include "IMemoryManager.mqh"

struct SAllocationEntry
{
   void     *pointer;
   string    class_name;
   string    file_name;
   int       line_number;
   datetime  timestamp;
};

class CMemoryManager : public CBaseObject, public IMemoryManager
{
private:
   bool              m_is_ready;
   SAllocationEntry  m_entries[];

   // Mencari index allocation berdasarkan pointer
   int FindPointerIndex(const void *ptr) const
   {
      int size = ArraySize(m_entries);
      for(int i = 0; i < size; i++)
      {
         if(m_entries[i].pointer == ptr)
            return i;
      }
      return -1;
   }

public:
   CMemoryManager()
   {
      m_is_ready = false;
   }

   ~CMemoryManager()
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

      ReportLeaks();
      ArrayResize(m_entries, 0);
      m_is_ready = false;
   }

   virtual bool IsReady() const { return m_is_ready; }

   // Tracking
   virtual bool Track(void *ptr, const string class_name, const string file, const int line)
   {
      if(!m_is_ready)
         return false;
      if(ptr == NULL)
         return false;

      // Cegah pendaftaran ganda
      int idx = FindPointerIndex(ptr);
      if(idx != -1)
         return true;

      int size = ArraySize(m_entries);
      ArrayResize(m_entries, size + 1);

      m_entries[size].pointer     = ptr;
      m_entries[size].class_name  = class_name;
      m_entries[size].file_name   = file;
      m_entries[size].line_number = line;
      m_entries[size].timestamp   = TimeLocal();

      return true;
   }

   virtual bool Untrack(void *ptr)
   {
      if(!m_is_ready)
         return false;
      if(ptr == NULL)
         return false;

      int idx = FindPointerIndex(ptr);
      if(idx == -1)
         return false;

      int size = ArraySize(m_entries);
      for(int i = idx; i < size - 1; i++)
      {
         m_entries[i] = m_entries[i + 1];
      }
      ArrayResize(m_entries, size - 1);
      return true;
   }

   virtual int GetActiveAllocationsCount() const
   {
      return ArraySize(m_entries);
   }

   // ReportLeaks - Mencetak daftar pointer yang bocor (belum didelete)
   virtual void ReportLeaks() const
   {
      int size = ArraySize(m_entries);
      if(size == 0)
      {
         Print(TA_FRAMEWORK_PREFIX, "Memory Audit: CLEAN. No memory leaks detected.");
         return;
      }

      Print(TA_FRAMEWORK_PREFIX, "=========================================");
      Print(TA_FRAMEWORK_PREFIX, "WARNING: Memory Leaks Detected! (", size, " objects leaked)");
      Print(TA_FRAMEWORK_PREFIX, "=========================================");

      for(int i = 0; i < size; i++)
      {
         Print(TA_FRAMEWORK_PREFIX, "Leak #", i + 1, ": Class [", m_entries[i].class_name,
               "] Pointer: ", StringFormat("0x%X", m_entries[i].pointer),
               " Allocated in ", m_entries[i].file_name, " line ", m_entries[i].line_number);
      }
      Print(TA_FRAMEWORK_PREFIX, "=========================================");
   }
};

#endif // TA_CMEMORY_MANAGER_MQH
