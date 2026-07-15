//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : IServiceContainer.mqh                                        |
//| Module   : 02_Services/ServiceContainer                                 |
//| Task     : 202 - Service Container                                      |
//| Purpose  : Interface penamaan untuk Service Container (jika diperlukan) |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_ISERVICE_CONTAINER_MQH
#define TA_ISERVICE_CONTAINER_MQH

// Interface penanda kosong untuk layanan/service kontainer (opsional)
interface IService
{
   // Semua service utama dapat ditandai dengan IService jika diinginkan,
   // namun kita mendukung registrasi pointer void* generik untuk loose coupling penuh.
};

#endif // TA_ISERVICE_CONTAINER_MQH
