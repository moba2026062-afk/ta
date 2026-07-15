//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : CConfiguration.mqh                                           |
//| Module   : 02_Services/Configuration                                    |
//| Task     : 108 - Configuration Service                                  |
//| Purpose  : Implementasi IConfiguration -- Pengelola Konfigurasi Terpusat|
//|            dengan model Merge Chain (8 Layer) dan 10 Public API resmi   |
//|            sesuai standard API_GUIDELINE.md Section 14.                 |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| Depends On (Spec) :                                                     |
//|     CONFIGURATION_SPEC.md v1.5                                          |
//|     API_GUIDELINE.md v1.2                                               |
//|                                                                         |
//| Depends On (Code) :                                                     |
//|     Source/00_Foundation/Common/TA_Namespace.mqh     (Task 102)          |
//|     Source/00_Foundation/Types/TA_GlobalEnum.mqh      (Task 103)         |
//|     Source/00_Foundation/Types/TA_CommonStruct.mqh    (Task 103, SResult)|
//|     Source/00_Foundation/Constants/TA_GlobalConstant.mqh (Task 104)      |
//|     Source/00_Foundation/Utility/TA_StringUtil.mqh    (Task 105)         |
//|     IConfiguration.mqh                                (Task 108)         |
//|     ConfigurationTypes.mqh                            (Task 108)         |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_CONFIGURATION_CLOGGER_MQH
#define TA_CONFIGURATION_CLOGGER_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"
#include "../../00_Foundation/Types/TA_GlobalEnum.mqh"
#include "../../00_Foundation/Types/TA_CommonStruct.mqh"
#include "../../00_Foundation/Constants/TA_GlobalConstant.mqh"
#include "../../00_Foundation/Utility/TA_StringUtil.mqh"
#include "IConfiguration.mqh"
#include "ConfigurationTypes.mqh"

// Struktur pembantu untuk array dinamis per Layer
struct SConfigEntryArray
{
   SConfigEntry entries[];
};

class CConfiguration : public CBaseObject, public IConfiguration
{
private:
   bool              m_ready;
   SConfigEntryArray m_store[8]; // Array 8 Layer untuk menyimpan entri sesuai prioritas

   //+------------------------------------------------------------------+
   //| LayerToFolderName() : Memetakan enum layer ke nama folder fisik  |
   //+------------------------------------------------------------------+
   string LayerToFolderName(const ENUM_TA_CONFIG_LAYER layer) const
   {
      switch(layer)
      {
         case TA_CONFIG_LAYER_DEFAULT:   return "Default";
         case TA_CONFIG_LAYER_FRAMEWORK: return "Framework";
         case TA_CONFIG_LAYER_WORKSPACE: return "Workspace";
         case TA_CONFIG_LAYER_MODULE:    return "Module";
         case TA_CONFIG_LAYER_PLUGIN:    return "Plugin";
         case TA_CONFIG_LAYER_USER:      return "User";
         case TA_CONFIG_LAYER_RUNTIME:   return "Runtime";
         case TA_CONFIG_LAYER_SESSION:   return "Session";
         default:                        return "Default";
      }
   }

   //+------------------------------------------------------------------+
   //| EnsureDirectory() : Menjamin folder penyimpanan ada             |
   //+------------------------------------------------------------------+
   bool EnsureDirectory(const string folder) const
   {
      ResetLastError();
      if(FolderCreate(folder, 0))
         return true;
      return (GetLastError() == 0);
   }

   //+------------------------------------------------------------------+
   //| BuildFilePath() : Menyusun path file penyimpanan untuk satu layer|
   //+------------------------------------------------------------------+
   string BuildFilePath(const ENUM_TA_CONFIG_LAYER layer) const
   {
      return "Configuration\\" + LayerToFolderName(layer) + "\\config.txt";
   }

