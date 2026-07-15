//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : IStateMachine.mqh                                            |
//| Module   : 02_Services/StateMachine                                     |
//| Task     : 203 - State Machine Service                                  |
//| Purpose  : Interface resmi State Machine Service (IStateMachine)        |
//|            untuk mengontrol siklus hidup state utama aplikasi.          |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_ISTATE_MACHINE_MQH
#define TA_ISTATE_MACHINE_MQH

#include "StateMachineTypes.mqh"

interface IStateMachine
{
   // Lifecycle
   bool Init();
   void Shutdown();
   bool IsReady() const;

   // State Management
   ENUM_TA_FRAMEWORK_STATE GetCurrentState() const;
   bool CanTransitionTo(const ENUM_TA_FRAMEWORK_STATE new_state) const;
   bool TransitionTo(const ENUM_TA_FRAMEWORK_STATE new_state);
};

#endif // TA_ISTATE_MACHINE_MQH
