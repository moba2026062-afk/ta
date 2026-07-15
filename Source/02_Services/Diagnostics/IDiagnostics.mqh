//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : IDiagnostics.mqh                                             |
//| Module   : 02_Services/Diagnostics                                      |
//| Task     : 109 - Diagnostics Service                                    |
//| Purpose  : Interface resmi Diagnostics Service (IDiagnostics)            |
//|            yang mengekspos tepat 10 method Public API resmi sesuai      |
//|            dengan ketentuan API_GUIDELINE.md Section 14.                |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| Depends On (Spec) :                                                     |
//|     API_GUIDELINE.md v1.2       Section 14 (PUBLIC API)                 |
//|     PERFORMANCE_SPEC.md v1.2    Section 20 (SERVICE IDENTITY & OWNERSHIP)|
//|                                                                         |
//| Depends On (Code) :                                                     |
//|     Source/00_Foundation/Common/TA_Namespace.mqh     (Task 102)          |
//|     Source/00_Foundation/Types/TA_GlobalEnum.mqh      (Task 103)         |
//|     Source/00_Foundation/Types/TA_CommonStruct.mqh    (Task 103, SResult)|
//|     DiagnosticsTypes.mqh                              (Task 109)         |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_IDIAGNOSTICS_MQH
#define TA_IDIAGNOSTICS_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"
#include "../../00_Foundation/Types/TA_GlobalEnum.mqh"
#include "../../00_Foundation/Types/TA_CommonStruct.mqh"
#include "DiagnosticsTypes.mqh"

interface IDiagnostics
{
   //-- Lifecycle (SERVICE_CONTAINER_SPEC Section 8 & PERFORMANCE_SPEC Section 20)
   bool Init();
   void Shutdown();
   bool IsReady() const;

   //========================================================================
   // 10 METHOD PUBLIC API RESMI (API_GUIDELINE.md Section 14)
   //========================================================================

   // 1. Create() : Mendaftarkan metrik diagnostik baru.
   bool Create(const SDiagnosticMetric &metric);

   // 2. Update() : Memperbarui nilai metrik diagnostik secara langsung.
   bool Update(const SDiagnosticMetric &metric);

   // 3. Delete() : Menghapus metrik diagnostik berdasarkan nama.
   bool Delete(const string name);

   // 4. Get() : Mengambil data metrik diagnostik berdasarkan nama.
   bool Get(const string name, SDiagnosticMetric &out_metric) const;

   // 5. Find() : Mencari metrik berdasarkan prefix nama.
   //             Mengembalikan jumlah metrik yang ditemukan.
   int Find(const string prefix, SDiagnosticMetric &out_metrics[]) const;

   // 6. Execute() : Pintu eksekusi tindakan pengodean/monitoring performa, misal:
   //                "StartTimer" - Memulai stop-watch mikrodetik internal.
   //                "StopTimer"  - Menghentikan stopwatch dan memperbarui metrik target.
   //                "Report"     - Membuat laporan performa di tab expert.
   //                "SetSampling"- Mengatur frekuensi sampling diagnostik.
   bool Execute(const string action, const string payload, string &out_response);

   // 7. Validate() : Memeriksa apakah terjadi pelanggaran performa (PF-Violation)
   //                 sesuai target yang ditentukan (PERFORMANCE_SPEC Section 21).
   bool Validate(const SDiagnosticMetric &metric, SResult &out_result) const;

   // 8. Export() : Mengekspor laporan metrik performa ke berkas log/CSV kustom.
   bool Export(const string path, string &out_report) const;

   // 9. Import() : Mengimpor ambang batas konfigurasi performa atau data histori.
   bool Import(const string path, const bool confirm_overwrite, SResult &out_result);

   // 10. Reset() : Mengosongkan/mereset seluruh nilai akumulasi metrik ke 0.
   void Reset();
};

#endif // TA_IDIAGNOSTICS_MQH
