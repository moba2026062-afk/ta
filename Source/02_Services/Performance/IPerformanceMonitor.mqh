//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : IPerformanceMonitor.mqh                                      |
//| Module   : 02_Services/Performance                                      |
//| Task     : 214 & 215 - Performance & Metrics                            |
//| Purpose  : Interface resmi Performance Monitor (IPerformanceMonitor)    |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_IPERFORMANCE_MONITOR_MQH
#define TA_IPERFORMANCE_MONITOR_MQH

interface IPerformanceMonitor
{
   bool Init();
   void Shutdown();
   bool IsReady() const;

   // Performance Monitoring Abstractions
   void   StartMetric(const string name);
   double EndMetric(const string name);
   double GetAverageMetric(const string name) const;
};

#endif // TA_IPERFORMANCE_MONITOR_MQH