   //+------------------------------------------------------------------+
   //| PopulateDefaults() : Isi Layer DEFAULT dengan nilai awal pabrik  |
   //+------------------------------------------------------------------+
   void PopulateDefaults()
   {
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[0].Reset();
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[0].id       = "CONFIG_VERSION";
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[0].category = TA_CONFIG_CATEGORY_FRAMEWORK;
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[0].value    = "0.1.0";
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[0].state    = 1;
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[0].priority = TA_CONFIG_LAYER_DEFAULT;

      m_store[TA_CONFIG_LAYER_DEFAULT].entries[1].Reset();
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[1].id       = "CONFIG_LANGUAGE";
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[1].category = TA_CONFIG_CATEGORY_APPLICATION;
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[1].value    = "en";
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[1].state    = 1;
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[1].priority = TA_CONFIG_LAYER_DEFAULT;

      m_store[TA_CONFIG_LAYER_DEFAULT].entries[2].Reset();
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[2].id       = "CONFIG_DEFAULT_THEME";
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[2].category = TA_CONFIG_CATEGORY_THEME;
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[2].value    = "Dark";
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[2].state    = 1;
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[2].priority = TA_CONFIG_LAYER_DEFAULT;

      m_store[TA_CONFIG_LAYER_DEFAULT].entries[3].Reset();
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[3].id       = "CONFIG_DEFAULT_WORKSPACE";
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[3].category = TA_CONFIG_CATEGORY_WORKSPACE;
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[3].value    = "Default";
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[3].state    = 1;
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[3].priority = TA_CONFIG_LAYER_DEFAULT;

      m_store[TA_CONFIG_LAYER_DEFAULT].entries[4].Reset();
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[4].id       = "CONFIG_PERFORMANCE_TARGET";
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[4].category = TA_CONFIG_CATEGORY_PERFORMANCE;
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[4].value    = "0.5";
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[4].state    = 1;
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[4].priority = TA_CONFIG_LAYER_DEFAULT;

      m_store[TA_CONFIG_LAYER_DEFAULT].entries[5].Reset();
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[5].id       = "CONFIG_LOG_LEVEL";
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[5].category = TA_CONFIG_CATEGORY_DEVELOPER;
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[5].value    = "2"; // INFO
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[5].state    = 1;
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[5].priority = TA_CONFIG_LAYER_DEFAULT;

      m_store[TA_CONFIG_LAYER_DEFAULT].entries[6].Reset();
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[6].id       = "CONFIG_ERROR_LEVEL";
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[6].category = TA_CONFIG_CATEGORY_FRAMEWORK;
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[6].value    = "5"; // ERROR
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[6].state    = 1;
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[6].priority = TA_CONFIG_LAYER_DEFAULT;

      m_store[TA_CONFIG_LAYER_DEFAULT].entries[7].Reset();
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[7].id       = "CONFIG_FRAMEWORK_DEV_MODE";
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[7].category = TA_CONFIG_CATEGORY_DEVELOPER;
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[7].value    = "false";
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[7].state    = 1;
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[7].priority = TA_CONFIG_LAYER_DEFAULT;

      m_store[TA_CONFIG_LAYER_DEFAULT].entries[8].Reset();
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[8].id       = "CONFIG_CACHE_POLICY";
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[8].category = TA_CONFIG_CATEGORY_FRAMEWORK;
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[8].value    = "TTL";
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[8].state    = 1;
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[8].priority = TA_CONFIG_LAYER_DEFAULT;

      m_store[TA_CONFIG_LAYER_DEFAULT].entries[9].Reset();
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[9].id       = "CONFIG_PLUGIN_POLICY";
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[9].category = TA_CONFIG_CATEGORY_PLUGIN;
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[9].value    = "Strict";
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[9].state    = 1;
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[9].priority = TA_CONFIG_LAYER_DEFAULT;

      m_store[TA_CONFIG_LAYER_DEFAULT].entries[10].Reset();
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[10].id       = "CONFIG_SECURITY_POLICY";
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[10].category = TA_CONFIG_CATEGORY_SECURITY;
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[10].value    = "High";
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[10].state    = 1;
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[10].priority = TA_CONFIG_LAYER_DEFAULT;
   }

