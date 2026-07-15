//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : IMemoryManager.mqh                                           |
//| Module   : 02_Services/Memory                                           |
//| Task     : 205 - Memory Manager                                         |
//| Purpose  : Interface resmi Memory Manager (IMemoryManager)              |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_IMEMORY_MANAGER_MQH
#define TA_IMEMORY_MANAGER_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"

interface IMemoryManager
{
   // Lifecycle
   bool Init();
   void Shutdown();
   bool IsReady() const;

   // Tracking
   bool Track(void *ptr, const string class_name, const string file, const int line);
   bool Untrack(void *ptr);
   int  GetActiveAllocationsCount() const;
   void ReportLeaks() const;
};

#endif // TA_IMEMORY_MANAGER_MQH
