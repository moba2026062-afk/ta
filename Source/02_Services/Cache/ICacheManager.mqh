//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : ICacheManager.mqh                                            |
//| Module   : 02_Services/Cache                                            |
//| Task     : 206 - Cache Manager                                          |
//| Purpose  : Interface resmi Cache Manager (ICacheManager)                |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_ICACHE_MANAGER_MQH
#define TA_ICACHE_MANAGER_MQH

interface ICacheManager
{
   // Lifecycle
   bool Init();
   void Shutdown();
   bool IsReady() const;

   // Cache Operations
   bool SetString(const string key, const string value, const int ttl_seconds = 0);
   bool GetString(const string key, string &out_value);

   bool SetDouble(const string key, const double value, const int ttl_seconds = 0);
   bool GetDouble(const string key, double &out_value);

   bool SetInt(const string key, const int value, const int ttl_seconds = 0);
   bool GetInt(const string key, int &out_value);

   bool Delete(const string key);
   void Clear();
   int  EvictExpired();
};

#endif // TA_ICACHE_MANAGER_MQH