   //+------------------------------------------------------------------+
   //| WriteLayerToDisk() : Menyimpan entri layer ke file config.txt    |
   //+------------------------------------------------------------------+
   bool WriteLayerToDisk(const ENUM_TA_CONFIG_LAYER layer) const
   {
      if(layer == TA_CONFIG_LAYER_DEFAULT)
         return true; // Layer Default tidak disimpan ke disk (hardcoded fallback)

      string path = BuildFilePath(layer);
      int size = ArraySize(m_store[layer].entries);
      if(size == 0)
         return true; // Tidak ada data untuk disimpan

      string folder = "Configuration\\" + LayerToFolderName(layer);
      EnsureDirectory(folder);

      int handle = FileOpen(path, FILE_WRITE | FILE_TXT | FILE_ANSI | FILE_SHARE_READ);
      if(handle == INVALID_HANDLE)
         return false;

      for(int i = 0; i < size; i++)
      {
         const SConfigEntry e = m_store[layer].entries[i];
         if(e.state > 0)
         {
            string line = e.id + "=" + e.value + "," + (string)(int)e.category + "," + e.version + "," + e.owner;
            FileWriteString(handle, line + "\r\n");
         }
      }
      FileClose(handle);
      return true;
   }

   //+------------------------------------------------------------------+
   //| ReadLayerFromDisk() : Membaca entri layer dari file config.txt   |
   //+------------------------------------------------------------------+
   bool ReadLayerFromDisk(const ENUM_TA_CONFIG_LAYER layer)
   {
      if(layer == TA_CONFIG_LAYER_DEFAULT)
         return true;

      string path = BuildFilePath(layer);
      ResetLastError();
      if(!FileIsExist(path))
         return true; // Wajar jika file belum ada

      int handle = FileOpen(path, FILE_READ | FILE_TXT | FILE_ANSI | FILE_SHARE_READ);
      if(handle == INVALID_HANDLE)
         return false;

      // Kosongkan array layer sebelum load
      ArrayFree(m_store[layer].entries);

      while(!FileIsEnding(handle))
      {
         string line = FileReadString(handle);
         line = TA_StringTrim(line);
         if(TA_StringIsEmpty(line))
            continue;

         int sep_eq = StringFind(line, "=");
         if(sep_eq <= 0)
            continue;

         string key = StringSubstr(line, 0, sep_eq);
         string rest = StringSubstr(line, sep_eq + 1);

         string parts[];
         int num_parts = TA_StringSplit(rest, ',', parts);
         if(num_parts == 0)
            continue;

         SConfigEntry e;
         e.Reset();
         e.id       = key;
         e.value    = parts[0];
         e.category = (num_parts > 1) ? (ENUM_TA_CONFIG_CATEGORY)StringToInteger(parts[1]) : TA_CONFIG_CATEGORY_FRAMEWORK;
         e.version  = (num_parts > 2) ? parts[2] : "1.0";
         e.owner    = (num_parts > 3) ? parts[3] : "";
         e.priority = layer;
         e.state    = 1;
         e.source   = path;
         e.created  = TimeCurrent();
         e.modified = TimeCurrent();

         // Tambahkan langsung ke memori layer
         int cur_size = ArraySize(m_store[layer].entries);
         ArrayResize(m_store[layer].entries, cur_size + 1);
         m_store[layer].entries[cur_size] = e;
      }
      FileClose(handle);
      return true;
   }

public:
   CConfiguration()
   {
      m_ready = false;
   }

   ~CConfiguration()
   {
      Shutdown();
   }

   bool Init()
   {
      if(m_ready)
         return true;

      // Inisialisasi kapasitas Default Layer
      ArrayResize(m_store[TA_CONFIG_LAYER_DEFAULT].entries, 11);
      PopulateDefaults();

      // Inisialisasi layer lainnya dengan ukuran 0
      for(int i = 1; i < 8; i++)
         ArrayResize(m_store[i].entries, 0);

      // Memuat file konfigurasi yang ada di disk
      for(int i = 1; i < 6; i++) // Load Framework (1) s.d User (5)
      {
         ReadLayerFromDisk((ENUM_TA_CONFIG_LAYER)i);
      }

      m_ready = true;
      return true;
   }

   void Shutdown()
   {
      if(!m_ready)
         return;

      // Simpan konfigurasi yang persisten ke disk
      for(int i = 1; i < 6; i++) // Save Framework (1) s.d User (5)
      {
         WriteLayerToDisk((ENUM_TA_CONFIG_LAYER)i);
      }

      m_ready = false;
   }

   bool IsReady() const { return m_ready; }

   //========================================================================
   // 10 METHOD PUBLIC API RESMI
   //========================================================================

