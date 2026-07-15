//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : LoggerEvents.mqh                                             |
//| Module   : 02_Services/Logger                                           |
//| Task     : 107 - Logger (Async Queue Logger)                            |
//| Purpose  : Konstanta nama Event resmi milik Module Logger, format        |
//|            EVT_CATEGORY_ACTION (EVENT_SYSTEM_SPEC.md Section 11).       |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION (Nama Event SAJA -- lihat Catatan Cakupan)    |
//|                                                                         |
//| Depends On (Spec) :                                                     |
//|     EVENT_SYSTEM_SPEC.md  Section 11 (EVENT NAMING)                     |
//|                                                                         |
//| Depends On (Code) :                                                     |
//|     Source/00_Foundation/Common/TA_Namespace.mqh (Task 102)             |
//|                                                                         |
//| Catatan Cakupan -- BELUM DIPANCARKAN (bukan kelalaian) :                |
//|     D3 (PROGRESS_LEDGER.md) mewajibkan komunikasi antar-module bisnis   |
//|     via IEventBus. Namun IEventBus (Task 2xx, Layer 02_Services/        |
//|     EventBus) BELUM diimplementasikan pada saat Task 107 dieksekusi     |
//|     (lihat status folder 02_Services/EventBus/ - masih .gitkeep saja).  |
//|     File ini HANYA menyediakan konstanta nama Event yang SUDAH disiapkan|
//|     mengikuti format resmi, agar begitu IEventBus tersedia (Task lanjut-|
//|     an), CLogger.mqh tinggal memanggil Resolve(IEventBus)->Publish(...) |
//|     memakai konstanta ini TANPA perlu audit ulang penamaan. TIDAK ADA   |
//|     pemanggilan Publish() aktual di CLogger.mqh Task 107 -- pola sama   |
//|     dengan Task 106 yang sengaja tidak mengimplementasikan Section 11/12|
//|     ERROR_HANDLING_SPEC.md karena bergantung pada Service yang belum ada.|
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_LOGGER_EVENTS_MQH
#define TA_LOGGER_EVENTS_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"

//+------------------------------------------------------------------------+
//| SECTION 1 - NAMA EVENT RESMI MODULE LOGGER                              |
//+------------------------------------------------------------------------+

#define TA_EVT_LOG_WRITTEN          "EVT_LOG_WRITTEN"            // Satu SLogEntry berhasil masuk Queue.
#define TA_EVT_LOG_QUEUE_OVERFLOW   "EVT_LOG_QUEUE_OVERFLOW"     // Queue penuh, Entry tertua dibuang (drop-oldest).
#define TA_EVT_LOG_FLUSHED          "EVT_LOG_FLUSHED"            // Flush() selesai menulis batch ke disk.
#define TA_EVT_LOG_ROTATED          "EVT_LOG_ROTATED"            // Berpindah ke file Log hari baru (Daily Rotation).

#endif // TA_LOGGER_EVENTS_MQH
