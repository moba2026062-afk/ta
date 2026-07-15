//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : IScheduler.mqh                                               |
//| Module   : 02_Services/Scheduler                                        |
//| Task     : 204 & 213 - Scheduler & Time Engine                          |
//| Purpose  : Interface resmi Scheduler & Time Service (IScheduler)         |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_ISCHEDULER_MQH
#define TA_ISCHEDULER_MQH

#include "SchedulerTypes.mqh"

interface IScheduler
{
   // Lifecycle
   bool Init();
   void Shutdown();
   bool IsReady() const;

   // Job Management
   bool RegisterJob(CSchedulerJob *job);
   bool UnregisterJob(const string job_name);

   // Timer Tick (dipanggil oleh Expert Advisor OnTimer())
   void OnTimerTick();

   // Clock & Timer Engine (GMT/Local conversions - Task 213)
   datetime GetTimeLocal() const;
   datetime GetTimeGMT() const;
   datetime LocalToGMT(const datetime local_time) const;
   datetime GMTToLocal(const datetime gmt_time) const;
};

#endif // TA_ISCHEDULER_MQH
