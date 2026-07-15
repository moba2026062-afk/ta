//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : CEventBus.mqh                                                |
//| Module   : 02_Services/EventBus                                         |
//| Task     : 201 - Event Bus Service                                      |
//| Purpose  : Implementasi konkrit Event Bus Service (CEventBus)            |
//|            dengan dukungan prioritized queues dan loop protection.       |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_CEVENT_BUS_MQH
#define TA_CEVENT_BUS_MQH

#include "IEventBus.mqh"

// Struktur internal untuk pemetaan Event Type ke Subscribers
struct SSubscription
{
   string             event_type;
   IEventSubscriber  *subscribers[];
};

class CEventBus : public CBaseObject, public IEventBus
{
private:
   bool                 m_is_ready;
   SSubscription        m_subscriptions[];

   // Queues per priority (EVENT_SYSTEM_SPEC.md Section 8)
   CEvent              *m_queue_critical[];
   CEvent              *m_queue_high[];
   CEvent              *m_queue_normal[];
   CEvent              *m_queue_low[];
   CEvent              *m_queue_background[];

   // Loop Protection (EVENT_SYSTEM_SPEC.md Section 13)
   string               m_active_publishes[];
   int                  m_max_recursion_depth;

   // Statistics
   int                  m_total_published;
   int                  m_total_queued;
   int                  m_total_dispatched;

   // Helper untuk membersihkan array queue secara aman
   void FreeQueueArray(CEvent *&arr[])
   {
      int size = ArraySize(arr);
      for(int i = 0; i < size; i++)
      {
         if(arr[i] != NULL)
         {
            delete arr[i];
            arr[i] = NULL;
         }
      }
      ArrayResize(arr, 0);
   }

   // Helper mencari subscription entry
   int FindSubscriptionIndex(const string event_type) const
   {
      int size = ArraySize(m_subscriptions);
      for(int i = 0; i < size; i++)
      {
         if(m_subscriptions[i].event_type == event_type)
            return i;
      }
      return -1;
   }

   // Helper loop protection
   bool IsEventInActiveStack(const string event_type) const
   {
      int size = ArraySize(m_active_publishes);
      for(int i = 0; i < size; i++)
      {
         if(m_active_publishes[i] == event_type)
            return true;
      }
      return false;
   }

public:
   CEventBus()
   {
      m_is_ready = false;
      m_max_recursion_depth = 10;
      m_total_published = 0;
      m_total_queued = 0;
      m_total_dispatched = 0;
   }

   ~CEventBus()
   {
      Shutdown();
   }

   // Lifecycle
   virtual bool Init()
   {
      if(m_is_ready)
         return true;

      ArrayResize(m_subscriptions, 0);
      ClearQueue();
      ArrayResize(m_active_publishes, 0);

      m_is_ready = true;
      return true;
   }

   virtual void Shutdown()
   {
      if(!m_is_ready)
         return;

      ClearQueue();
      ArrayResize(m_subscriptions, 0);
      ArrayResize(m_active_publishes, 0);
      m_is_ready = false;
   }

   virtual bool IsReady() const { return m_is_ready; }

   // Subscription Management
   virtual bool Subscribe(const string event_type, IEventSubscriber *subscriber)
   {
      if(!m_is_ready)
         return false;
      if(subscriber == NULL || event_type == "")
         return false;

      int idx = FindSubscriptionIndex(event_type);
      if(idx == -1)
      {
         // Buat baru
         int old_size = ArraySize(m_subscriptions);
         ArrayResize(m_subscriptions, old_size + 1);
         idx = old_size;
         m_subscriptions[idx].event_type = event_type;
         ArrayResize(m_subscriptions[idx].subscribers, 0);
      }

      // Pastikan tidak duplikat
      int sub_size = ArraySize(m_subscriptions[idx].subscribers);
      for(int i = 0; i < sub_size; i++)
      {
         if(m_subscriptions[idx].subscribers[i] == subscriber)
            return true; // Sudah terdaftar
      }

      ArrayResize(m_subscriptions[idx].subscribers, sub_size + 1);
      m_subscriptions[idx].subscribers[sub_size] = subscriber;
      return true;
   }

   virtual bool Unsubscribe(const string event_type, IEventSubscriber *subscriber)
   {
      if(!m_is_ready)
         return false;
      if(subscriber == NULL || event_type == "")
         return false;

      int idx = FindSubscriptionIndex(event_type);
      if(idx == -1)
         return true;

      int sub_size = ArraySize(m_subscriptions[idx].subscribers);
      int found_idx = -1;
      for(int i = 0; i < sub_size; i++)
      {
         if(m_subscriptions[idx].subscribers[i] == subscriber)
         {
            found_idx = i;
            break;
         }
      }

      if(found_idx != -1)
      {
         // Geser dan resize
         for(int i = found_idx; i < sub_size - 1; i++)
         {
            m_subscriptions[idx].subscribers[i] = m_subscriptions[idx].subscribers[i + 1];
         }
         ArrayResize(m_subscriptions[idx].subscribers, sub_size - 1);
      }
      return true;
   }

