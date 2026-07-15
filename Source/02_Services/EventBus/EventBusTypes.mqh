//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : EventBusTypes.mqh                                            |
//| Module   : 02_Services/EventBus                                         |
//| Task     : 201 - Event Bus Service                                      |
//| Purpose  : Tipe dasar, struktur, prioritas, dan kelas Event             |
//|            sesuai dengan EVENT_SYSTEM_SPEC.md Section 12.               |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_EVENT_BUS_TYPES_MQH
#define TA_EVENT_BUS_TYPES_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"
#include "../../00_Foundation/Types/TA_BaseTypes.mqh"
#include "../../00_Foundation/Types/TA_GlobalEnum.mqh"
#include "../../00_Foundation/Types/TA_CommonStruct.mqh"

// Prioritas Event (EVENT_SYSTEM_SPEC.md Section 8)
enum ENUM_TA_EVENT_PRIORITY
{
   TA_EVENT_PRIORITY_BACKGROUND = 0,
   TA_EVENT_PRIORITY_LOW,
   TA_EVENT_PRIORITY_NORMAL,
   TA_EVENT_PRIORITY_HIGH,
   TA_EVENT_PRIORITY_CRITICAL
};

// Base class untuk Payload Event (EVENT_SYSTEM_SPEC.md Section 12)
class CEventPayload : public CBaseObject
{
public:
   virtual ~CEventPayload() {}
};

// Kelas CEvent (EVENT_SYSTEM_SPEC.md Section 12 & DATA_CONTRACT_SPEC.md Section 19)
class CEvent : public CBaseObject
{
private:
   string                  m_event_id;       // ID unik event (SSOT)
   string                  m_event_type;     // Tipe Event (mis. EVT_APP_START)
   datetime                m_timestamp;      // Waktu pembuatan event
   ENUM_TA_EVENT_PRIORITY  m_priority;       // Prioritas event
   string                  m_source_module;  // Modul pengirim (Publisher)
   string                  m_target_module;  // Modul target spesifik (opsional)
   CEventPayload          *m_payload;        // Payload dinamis berbasis polymorphism
   bool                    m_is_dispatched;  // Status pengiriman

public:
   CEvent(const string event_type, const ENUM_TA_EVENT_PRIORITY priority, const string source)
   {
      m_event_id      = DoubleToString(GetTickCount64(), 0) + "_" + IntegerToString(MathRand());
      m_event_type    = event_type;
      m_timestamp     = TimeCurrent();
      m_priority      = priority;
      m_source_module = source;
      m_target_module = "";
      m_payload       = NULL;
      m_is_dispatched = false;
   }

   ~CEvent()
   {
      if(m_payload != NULL)
      {
         delete m_payload;
         m_payload = NULL;
      }
   }

   string                  GetEventId() const      { return m_event_id; }
   string                  GetEventType() const    { return m_event_type; }
   datetime                GetTimestamp() const    { return m_timestamp; }
   ENUM_TA_EVENT_PRIORITY  GetPriority() const     { return m_priority; }
   string                  GetSourceModule() const { return m_source_module; }
   string                  GetTargetModule() const { return m_target_module; }
   CEventPayload*          GetPayload() const      { return m_payload; }
   bool                    IsDispatched() const    { return m_is_dispatched; }

   void SetTargetModule(const string target)       { m_target_module = target; }
   void SetPayload(CEventPayload *payload)         { m_payload = payload; }
   void SetDispatched(const bool dispatched)       { m_is_dispatched = dispatched; }
};

#endif // TA_EVENT_BUS_TYPES_MQH
