//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : TA_ErrorContract.mqh                                         |
//| Module   : 00_Foundation/Error                                          |
//| Task     : 106 - Error System (Contract & Code Standard)                |
//| Purpose  : Implementasi "Error Contract" (ERROR_HANDLING_SPEC Section 7)|
//|            -- struct SError sebagai Data Contract TUNGGAL untuk seluruh |
//|            Error/Warning/Exception/Runtime Failure di Framework (Rule 3 |
//|            & Rule 5: setiap Error wajib punya Error Code dan wajib      |
//|            dapat ditelusuri). File ini TIDAK mengimplementasikan Global |
//|            Error Manager (Section 12) maupun Module Error Handler      |
//|            (Section 11) -- keduanya Task lanjutan di Layer Service/     |
//|            Application, bukan Foundation (lih. NEXT IMMEDIATE STEP     |
//|            PROGRESS_LEDGER.md Sesi 33/34).                              |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| Depends On (Spec) :                                                     |
//|     ERROR_HANDLING_SPEC.md v1.2  Section 7  (ERROR CONTRACT)            |
//|     ERROR_HANDLING_SPEC.md v1.2  Section 5/6 (SEVERITY & RESPONSE)      |
//|     ERROR_HANDLING_SPEC.md v1.2  Section 19 (ERROR RULES)               |
//|                                                                         |
//| Depends On (Code) :                                                     |
//|     Source/00_Foundation/Common/TA_Namespace.mqh    (Task 102)          |
//|     Source/00_Foundation/Types/TA_BaseTypes.mqh      (Task 103)         |
//|     Source/00_Foundation/Types/TA_GlobalEnum.mqh     (Task 103, Sesi 34)|
//|     Source/00_Foundation/Error/TA_ErrorEnum.mqh       (Task 106)        |
//|     Source/00_Foundation/Error/TA_ErrorCode.mqh       (Task 106)        |
//|                                                                         |
//| Keputusan Desain -- SEVERITY memakai ENUM_TA_LOG_LEVEL langsung :       |
//|     ERROR_HANDLING_SPEC.md RECONCILIATION NOTE (v1.0->v1.1) mewajibkan  |
//|     Error Severity selaras SATU-KE-SATU dengan LOGGING_SPEC.md Log      |
//|     Level. Daripada membuat ENUM_TA_ERROR_SEVERITY terpisah yang harus  |
//|     dijaga manual agar tetap sinkron (berisiko drift, sama seperti      |
//|     drift yang baru diperbaiki di TA_GlobalEnum.mqh Sesi 34), SError    |
//|     memakai ENUM_TA_LOG_LEVEL (TA_GlobalEnum.mqh Section 2) LANGSUNG    |
//|     sebagai tipe field severity. Satu enum dipakai bersama Error System |
//|     (Task 106) dan Logger (Task 107) => penyelarasan dijamin compiler.  |
//|                                                                         |
//| Catatan Cakupan -- ID GENERATION :                                      |
//|     Field 'id' BUKAN di-generate otomatis oleh struct/helper ini.       |
//|     Section 12 (GLOBAL ERROR HANDLER) menyebut Global Error Manager     |
//|     bertanggung jawab menerima ("Receive Error") dan mengkategorikan    |
//|     Error -- pembuatan ID unik lintas-Framework (mis. counter/sequence  |
//|     thread-safe) secara logis adalah tanggung jawab Manager tersebut    |
//|     (Task lanjutan, BELUM ada di Foundation), bukan tanggung jawab      |
//|     Data Contract yang stateless. TA_MakeError() di bawah menerima 'id' |
//|     sebagai parameter (boleh 0 sementara bila pemanggil belum punya     |
//|     akses ke Manager), BUKAN membangkitkannya sendiri.                  |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_ERRORCONTRACT_MQH
#define TA_ERRORCONTRACT_MQH

#include "../Common/TA_Namespace.mqh"
#include "../Types/TA_BaseTypes.mqh"
#include "../Types/TA_GlobalEnum.mqh"
#include "TA_ErrorEnum.mqh"
#include "TA_ErrorCode.mqh"