   // 1. Create() : Daftarkan konfigurasi baru ke layer DEFAULT
   bool Create(const SConfigEntry &entry)
   {
      if(!m_ready) return false;

      SConfigEntry e = entry;
      e.priority = TA_CONFIG_LAYER_DEFAULT;
      e.created  = TimeCurrent();
      e.modified = TimeCurrent();
      e.state    = 1;

      SResult res;
      if(!Validate(e, res))
         return false;

      // Periksa apakah ID sudah ada di Default
      int size = ArraySize(m_store[TA_CONFIG_LAYER_DEFAULT].entries);
      for(int i = 0; i < size; i++)
      {
         if(m_store[TA_CONFIG_LAYER_DEFAULT].entries[i].id == e.id)
         {
            m_store[TA_CONFIG_LAYER_DEFAULT].entries[i] = e;
            return true;
         }
      }

      ArrayResize(m_store[TA_CONFIG_LAYER_DEFAULT].entries, size + 1);
      m_store[TA_CONFIG_LAYER_DEFAULT].entries[size] = e;
      return true;
   }

   // 2. Update() : Masukkan atau update entri ke layer spesifik
   bool Update(const SConfigEntry &entry)
   {
      if(!m_ready) return false;

      SResult res;
      if(!Validate(entry, res))
         return false;

      ENUM_TA_CONFIG_LAYER layer = entry.priority;
      int size = ArraySize(m_store[layer].entries);

      for(int i = 0; i < size; i++)
      {
         if(m_store[layer].entries[i].id == entry.id)
         {
            m_store[layer].entries[i]       = entry;
            m_store[layer].entries[i].state = 1;
            m_store[layer].entries[i].modified = TimeCurrent();
            return true;
         }
      }

      ArrayResize(m_store[layer].entries, size + 1);
      m_store[layer].entries[size]       = entry;
      m_store[layer].entries[size].state = 1;
      m_store[layer].entries[size].created = TimeCurrent();
      m_store[layer].entries[size].modified = TimeCurrent();
      return true;
   }

   // 3. Delete() : Hapus dari semua layer di memori
   bool Delete(const string config_id)
   {
      if(!m_ready) return false;

      bool found = false;
      for(int layer = 0; layer < 8; layer++)
      {
         int size = ArraySize(m_store[layer].entries);
         for(int i = 0; i < size; i++)
         {
            if(m_store[layer].entries[i].id == config_id)
            {
               // Geser elemen sisa ke kiri
               for(int j = i; j < (size - 1); j++)
                  m_store[layer].entries[j] = m_store[layer].entries[j + 1];

               ArrayResize(m_store[layer].entries, size - 1);
               found = true;
               break;
            }
         }
      }
      return found;
   }

   // 4. Get() : Consolidated Get (Prioritas tertinggi dari layer 7 s.d. 0)
   bool Get(const string config_id, SConfigEntry &out_entry) const
   {
      if(!m_ready) return false;

      for(int layer = 7; layer >= 0; layer--)
      {
         int size = ArraySize(m_store[layer].entries);
         for(int i = 0; i < size; i++)
         {
            if(m_store[layer].entries[i].id == config_id && m_store[layer].entries[i].state > 0)
            {
               out_entry = m_store[layer].entries[i];
               return true;
            }
         }
      }
      return false;
   }

   // 5. Find() : Ambil semua entri konsolidasi dalam satu kategori
   int Find(const ENUM_TA_CONFIG_CATEGORY category, SConfigEntry &out_entries[]) const
   {
      if(!m_ready) return 0;

      ArrayFree(out_entries);

      // Cari semua ID unik yang ada di seluruh layer untuk kategori ini
      string unique_ids[];
      for(int layer = 0; layer < 8; layer++)
      {
         int size = ArraySize(m_store[layer].entries);
         for(int i = 0; i < size; i++)
         {
            if(m_store[layer].entries[i].category == category && m_store[layer].entries[i].state > 0)
            {
               string id = m_store[layer].entries[i].id;
               bool is_dup = false;
               int u_size = ArraySize(unique_ids);
               for(int u = 0; u < u_size; u++)
               {
                  if(unique_ids[u] == id)
                  {
                     is_dup = true;
                     break;
                  }
               }
               if(!is_dup)
               {
                  ArrayResize(unique_ids, u_size + 1);
                  unique_ids[u_size] = id;
               }
            }
         }
      }

      // Lakukan consolidated Get untuk setiap ID unik
      int u_size = ArraySize(unique_ids);
      for(int u = 0; u < u_size; u++)
      {
         SConfigEntry e;
         if(Get(unique_ids[u], e))
         {
            int out_size = ArraySize(out_entries);
            ArrayResize(out_entries, out_size + 1);
            out_entries[out_size] = e;
         }
      }

      return ArraySize(out_entries);
   }

