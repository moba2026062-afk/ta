//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : IEventBus.mqh                                                |
//| Module   : 02_Services/EventBus                                         |
//| Task     : 201 - Event Bus Service                                      |
//| Purpose  : Interface resmi Event Bus Service (IEventBus) sebagai       |
//|            saluran komunikasi asinkron dan sinkron antar module.         |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_IEVENT_BUS_MQH
#define TA_IEVENT_BUS_MQH

#include "EventBusTypes.mqh"
#include "IEventSubscriber.mqh"

interface IEventBus
{
   // Lifecycle
   bool Init();
   void Shutdown();
   bool IsReady() const;

   // Subscription Management (Register / Remove Subscriber)
   bool Subscribe(const string event_type, IEventSubscriber *subscriber);
   bool Unsubscribe(const string event_type, IEventSubscriber *subscriber);

   // Sync Publish (Immediate delivery to subscribers)
   bool Publish(CEvent *event);

   // Async Queue (Put in queue for later dispatching via DispatchEvents)
   bool QueueEvent(CEvent *event);

   // Dispatch queued events (processed by priority and FIFO)
   int DispatchEvents();

   // Clear queue
   void ClearQueue();

   // Get statistics / diagnostics info
   int GetQueueSize() const;
   int GetSubscriberCount(const string event_type = "") const;
};

#endif // TA_IEVENT_BUS_MQH
