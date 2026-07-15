//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : TA_ArrayUtil.mqh                                             |
//| Module   : 00_Foundation/Utility                                        |
//| Task     : 105 - Utilities (Array Utility)                              |
//| Purpose  : Fungsi bantu array generik lintas-Layer (search, remove,     |
//|            insert, reverse) berbasis MQL5 Template Function, agar       |
//|            Module dengan array besar (mis. Signal Task 8xx dengan       |
//|            limit TA_LIMIT_SIGNAL - Task 104) tidak menulis ulang        |
//|            operasi array dasar secara manual dan rawan off-by-one.      |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| Depends On :                                                           |
//|     Source/00_Foundation/Common/TA_Namespace.mqh   (Task 102)           |
//|                                                                         |
//| Catatan Desain :                                                        |
//|     Fungsi memakai MQL5 Template Function ('template<typename T>'),     |
//|     hanya kompatibel dengan tipe value-type sederhana (int, long,       |
//|     double, string, enum, dan struct TANPA anggota dinamis kompleks     |
//|     seperti array bersarang). Array of pointer (class) TIDAK didukung   |
//|     oleh template generik ini -- Module yang menyimpan array pointer    |
//|     (mis. CObjectRegistry - Task 207) wajib menulis helper khusus       |
//|     miliknya sendiri karena butuh semantik ownership yang berbeda.      |
//|                                                                         |
//| Catatan Ketergantungan Spek :                                           |
//|     Sama seperti TA_StringUtil.mqh/TA_MathUtil.mqh, signature fungsi    |
//|     di sini disusun dari kebutuhan umum Framework, bukan disalin dari   |
//|     spec teknis Utility yang lebih rinci (belum tersedia di workspace   |
//|     saat file ini dibuat). Wajib direkonsiliasi bila ditemukan.         |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_ARRAYUTIL_MQH
#define TA_ARRAYUTIL_MQH

#include "../Common/TA_Namespace.mqh"

//+------------------------------------------------------------------------+
//| SECTION 1 - PEMERIKSAAN DASAR                                           |
//+------------------------------------------------------------------------+

template<typename T>
bool TA_ArrayIsEmpty(const T &arr[])
{
   return (ArraySize(arr) == 0);
}

template<typename T>
bool TA_ArrayIsValidIndex(const T &arr[], const int index)
{
   return (index >= 0 && index < ArraySize(arr));
}

//+------------------------------------------------------------------------+
//| SECTION 2 - PENCARIAN                                                   |
//+------------------------------------------------------------------------+
// Berlaku untuk value-type yang mendukung operator '==' (int, long, double,
// string, enum). Untuk struct, MQL5 hanya mengizinkan '==' bila seluruh
// member mendukungnya secara implisit -- bila tidak, compiler akan
// menolak instantiate template ini (fail at compile time, bukan runtime,
// sehingga aman/predictable).

template<typename T>
int TA_ArrayIndexOf(const T &arr[], const T value)
{
   int size = ArraySize(arr);
   for(int i = 0; i < size; i++)
   {
      if(arr[i] == value)
         return i;
   }
   return -1;
}

template<typename T>
bool TA_ArrayContains(const T &arr[], const T value)
{
   return (TA_ArrayIndexOf(arr, value) >= 0);
}

//+------------------------------------------------------------------------+
//| SECTION 3 - AKSES AMAN (UJUNG ARRAY)                                    |
//+------------------------------------------------------------------------+
// Mengembalikan true/false via 'out_value' (bukan melempar/Print error),
// karena Error System (Task 106) belum aktif saat Layer Foundation ini
// dipakai oleh Module lain -- kontrak sukses/gagal wajib eksplisit di
// tingkat pemanggil (D9 - hot path OnTick tidak boleh bergantung ke
// mekanisme error yang lebih berat).

template<typename T>
bool TA_ArrayFirst(const T &arr[], T &out_value)
{
   if(ArraySize(arr) == 0)
      return false;
   out_value = arr[0];
   return true;
}

template<typename T>
bool TA_ArrayLast(const T &arr[], T &out_value)
{
   int size = ArraySize(arr);
   if(size == 0)
      return false;
   out_value = arr[size - 1];
   return true;
}

//+------------------------------------------------------------------------+
//| SECTION 4 - SISIP / HAPUS ELEMEN                                        |
//+------------------------------------------------------------------------+

template<typename T>
bool TA_ArrayRemoveAt(T &arr[], const int index)
{
   int size = ArraySize(arr);
   if(!TA_ArrayIsValidIndex(arr, index))
      return false;

   for(int i = index; i < (size - 1); i++)
      arr[i] = arr[i + 1];

   ArrayResize(arr, size - 1);
   return true;
}

template<typename T>
bool TA_ArrayInsertAt(T &arr[], const int index, const T value)
{
   int size = ArraySize(arr);
   if(index < 0 || index > size)
      return false;

   ArrayResize(arr, size + 1);
   for(int i = size; i > index; i--)
      arr[i] = arr[i - 1];

   arr[index] = value;
   return true;
}

template<typename T>
void TA_ArrayAppend(T &arr[], const T value)
{
   int size = ArraySize(arr);
   ArrayResize(arr, size + 1);
   arr[size] = value;
}

//+------------------------------------------------------------------------+
//| SECTION 5 - REVERSE / CLEAR                                             |
//+------------------------------------------------------------------------+

template<typename T>
void TA_ArrayReverse(T &arr[])
{
   int size = ArraySize(arr);
   int half  = size / 2;

   for(int i = 0; i < half; i++)
   {
      T temp             = arr[i];
      arr[i]              = arr[size - 1 - i];
      arr[size - 1 - i]   = temp;
   }
}

template<typename T>
void TA_ArrayClear(T &arr[])
{
   ArrayFree(arr);
}

#endif // TA_ARRAYUTIL_MQH
