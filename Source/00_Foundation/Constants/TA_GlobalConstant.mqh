//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : TA_GlobalConstant.mqh                                        |
//| Module   : 00_Foundation/Constants                                      |
//| Task     : 104 - Constants (Global Constants)                           |
//| Purpose  : Konstanta lintas-Layer (Foundation s.d Plugins) yang dirujuk |
//|            lebih dari satu Module, sehingga angka "ajaib" (magic number)|
//|            tidak tersebar/duplikat di banyak file (CODING_STANDARD.md   |
//|            Section 8 & 18: "Magic Number tidak diperbolehkan. Gunakan   |
//|            Constant.").                                                 |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| Depends On :                                                           |
//|     Source/00_Foundation/Common/TA_Namespace.mqh   (Task 102)           |
//|     Source/00_Foundation/Types/TA_BaseTypes.mqh     (Task 103)          |
//|     Source/00_Foundation/Types/TA_GlobalEnum.mqh    (Task 103)          |
//|                                                                         |
//| Catatan Cakupan (D22 - Domain Engine adalah Owner mutlak datanya) :      |
//|     File ini HANYA memuat konstanta generik Framework yang dipakai      |
//|     lintas Module/Layer. Konstanta milik satu Module spesifik (mis.     |
//|     TA_MAX_SIGNAL milik Signal Engine, TA_DEFAULT_THEME milik Theme     |
//|     Manager) WAJIB didefinisikan di <ModuleName>Constants.mqh milik     |
//|     module tersebut (PROJECT_STRUCTURE_SPEC.md Section 26, MODULE       |
//|     STRUCTURE - contoh TrendConstants.mqh), bukan di sini, begitu       |
//|     Module terkait diimplementasikan.                                   |
//|                                                                         |
//| Catatan Ketergantungan Spek :                                           |
//|     Sumber angka pada file ini adalah PERFORMANCE_SPEC.md (ARCHITECTURE |
//|     LOCK, Section 4/5/11) dan OBJECT_REGISTRY_SPEC.md (ARCHITECTURE     |
//|     LOCK, Section 20) yang TERSEDIA di workspace saat file ini dibuat.  |
//|     Berbeda dengan Task 103 (Sesi 31), tidak ada Spec Debt pada Task    |
//|     ini karena kedua dokumen sumber berhasil dibaca penuh.              |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_GLOBALCONSTANT_MQH
#define TA_GLOBALCONSTANT_MQH

#include "../Common/TA_Namespace.mqh"
#include "../Types/TA_BaseTypes.mqh"
#include "../Types/TA_GlobalEnum.mqh"

//+------------------------------------------------------------------------+
//| SECTION 1 - OBJECT LIMIT (PERFORMANCE_SPEC.md Section 11)              |
//+------------------------------------------------------------------------+
// Target KAPASITAS MINIMUM (bukan hard cap) yang wajib tetap stabil tanpa
// degradasi performa lookup (D6/D7 PROGRESS_LEDGER.md, OBJECT_REGISTRY_SPEC.md
// Section 20). Dipakai oleh Object Registry (Task 207) sebagai ambang batas
// REGISTRY-003 (Memory Limit Exceeded) dan oleh Diagnostics (Task 109/214)
// sebagai referensi kapasitas saat pelaporan metrik.

#define TA_LIMIT_DRAWING_OBJECT     10000   // Drawing Object aktif (D6, D9).
#define TA_LIMIT_GUI_WIDGET         1000    // GUI Widget aktif.
#define TA_LIMIT_DASHBOARD_CONTROL  500     // Dashboard Control aktif.
#define TA_LIMIT_PLUGIN             100     // Plugin terpasang bersamaan.
#define TA_LIMIT_SIGNAL             10000   // Signal aktif/tersimpan.
// Catatan: Workspace dan History Record berstatus "Unlimited" pada
// PERFORMANCE_SPEC.md Section 11 -- sengaja TIDAK diberi konstanta limit.

//+------------------------------------------------------------------------+
//| SECTION 2 - APPLICATION LIFECYCLE TIMING (PERFORMANCE_SPEC.md Sec. 4)  |
//+------------------------------------------------------------------------+
// Satuan seluruh konstanta di section ini adalah MILLISECOND (ms), selaras
// dengan satuan asli PERFORMANCE_SPEC.md agar tidak perlu konversi ulang
// di titik pemakaian (Boot Loader Task 112, Shutdown Manager Task 113,
// Plugin Manager Task 211, Performance Monitor Task 214).

#define TA_TARGET_STARTUP_MS           2000  // Application Startup (< 2 Detik).
#define TA_TARGET_WORKSPACE_LOAD_MS    500   // Workspace Load.
#define TA_TARGET_GUI_INIT_MS          300   // GUI Initialization.
#define TA_TARGET_PLUGIN_INIT_MS       100   // Plugin Initialize, per-Plugin (async, di luar window Startup).
#define TA_TARGET_SHUTDOWN_MS          2000  // Shutdown (< 2 Detik).

//+------------------------------------------------------------------------+
//| SECTION 3 - ONTICK / ONTIMER PERFORMANCE (PERFORMANCE_SPEC.md Sec. 5)  |
//+------------------------------------------------------------------------+
// OnTick adalah jalur paling kritis (Section 5): Average dan Maximum di
// bawah dipakai Performance Monitor (Task 214) untuk mendeteksi pelanggaran
// PF-Violation (PERFORMANCE_SPEC.md Section "PELANGGARAN PERFORMA").
// Satuan MILLISECOND (ms), presisi pecahan (Average < 1 ms) sehingga
// bertipe double, bukan int seperti Section 2.

#define TA_TARGET_ONTICK_AVERAGE_MS    0.5   // OnTick Average (< 0.5 ms).
#define TA_TARGET_ONTICK_MAXIMUM_MS    2.0   // OnTick Maximum (< 2 ms).

//+------------------------------------------------------------------------+
//| SECTION 4 - RENDER PERFORMANCE (PERFORMANCE_SPEC.md Section 7)         |
//+------------------------------------------------------------------------+

#define TA_TARGET_RENDER_FPS           60    // GUI Target (60 FPS).

#endif // TA_GLOBALCONSTANT_MQH