//+------------------------------------------------------------------------+
//| SECTION 1 - SError : ERROR CONTRACT (ERROR_HANDLING_SPEC Section 7)     |
//+------------------------------------------------------------------------+
// Urutan field SENGAJA mengikuti urutan penyebutan di Section 7 dokumen
// spec (Error ID -> Error Code -> Category -> Severity -> Module -> Source
// -> Message -> Description -> Timestamp -> Stack Context -> Recovery
// Action -> Status -> Version) agar mudah diaudit silang baris demi baris.

struct SError
{
   ulong                         id;               // Error ID. Unik lintas-Framework, DIBERIKAN oleh
                                                     // pemanggil/Global Error Manager (lihat Catatan Cakupan
                                                     // di header file). 0 = belum di-assign oleh Manager.

   string                        code;              // Error Code, format "MODULE-NNN" (Section 8).
                                                     // WAJIB diisi via TA_ErrorCodeFormat() (TA_ErrorCode.mqh),
                                                     // BUKAN string literal bebas, agar format selalu konsisten.

   ENUM_TA_ERROR_CATEGORY        category;          // Category (Section 4).

   ENUM_TA_LOG_LEVEL             severity;          // Severity, memakai ENUM_TA_LOG_LEVEL (lih. Keputusan
                                                     // Desain di header file) -- SATU-KE-SATU dengan Log Level.

   string                        module;            // Nama Module/Service sumber Error (selaras
                                                     // SModuleInfo.name milik Module tersebut bila terdaftar
                                                     // di Service Container, TA_CommonStruct.mqh Section 4).

   string                        source;            // Lokasi kode sumber Error. Konvensi: isi dengan
                                                     // __FUNCTION__ MQL5 bawaan (opsional ditambah __LINE__
                                                     // oleh pemanggil), BUKAN nama file (sudah tercakup di
                                                     // __FUNCTION__ pada kebanyakan kasus praktis MQL5).

   string                        message;           // Pesan singkat, USER-SAFE. Rule 6 (Section 19): dilarang
                                                     // menampilkan Internal Detail ke User -- field ini yang
                                                     // ditampilkan ke User Notification (Section 14) untuk
                                                     // Severity INFO/WARNING/ERROR/CRITICAL. Jaga tetap ringkas
                                                     // dan tidak membocorkan detail implementasi internal.

   string                        description;       // Detail diagnostik lebih panjang, INTERNAL/DEVELOPER-
                                                     // ONLY (Log + Diagnostic Snapshot, Section 15/16). Boleh
                                                     // memuat konteks teknis yang TIDAK boleh dikirim ke 'message'.

   TATime                        timestamp;         // Waktu Error terjadi (waktu server/broker, TA_BaseTypes.mqh).

   string                        stack_context;      // Representasi manual jejak pemanggilan, mis.
                                                     // "CTrendEngine::Update -> CSwingProvider::GetLast".
                                                     // MQL5 tidak memiliki call-stack native yang dapat
                                                     // diintrospeksi saat runtime, sehingga field ini WAJIB
                                                     // diisi manual berjenjang oleh setiap layer pemanggil
                                                     // yang meneruskan SError ke atas (Section 13 - ERROR
                                                     // PROPAGATION), bukan dihasilkan otomatis oleh struct ini.

   ENUM_TA_ERROR_RECOVERY_ACTION recovery_action;    // Recovery Action terpilih/direncanakan (Section 10).

   ENUM_TA_ERROR_STATUS          status;            // Status siklus hidup Error saat ini (lih. TA_ErrorEnum.mqh).

   string                        version;            // TA_FRAMEWORK_VERSION (TA_Namespace.mqh) pada saat Error
                                                     // terjadi -- korelasi Diagnostic Snapshot/Crash Report
                                                     // (Section 16) terhadap versi build yang sedang berjalan.

