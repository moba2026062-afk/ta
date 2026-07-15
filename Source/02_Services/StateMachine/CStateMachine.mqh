//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : CStateMachine.mqh                                            |
//| Module   : 02_Services/StateMachine                                     |
//| Task     : 203 - State Machine Service                                  |
//| Purpose  : Implementasi konkrit State Machine Service (CStateMachine)    |
//|            dengan validasi transisi ketat dan integrasi Event Bus.       |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_CSTATE_MACHINE_MQH
#define TA_CSTATE_MACHINE_MQH

#include "IStateMachine.mqh"
#include "../EventBus/IEventBus.mqh"
#include "../ServiceContainer/CServiceContainer.mqh"

class CStateMachine : public CBaseObject, public IStateMachine
{
private:
   bool                       m_is_ready;
   ENUM_TA_FRAMEWORK_STATE    m_current_state;

   // Helper untuk publish event transisi state ke Event Bus
   void PublishStateEvent(const string event_type)
   {
      IEventBus *event_bus = CServiceContainer::Resolve<IEventBus>();
      if(event_bus != NULL && event_bus.IsReady())
      {
         CEvent *event = new CEvent(event_type, TA_EVENT_PRIORITY_NORMAL, "StateMachine");
         event_bus.Publish(event);
         // CEventBus mengambil kepemilikan dan menghapus event di Publish sinkron
      }
   }

public:
   CStateMachine()
   {
      m_is_ready = false;
      m_current_state = TA_STATE_BOOT;
   }

   ~CStateMachine()
   {
      Shutdown();
   }

   // Lifecycle
   virtual bool Init()
   {
      if(m_is_ready)
         return true;

      m_current_state = TA_STATE_BOOT;
      m_is_ready = true;
      return true;
   }

   virtual void Shutdown()
   {
      if(!m_is_ready)
         return;

      m_current_state = TA_STATE_TERMINATED;
      m_is_ready = false;
   }

   virtual bool IsReady() const { return m_is_ready; }

   // State Management
   virtual ENUM_TA_FRAMEWORK_STATE GetCurrentState() const
   {
      return m_current_state;
   }

   virtual bool CanTransitionTo(const ENUM_TA_FRAMEWORK_STATE new_state) const
   {
      // 1. Tidak boleh melompati State (Happy Path) & harus mengikuti aturan transisi
      // (STATE_MACHINE_SPEC.md Section 6 & 7)

      // Kasus khusus: Transisi ke ERROR diizinkan dari fase startup atau RUNNING/PAUSED/SAVING
      if(new_state == TA_STATE_ERROR)
      {
         return (m_current_state >= TA_STATE_INITIALIZING && m_current_state <= TA_STATE_SAVING);
      }

      switch(m_current_state)
      {
         case TA_STATE_BOOT:
            return (new_state == TA_STATE_INITIALIZING);

         case TA_STATE_INITIALIZING:
            return (new_state == TA_STATE_LOADING_CONFIGURATION);

         case TA_STATE_LOADING_CONFIGURATION:
            return (new_state == TA_STATE_LOADING_SERVICES);

         case TA_STATE_LOADING_SERVICES:
            return (new_state == TA_STATE_LOADING_PLUGINS);

         case TA_STATE_LOADING_PLUGINS:
            return (new_state == TA_STATE_LOADING_WORKSPACE);

         case TA_STATE_LOADING_WORKSPACE:
            return (new_state == TA_STATE_READY);

         case TA_STATE_READY:
            return (new_state == TA_STATE_RUNNING || new_state == TA_STATE_SHUTDOWN);

         case TA_STATE_RUNNING:
            return (new_state == TA_STATE_PAUSED || new_state == TA_STATE_SAVING || new_state == TA_STATE_SHUTDOWN);

         case TA_STATE_PAUSED:
            return (new_state == TA_STATE_RUNNING || new_state == TA_STATE_SHUTDOWN);

         case TA_STATE_SAVING:
            return (new_state == TA_STATE_RUNNING || new_state == TA_STATE_SHUTDOWN);

         case TA_STATE_ERROR:
            return (new_state == TA_STATE_SHUTDOWN);

         case TA_STATE_SHUTDOWN:
            return (new_state == TA_STATE_TERMINATED);

         case TA_STATE_TERMINATED:
            return false; // Terminal state, tidak ada transisi keluar
      }

      return false;
   }

   virtual bool TransitionTo(const ENUM_TA_FRAMEWORK_STATE new_state)
   {
      if(!m_is_ready)
         return false;

      if(m_current_state == new_state)
         return true; // Transisi ke status yang sama diabaikan secara aman

      if(!CanTransitionTo(new_state))
      {
         Print(TA_FRAMEWORK_PREFIX, "INVALID TRANSITION: ", TA_FrameworkStateToString(m_current_state),
               " -> ", TA_FrameworkStateToString(new_state));
         return false;
      }

      ENUM_TA_FRAMEWORK_STATE old_state = m_current_state;
      m_current_state = new_state;

      Print(TA_FRAMEWORK_PREFIX, "STATE TRANSITION: ", TA_FrameworkStateToString(old_state),
            " -> ", TA_FrameworkStateToString(new_state));

      // Memicu Event yang sesuai dengan status baru (STATE_MACHINE_SPEC.md Section 8)
      switch(new_state)
      {
         case TA_STATE_LOADING_CONFIGURATION:
            PublishStateEvent("EVT_CONFIG_LOAD");
            break;

         case TA_STATE_LOADING_WORKSPACE:
            PublishStateEvent("EVT_WORKSPACE_LOAD");
            break;

         case TA_STATE_READY:
            PublishStateEvent("EVT_APP_READY");
            break;

         case TA_STATE_RUNNING:
            if(old_state == TA_STATE_READY)
               PublishStateEvent("EVT_APP_START");
            else if(old_state == TA_STATE_PAUSED || old_state == TA_STATE_SAVING)
               PublishStateEvent("EVT_APP_RESUME");
            break;

         case TA_STATE_PAUSED:
            PublishStateEvent("EVT_APP_PAUSE");
            break;

         case TA_STATE_SAVING:
            PublishStateEvent("EVT_WORKSPACE_SAVE");
            PublishStateEvent("EVT_CONFIG_SAVE");
            break;

         case TA_STATE_SHUTDOWN:
            PublishStateEvent("EVT_APP_STOP");
            break;

         case TA_STATE_TERMINATED:
            PublishStateEvent("EVT_APP_EXIT");
            break;

         case TA_STATE_ERROR:
            PublishStateEvent("EVT_ERROR");
            break;

         default:
            break;
      }

      return true;
   }
};

#endif // TA_CSTATE_MACHINE_MQH