   // 6. Execute() : generic action coordinator
   bool Execute(const string action, const string payload, string &out_response)
   {
      if(!m_ready) return false;

      if(TA_StringEqualsIgnoreCase(action, "Load"))
      {
         for(int i = 1; i < 6; i++)
            ReadLayerFromDisk((ENUM_TA_CONFIG_LAYER)i);
         out_response = "SUCCESS_LOAD_ALL_LAYERS";
         return true;
      }
      else if(TA_StringEqualsIgnoreCase(action, "Save"))
      {
         bool all_ok = true;
         for(int i = 1; i < 6; i++)
         {
            if(!WriteLayerToDisk((ENUM_TA_CONFIG_LAYER)i))
               all_ok = false;
         }
         out_response = all_ok ? "SUCCESS_SAVE_ALL_LAYERS" : "PARTIAL_SAVE_FAILED";
         return all_ok;
      }
      else if(TA_StringEqualsIgnoreCase(action, "Reload"))
      {
         Reset();
         for(int i = 1; i < 6; i++)
            ReadLayerFromDisk((ENUM_TA_CONFIG_LAYER)i);
         out_response = "SUCCESS_HOT_RELOAD";
         return true;
      }
      else if(TA_StringEqualsIgnoreCase(action, "Backup"))
      {
         bool all_ok = true;
         for(int i = 1; i < 6; i++)
         {
            string src_path = BuildFilePath((ENUM_TA_CONFIG_LAYER)i);
            if(FileIsExist(src_path))
            {
               string dst_folder = "Configuration\\Backup\\" + LayerToFolderName((ENUM_TA_CONFIG_LAYER)i);
               EnsureDirectory("Configuration\\Backup");
               EnsureDirectory(dst_folder);
               string dst_path = dst_folder + "\\config.txt";

               ResetLastError();
               if(!FileCopy(src_path, 0, dst_path, FILE_COMMON)) // copy local
               {
                  // MQL5 FileCopy kustom
                  int src_handle = FileOpen(src_path, FILE_READ | FILE_BIN);
                  if(src_handle != INVALID_HANDLE)
                  {
                     int dst_handle = FileOpen(dst_path, FILE_WRITE | FILE_BIN);
                     if(dst_handle != INVALID_HANDLE)
                     {
                        uchar buffer[];
                        FileReadArray(src_handle, buffer);
                        FileWriteArray(dst_handle, buffer);
                        FileClose(dst_handle);
                     }
                     FileClose(src_handle);
                  }
               }
            }
         }
         out_response = "SUCCESS_BACKUP";
         return true;
      }
      else if(TA_StringEqualsIgnoreCase(action, "Restore"))
      {
         for(int i = 1; i < 6; i++)
         {
            string backup_path = "Configuration\\Backup\\" + LayerToFolderName((ENUM_TA_CONFIG_LAYER)i) + "\\config.txt";
            if(FileIsExist(backup_path))
            {
               string dst_path = BuildFilePath((ENUM_TA_CONFIG_LAYER)i);
               // Lakukan copy balik
               int src_handle = FileOpen(backup_path, FILE_READ | FILE_BIN);
               if(src_handle != INVALID_HANDLE)
               {
                  int dst_handle = FileOpen(dst_path, FILE_WRITE | FILE_BIN);
                  if(dst_handle != INVALID_HANDLE)
                  {
                     uchar buffer[];
                     FileReadArray(src_handle, buffer);
                     FileWriteArray(dst_handle, buffer);
                     FileClose(dst_handle);
                  }
                  FileClose(src_handle);
               }
            }
         }
         // Reload memori dari disk hasil restore
         Execute("Load", "", out_response);
         out_response = "SUCCESS_RESTORE";
         return true;
      }

      out_response = "UNKNOWN_ACTION";
      return false;
   }

