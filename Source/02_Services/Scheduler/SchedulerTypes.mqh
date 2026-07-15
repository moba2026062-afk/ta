//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : SchedulerTypes.mqh                                           |
//| Module   : 02_Services/Scheduler                                        |
//| Task     : 204 & 213 - Scheduler & Time Engine                          |
//| Purpose  : Kelas dasar job scheduler dan penunjang utilitas waktu       |
//|            sesuai dengan SERVICE_CONTAINER_SPEC.md.                     |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_SCHEDULER_TYPES_MQH
#define TA_SCHEDULER_TYPES_MQH

// Kelas abstrak dasar untuk semua Job Penjadwalan
class CSchedulerJob
{
protected:
   string   m_name;
   int      m_interval_seconds;
   datetime m_last_run;

public:
   CSchedulerJob(const string name, const int interval_seconds)
   {
      m_name = name;
      m_interval_seconds = interval_seconds;
      m_last_run = 0;
   }

   virtual ~CSchedulerJob() {}

   string   GetName() const            { return m_name; }
   int      GetInterval() const        { return m_interval_seconds; }
   datetime GetLastRun() const         { return m_last_run; }

   void     SetLastRun(datetime time)  { m_last_run = time; }

   // Method abstrak wajib diimplementasikan oleh Job konkret
   virtual void Execute() = 0;
};

#endif // TA_SCHEDULER_TYPES_MQH