   //+---------------------------------------------------------------------+
   //| Reset() : kembalikan ke kondisi "belum ada Error" yang aman.        |
   //+---------------------------------------------------------------------+
   void Reset()
   {
      id               = 0;
      code             = "";
      category         = TA_ERROR_CATEGORY_UNEXPECTED;
      severity         = TA_LOG_LEVEL_TRACE;
      module           = "";
      source           = "";
      message          = "";
      description      = "";
      timestamp        = 0;
      stack_context    = "";
      recovery_action  = TA_RECOVERY_ACTION_NONE;
      status           = TA_ERROR_STATUS_NEW;
      version          = "";
   }

   //+---------------------------------------------------------------------+
   //| IsValid() : pemeriksaan minimum Rule 3 (wajib Error Code) dan       |
   //| Rule 5 (wajib dapat ditelusuri -> module+source tidak boleh kosong).|
   //+---------------------------------------------------------------------+
   bool IsValid() const
   {
      if(StringLen(code) == 0)
         return false;
      if(!TA_ErrorCodeIsValidFormat(code))
         return false;
      if(StringLen(module) == 0)
         return false;
      if(StringLen(source) == 0)
         return false;
      if(timestamp <= 0)
         return false;
      return true;
   }

   //+---------------------------------------------------------------------+
   //| IsUserVisible() : Section 14 (USER NOTIFICATION) -- User hanya      |
   //| menerima INFO/WARNING/ERROR/CRITICAL. TRACE/DEBUG/NOTICE/FATAL      |
   //| TIDAK ditampilkan ke User via jalur notifikasi biasa (FATAL memakai |
   //| jalur Safe Shutdown/Crash Report tersendiri, Section 6 & 16; NOTICE |
   //| adalah "Ringkasan Kondisi Penting non-Error" untuk Log, bukan       |
   //| notifikasi User langsung, Section 6).                               |
   //+---------------------------------------------------------------------+
   bool IsUserVisible() const
   {
      return (severity == TA_LOG_LEVEL_INFO     ||
              severity == TA_LOG_LEVEL_WARNING  ||
              severity == TA_LOG_LEVEL_ERROR    ||
              severity == TA_LOG_LEVEL_CRITICAL);
   }
};

//+------------------------------------------------------------------------+
//| SECTION 2 - TA_MakeError() : HELPER KONSTRUKSI CEPAT                    |
//+------------------------------------------------------------------------+
// Pola sama dengan TA_MakeResult() (TA_CommonStruct.mqh Section 1): MQL5
// tidak konsisten mendukung parameterized constructor struct lintas-file,
// sehingga konstruksi terkontrol dilakukan lewat fungsi helper, bukan
// constructor. 'id' dan 'framework_version' sengaja jadi parameter wajib
// (bukan default tersembunyi) agar pemanggil sadar kedua nilai tersebut
// idealnya berasal dari Global Error Manager / TA_FRAMEWORK_VERSION,
// bukan di-hardcode di titik pemanggilan.

SError TA_MakeError(const ulong                         id,
                     const string                        module_code,
                     const int                           number,
                     const ENUM_TA_ERROR_CATEGORY        category,
                     const ENUM_TA_LOG_LEVEL              severity,
                     const string                        module,
                     const string                        source,
                     const string                        message,
                     const string                        description,
                     const string                        framework_version,
                     const string                        stack_context   = "",
                     const ENUM_TA_ERROR_RECOVERY_ACTION recovery_action = TA_RECOVERY_ACTION_NONE)
{
   SError e;
   e.Reset();

   e.id              = id;
   e.code            = TA_ErrorCodeFormat(module_code, number);
   e.category        = category;
   e.severity        = severity;
   e.module          = module;
   e.source          = source;
   e.message         = message;
   e.description     = description;
   e.timestamp       = TimeCurrent();
   e.stack_context   = stack_context;
   e.recovery_action = recovery_action;
   e.status          = TA_ERROR_STATUS_NEW;
   e.version         = framework_version;

   return e;
}

#endif // TA_ERRORCONTRACT_MQH
