//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : IConfiguration.mqh                                           |
//| Module   : 02_Services/Configuration                                    |
//| Task     : 108 - Configuration Service                                  |
//| Purpose  : Interface resmi Configuration Service (IConfiguration)       |
//|            yang mengekspos tepat 10 method Public API resmi sesuai      |
//|            dengan ketentuan API_GUIDELINE.md Section 14.                |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| Depends On (Spec) :                                                     |
//|     API_GUIDELINE.md v1.2       Section 14 (PUBLIC API)                 |
//|     CONFIGURATION_SPEC.md v1.5  Section 6  (CONFIGURATION SERVICE)      |
//|     SERVICE_CONTAINER_SPEC.md   Section 11 (CConfig vs CConfiguration)  |
//|                                                                         |
//| Depends On (Code) :                                                     |
//|     Source/00_Foundation/Common/TA_Namespace.mqh     (Task 102)          |
//|     Source/00_Foundation/Types/TA_GlobalEnum.mqh      (Task 103)         |
//|     Source/00_Foundation/Types/TA_CommonStruct.mqh    (Task 103, SResult)|
//|     ConfigurationTypes.mqh                            (Task 108)         |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_IKEY_CONFIGURATION_MQH
#define TA_IKEY_CONFIGURATION_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"
#include "../../00_Foundation/Types/TA_GlobalEnum.mqh"
#include "../../00_Foundation/Types/TA_CommonStruct.mqh"
#include "ConfigurationTypes.mqh"

interface IConfiguration
{
   //-- Lifecycle (SERVICE_CONTAINER_SPEC Section 8 & CONFIGURATION_SPEC Section 7)
   bool Init();
   void Shutdown();
   bool IsReady() const;

   //========================================================================
   // 10 METHOD PUBLIC API RESMI (API_GUIDELINE.md Section 14)
   //========================================================================

   // 1. Create() : Mendaftarkan entri konfigurasi baru ke tingkat paling dasar (Default).
   bool Create(const SConfigEntry &entry);

   // 2. Update() : Memperbarui nilai entri konfigurasi. Mendukung hot override
   //               dan merge chain berdasarkan prioritas layer (SConfigEntry.priority).
   bool Update(const SConfigEntry &entry);

   // 3. Delete() : Menghapus entri konfigurasi berdasarkan ID-nya.
   bool Delete(const string config_id);

   // 4. Get() : Mengambil entri konfigurasi tunggal yang terkonsolidasi (hasil merge)
   //            dari prioritas tertinggi yang aktif.
   bool Get(const string config_id, SConfigEntry &out_entry) const;

   // 5. Find() : Mencari seluruh entri konfigurasi dalam satu Kategori spesifik.
   //             Mengembalikan jumlah entri yang ditemukan dan mengisi out_entries.
   int Find(const ENUM_TA_CONFIG_CATEGORY category, SConfigEntry &out_entries[]) const;

   // 6. Execute() : Pintu eksekusi generik untuk tindakan operasional terpusat seperti:
   //                "Load"     - memuat konfigurasi dari penyimpanan fisik.
   //                "Save"     - menyimpan konfigurasi ke penyimpanan fisik.
   //                "Reload"   - menyegarkan ulang merge chain (Hot Reload).
   //                "Backup"   - melakukan pencadangan konfigurasi.
   //                "Restore"  - memulihkan konfigurasi dari berkas cadangan.
   bool Execute(const string action, const string payload, string &out_response);

   // 7. Validate() : Memvalidasi sebuah entri konfigurasi terhadap tipe data, range,
   //                 required, dan aturan dependensinya (CONFIGURATION_SPEC Section 18).
   bool Validate(const SConfigEntry &entry, SResult &out_result) const;

   // 8. Export() : Mengemas dan mengekspor seluruh konfigurasi ke file paket
   //               atau payload string terenkripsi (CONFIGURATION_SPEC Section 21).
   bool Export(const string path, string &out_package) const;

   // 9. Import() : Mengimpor dan menggabungkan paket konfigurasi dari luar,
   //               disertai proteksi konfirmasi overwrite (CONFIGURATION_SPEC Section 21).
   bool Import(const string path, const bool confirm_overwrite, SResult &out_result);

   // 10. Reset() : Mengembalikan seluruh konfigurasi ke nilai default pabrik
   //                (CONFIGURATION_SPEC Section 22).
   void Reset();
};

#endif // TA_IKEY_CONFIGURATION_MQH