   // 7. Validate() : Validasi input dasar
   bool Validate(const SConfigEntry &entry, SResult &out_result) const
   {
      out_result.Reset();
      if(StringLen(entry.id) == 0)
      {
         out_result.code = TA_RESULT_INVALID_ARGUMENT;
         out_result.message = "Config ID tidak boleh kosong";
         return false;
      }

      // Validasi range/tipe spesifik (best-effort)
      if(entry.id == "CONFIG_FRAMEWORK_DEV_MODE")
      {
         string v = entry.value;
         StringToLower(v);
         if(v != "true" && v != "false" && v != "1" && v != "0")
         {
            out_result.code = TA_RESULT_INVALID_ARGUMENT;
            out_result.message = "Value untuk CONFIG_FRAMEWORK_DEV_MODE harus true/false";
            return false;
         }
      }

      out_result.code = TA_RESULT_SUCCESS;
      return true;
   }

   // 8. Export() : Package active configs to string lines
   bool Export(const string path, string &out_package) const
   {
      out_package = "";
      SConfigEntry all_entries[];

      // Ambil seluruh kategori
      for(int cat = 0; cat <= 16; cat++)
      {
         SConfigEntry cat_entries[];
         int num = Find((ENUM_TA_CONFIG_CATEGORY)cat, cat_entries);
         for(int i = 0; i < num; i++)
         {
            int size = ArraySize(all_entries);
            ArrayResize(all_entries, size + 1);
            all_entries[size] = cat_entries[i];
         }
      }

      int total = ArraySize(all_entries);
      for(int i = 0; i < total; i++)
      {
         out_package += all_entries[i].id + "=" + all_entries[i].value + "\r\n";
      }

      if(StringLen(path) > 0)
      {
         int handle = FileOpen(path, FILE_WRITE | FILE_TXT | FILE_ANSI | FILE_SHARE_READ);
         if(handle == INVALID_HANDLE)
            return false;
         FileWriteString(handle, out_package);
         FileClose(handle);
      }

      return true;
   }

   // 9. Import() : Ambil dari luar, masukkan ke layer USER (5)
   bool Import(const string path, const bool confirm_overwrite, SResult &out_result)
   {
      out_result.Reset();
      ResetLastError();
      if(!FileIsExist(path))
         {
            out_result.code = TA_RESULT_NOT_FOUND;
            out_result.message = "File impor tidak ditemukan: " + path;
            return false;
         }

      int handle = FileOpen(path, FILE_READ | FILE_TXT | FILE_ANSI | FILE_SHARE_READ);
      if(handle == INVALID_HANDLE)
      {
         out_result.code = TA_RESULT_FAILED;
         out_result.message = "Gagal membuka file impor";
         return false;
      }

      while(!FileIsEnding(handle))
      {
         string line = FileReadString(handle);
         line = TA_StringTrim(line);
         if(TA_StringIsEmpty(line))
            continue;

         int sep_eq = StringFind(line, "=");
         if(sep_eq <= 0)
            continue;

         string key = StringSubstr(line, 0, sep_eq);
         string val = StringSubstr(line, sep_eq + 1);

         // Cek overwrite jika confirm_overwrite = true
         SConfigEntry existing;
         if(confirm_overwrite && Get(key, existing))
         {
            // Jangan overwrite jika prioritas lebih tinggi sudah ada di memori
            if((int)existing.priority > (int)TA_CONFIG_LAYER_USER)
               continue;
         }

         SConfigEntry e;
         e.Reset();
         e.id       = key;
         e.value    = val;
         e.category = TA_CONFIG_CATEGORY_USER;
         e.priority = TA_CONFIG_LAYER_USER;
         e.state    = 1;
         e.source   = path;

         Update(e);
      }

      FileClose(handle);
      out_result.code = TA_RESULT_SUCCESS;
      return true;
   }

   // 10. Reset() : Kembalikan semua layer non-default ke ukuran kosong
   void Reset()
   {
      // Kosongkan seluruh layer 1 s.d. 7 di memori
      for(int i = 1; i < 8; i++)
         ArrayFree(m_store[i].entries);

      // Kembalikan Layer Default ke ukuran semula dan isi ulang
      ArrayResize(m_store[TA_CONFIG_LAYER_DEFAULT].entries, 11);
      PopulateDefaults();
   }
};

#endif // TA_CONFIGURATION_CLOGGER_MQH