   // Sync Publish
   virtual bool Publish(CEvent *event)
   {
      if(!m_is_ready)
         return false;
      if(event == NULL)
         return false;

      string ev_type = event.GetEventType();

      // Loop Protection (EVENT_SYSTEM_SPEC.md Section 13)
      if(IsEventInActiveStack(ev_type))
      {
         Print(TA_FRAMEWORK_PREFIX, "ERROR: Event Loop detected for Event: ", ev_type, ". Aborting Publish.");
         delete event; // Bersihkan event untuk mencegah kebocoran memori!
         return false;
      }

      int current_depth = ArraySize(m_active_publishes);
      if(current_depth >= m_max_recursion_depth)
      {
         Print(TA_FRAMEWORK_PREFIX, "ERROR: Max recursion depth (", m_max_recursion_depth, ") exceeded. Aborting Publish of: ", ev_type);
         delete event; // Bersihkan event untuk mencegah kebocoran memori!
         return false;
      }

      // Push to active publishers stack
      ArrayResize(m_active_publishes, current_depth + 1);
      m_active_publishes[current_depth] = ev_type;

      // Temukan subscribers dan dispatch
      int idx = FindSubscriptionIndex(ev_type);
      if(idx != -1)
      {
         int sub_size = ArraySize(m_subscriptions[idx].subscribers);
         for(int i = 0; i < sub_size; i++)
         {
            IEventSubscriber *sub = m_subscriptions[idx].subscribers[i];
            if(sub != NULL)
            {
               sub.OnEvent(event);
            }
         }
      }

      // Pop from active publishers stack
      ArrayResize(m_active_publishes, current_depth);

      event.SetDispatched(true);
      m_total_published++;

      // Hapus event secara aman setelah pemanggilan Publish sinkron selesai (Mencegah Kebocoran Memori!)
      delete event;
      return true;
   }

   // Async Queue Event
   virtual bool QueueEvent(CEvent *event)
   {
      if(!m_is_ready)
         return false;
      if(event == NULL)
         return false;

      ENUM_TA_EVENT_PRIORITY priority = event.GetPriority();
      int size = 0;

      switch(priority)
      {
         case TA_EVENT_PRIORITY_CRITICAL:
            size = ArraySize(m_queue_critical);
            ArrayResize(m_queue_critical, size + 1);
            m_queue_critical[size] = event;
            break;
         case TA_EVENT_PRIORITY_HIGH:
            size = ArraySize(m_queue_high);
            ArrayResize(m_queue_high, size + 1);
            m_queue_high[size] = event;
            break;
         case TA_EVENT_PRIORITY_NORMAL:
            size = ArraySize(m_queue_normal);
            ArrayResize(m_queue_normal, size + 1);
            m_queue_normal[size] = event;
            break;
         case TA_EVENT_PRIORITY_LOW:
            size = ArraySize(m_queue_low);
            ArrayResize(m_queue_low, size + 1);
            m_queue_low[size] = event;
            break;
         case TA_EVENT_PRIORITY_BACKGROUND:
            size = ArraySize(m_queue_background);
            ArrayResize(m_queue_background, size + 1);
            m_queue_background[size] = event;
            break;
      }

      m_total_queued++;
      return true;
   }

   // Helper internal untuk men-dispatch array queue spesifik
   int DispatchQueueArray(CEvent *&queue[])
   {
      int count = 0;
      int size = ArraySize(queue);
      for(int i = 0; i < size; i++)
      {
         CEvent *event = queue[i];
         if(event != NULL)
         {
            // Panggil penyebaran internal tanpa delete ganda (karena Publish akan mendelete event tersebut)
            m_total_dispatched++;
            count++;

            // Simpan copy pointer sebelum dispatch
            CEvent *to_dispatch = event;
            queue[i] = NULL; // lepaskan dari antrean terlebih dahulu

            Publish(to_dispatch); // Publish akan secara otomatis menghapus instans ini
         }
      }
      ArrayResize(queue, 0);
      return count;
   }

   // Dispatch queued events
   virtual int DispatchEvents()
   {
      if(!m_is_ready)
         return 0;

      int total_dispatched = 0;

      // Dispatch berdasarkan prioritas (Section 8)
      total_dispatched += DispatchQueueArray(m_queue_critical);
      total_dispatched += DispatchQueueArray(m_queue_high);
      total_dispatched += DispatchQueueArray(m_queue_normal);
      total_dispatched += DispatchQueueArray(m_queue_low);
      total_dispatched += DispatchQueueArray(m_queue_background);

      return total_dispatched;
   }

   // Clear Queue
   virtual void ClearQueue()
   {
      FreeQueueArray(m_queue_critical);
      FreeQueueArray(m_queue_high);
      FreeQueueArray(m_queue_normal);
      FreeQueueArray(m_queue_low);
      FreeQueueArray(m_queue_background);
   }

   // Get statistics / diagnostics info
   virtual int GetQueueSize() const
   {
      return ArraySize(m_queue_critical) +
             ArraySize(m_queue_high) +
             ArraySize(m_queue_normal) +
             ArraySize(m_queue_low) +
             ArraySize(m_queue_background);
   }

   virtual int GetSubscriberCount(const string event_type = "") const
   {
      if(event_type == "")
      {
         int count = 0;
         int size = ArraySize(m_subscriptions);
         for(int i = 0; i < size; i++)
         {
            count += ArraySize(m_subscriptions[i].subscribers);
         }
         return count;
      }
      else
      {
         int idx = FindSubscriptionIndex(event_type);
         if(idx == -1)
            return 0;
         return ArraySize(m_subscriptions[idx].subscribers);
      }
   }
};

#endif // TA_CEVENT_BUS_MQH
