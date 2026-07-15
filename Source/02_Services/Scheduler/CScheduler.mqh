//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : CScheduler.mqh                                               |
//| Module   : 02_Services/Scheduler                                        |
//| Task     : 204 & 213 - Scheduler & Time Engine                          |
//| Purpose  : Implementasi konkrit Scheduler & Time Service (CScheduler)    |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_CSCHEDULER_MQH
#define TA_CSCHEDULER_MQH

#include "IScheduler.mqh"
#include "../../00_Foundation/Common/TA_Namespace.mqh"

class CScheduler : public CBaseObject, public IScheduler
{
private:
   bool              m_is_ready;
   CSchedulerJob    *m_jobs[];
   int               m_gmt_offset_seconds;

   // Mencari index job berdasarkan nama
   int FindJobIndex(const string job_name) const
   {
      int size = ArraySize(m_jobs);
      for(int i = 0; i < size; i++)
      {
         if(m_jobs[i] != NULL && m_jobs[i].GetName() == job_name)
            return i;
      }
      return -1;
   }

public:
   CScheduler()
   {
      m_is_ready = false;
      m_gmt_offset_seconds = 0;
   }

   ~CScheduler()
   {
      Shutdown();
   }

   // Lifecycle
   virtual bool Init()
   {
      if(m_is_ready)
         return true;

      ArrayResize(m_jobs, 0);

      // Hitung GMT offset awal
      m_gmt_offset_seconds = (int)(TimeLocal() - TimeGMT());

      m_is_ready = true;
      return true;
   }

   virtual void Shutdown()
   {
      if(!m_is_ready)
         return;

      int size = ArraySize(m_jobs);
      for(int i = 0; i < size; i++)
      {
         if(m_jobs[i] != NULL)
         {
            delete m_jobs[i];
            m_jobs[i] = NULL;
         }
      }
      ArrayResize(m_jobs, 0);
      m_is_ready = false;
   }

   virtual bool IsReady() const { return m_is_ready; }

   // Job Management
   virtual bool RegisterJob(CSchedulerJob *job)
   {
      if(!m_is_ready)
         return false;
      if(job == NULL)
         return false;

      string name = job.GetName();
      int idx = FindJobIndex(name);
      if(idx != -1)
      {
         // Sudah terdaftar, hapus yang lama dan timpa
         delete m_jobs[idx];
         m_jobs[idx] = job;
         return true;
      }

      int size = ArraySize(m_jobs);
      ArrayResize(m_jobs, size + 1);
      m_jobs[size] = job;
      return true;
   }

   virtual bool UnregisterJob(const string job_name)
   {
      if(!m_is_ready)
         return false;

      int idx = FindJobIndex(job_name);
      if(idx == -1)
         return true;

      int size = ArraySize(m_jobs);
      delete m_jobs[idx];

      // Geser elemen
      for(int i = idx; i < size - 1; i++)
      {
         m_jobs[i] = m_jobs[i + 1];
      }
      ArrayResize(m_jobs, size - 1);
      return true;
   }

   // OnTimerTick - Memproses seluruh job yang sudah saatnya dieksekusi
   virtual void OnTimerTick()
   {
      if(!m_is_ready)
         return;

      datetime now = TimeLocal();
      int size = ArraySize(m_jobs);
      for(int i = 0; i < size; i++)
      {
         CSchedulerJob *job = m_jobs[i];
         if(job != NULL)
         {
            datetime last = job.GetLastRun();
            int interval = job.GetInterval();
            if(last == 0 || (int)(now - last) >= interval)
            {
               job.Execute();
               job.SetLastRun(now);
            }
         }
      }
   }

   // Clock & Timer Engine (GMT/Local conversions - Task 213)
   virtual datetime GetTimeLocal() const
   {
      return TimeLocal();
   }

   virtual datetime GetTimeGMT() const
   {
      return TimeGMT();
   }

   virtual datetime LocalToGMT(const datetime local_time) const
   {
      return local_time - m_gmt_offset_seconds;
   }

   virtual datetime GMTToLocal(const datetime gmt_time) const
   {
      return gmt_time + m_gmt_offset_seconds;
   }
};

#endif // TA_CSCHEDULER_MQH
