//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : CPerformanceMonitor.mqh                                      |
//| Module   : 02_Services/Performance                                      |
//| Task     : 214 & 215 - Performance & Metrics                            |
//| Purpose  : Implementasi konkrit Performance Monitor (CPerformanceMonitor)|
//|            yang mendelegasikan pemantauan ke Diagnostics Service.       |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_CPERFORMANCE_MONITOR_MQH
#define TA_CPERFORMANCE_MONITOR_MQH

#include "IPerformanceMonitor.mqh"
#include "../Diagnostics/IDiagnostics.mqh"
#include "../ServiceContainer/CServiceContainer.mqh"

class CPerformanceMonitor : public CBaseObject, public IPerformanceMonitor
{
private:
   bool m_is_ready;

public:
   CPerformanceMonitor()
   {
      m_is_ready = false;
   }

   ~CPerformanceMonitor()
   {
      Shutdown();
   }

   // Lifecycle
   virtual bool Init()
   {
      m_is_ready = true;
      return true;
   }

   virtual void Shutdown()
   {
      m_is_ready = false;
   }

   virtual bool IsReady() const { return m_is_ready; }

   // Performance Monitoring Abstractions (Mendelegasikan ke IDiagnostics)
   virtual void StartMetric(const string name)
   {
      IDiagnostics *diagnostics = CServiceContainer::Resolve<IDiagnostics>();
      if(diagnostics != NULL && diagnostics.IsReady())
      {
         string out_res;
         diagnostics.Execute("StartTimer", name, out_res);
      }
   }

   virtual double EndMetric(const string name)
   {
      IDiagnostics *diagnostics = CServiceContainer::Resolve<IDiagnostics>();
      if(diagnostics != NULL && diagnostics.IsReady())
      {
         string out_res;
         if(diagnostics.Execute("StopTimer", name, out_res))
         {
            // out_res dalam format "X.XXX ms", ambil nilainya saja
            return StringToDouble(out_res);
         }
      }
      return 0.0;
   }

   virtual double GetAverageMetric(const string name) const
   {
      IDiagnostics *diagnostics = CServiceContainer::Resolve<IDiagnostics>();
      if(diagnostics != NULL && diagnostics.IsReady())
      {
         SDiagnosticMetric metric;
         if(diagnostics.Get(name, metric))
         {
            return metric.average_value;
         }
      }
      return 0.0;
   }
};

#endif // TA_CPERFORMANCE_MONITOR_MQH
