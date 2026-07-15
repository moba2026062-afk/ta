//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : TA_BaseTypes.mqh                                             |
//| Module   : 00_Foundation/Types                                          |
//| Task     : 103 - Core Types (Base Types)                                |
//| Purpose  : Alias tipe dasar Framework agar seluruh Module memakai       |
//|            satu definisi tipe yang konsisten (bukan tipe primitif MQL5  |
//|            mentah yang tersebar), sehingga perubahan presisi/representasi|
//|            cukup dilakukan di satu titik (SSOT).                        |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| Depends On :                                                           |
//|     Source/00_Foundation/Common/TA_Namespace.mqh (Task 102)             |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_BASETYPES_MQH
#define TA_BASETYPES_MQH

#include "../Common/TA_Namespace.mqh"

//+------------------------------------------------------------------------+
//| SECTION 1 - ALIAS TIPE HARGA & VOLUME                                  |
//+------------------------------------------------------------------------+
// Alias ini TIDAK mengubah representasi bit (tetap double/long di MQL5),
// tujuannya semata dokumentasi intent di signature fungsi/struct agar
// mudah dibedakan dari double/long generik.

typedef double   TAPrice;      // Harga (bid/ask/open/close/level zona, dsb.)
typedef double   TAPips;       // Jarak dalam satuan pip/point ternormalisasi.
typedef double   TAVolume;     // Ukuran lot/volume order.
typedef long     TATicket;     // Ticket order/posisi/deal MT5 (ulong pada versi
                                // build baru MT5, dijaga 'long' untuk kompatibilitas
                                // signed-arithmetic internal Framework).
typedef long     TAMagic;      // Magic number Expert Advisor / Strategy.
typedef long     TAObjectId;   // ID internal Object Registry (Task 13xx), BUKAN
                                // nama string object chart MT5.
typedef datetime TATime;       // Alias waktu server/broker (bukan waktu lokal).
typedef int      TABarIndex;   // Index bar pada rangkaian waktu (0 = bar berjalan).
typedef uint     TAHandle;     // Handle indikator/resource internal Framework.

//+------------------------------------------------------------------------+
//| SECTION 2 - KONSTANTA NILAI TIDAK VALID (SENTINEL)                     |
//+------------------------------------------------------------------------+
// Dipakai sebagai nilai "belum di-set" / "invalid" secara konsisten,
// menggantikan kebiasaan hardcode -1 / 0 / EMPTY_VALUE yang tersebar.

#define TA_INVALID_PRICE      ((TAPrice)0.0)
#define TA_INVALID_TICKET     ((TATicket)-1)
#define TA_INVALID_MAGIC      ((TAMagic)-1)
#define TA_INVALID_OBJECT_ID  ((TAObjectId)-1)
#define TA_INVALID_HANDLE     ((TAHandle)INVALID_HANDLE)
#define TA_INVALID_BAR_INDEX  ((TABarIndex)-1)

//+------------------------------------------------------------------------+
//| SECTION 3 - BASE OBJECT FOR GENERIC POINTERS (MQL5 COMPATIBILITY)       |
//+------------------------------------------------------------------------+
// MQL5 tidak mendukung void* untuk variabel atau parameter fungsi. Kelas
// dasar CBaseObject ini disediakan agar seluruh objek, layanan, atau payload
// dapat direferensikan secara generik menggunakan pointer CBaseObject*.

class CBaseObject
{
public:
   virtual ~CBaseObject() {}
};

#endif // TA_BASETYPES_MQH
