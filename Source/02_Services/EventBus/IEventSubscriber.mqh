//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : IEventSubscriber.mqh                                         |
//| Module   : 02_Services/EventBus                                         |
//| Task     : 201 - Event Bus Service                                      |
//| Purpose  : Interface resmi yang wajib diimplementasikan oleh setiap     |
//|            modul yang ingin menerima event dari Event Bus.               |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_IEVENT_SUBSCRIBER_MQH
#define TA_IEVENT_SUBSCRIBER_MQH

#include "EventBusTypes.mqh"

interface IEventSubscriber
{
   // Mengembalikan nama modul subscriber untuk debugging (mis. "Dashboard")
   string GetSubscriberName() const;

   // Dipanggil oleh Event Bus ketika event yang diikuti dipublish
   void OnEvent(const CEvent *event);
};

#endif // TA_IEVENT_SUBSCRIBER_MQH
