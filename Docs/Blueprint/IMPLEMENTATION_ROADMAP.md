# ==============================================================================
# TradeAssistant Framework Specification
# ==============================================================================
#
# Document : IMPLEMENTATION_ROADMAP.md
# Project  : TradeAssistant Framework
# Version  : 1.8 (RECONCILED TOTAL, CLOSED VALID-001 s.d 006)
# Status   : MASTER IMPLEMENTATION PLAN
#
# Depends On :
#     MASTER_DEVELOPMENT_BLUEPRINT.md
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.3 -> v1.4) -- Sesi 26
# ------------------------------------------------------------------------------
# Task 213 diperbarui menjadi "Time & Timer Engine" internal Scheduler.
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.4 -> v1.5) -- Sesi 27
# ------------------------------------------------------------------------------
# Pendefinisian 10 Task spec-debt (111-115, 205, 206, 210, 214, 215).
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.5 -> v1.6) -- Sesi 28
# ------------------------------------------------------------------------------
# Koreksi jumlah Task (177) dan Kanonisasi nama Phase 08 (Trading Engine).
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.6 -> v1.7) -- Sesi 28
# ------------------------------------------------------------------------------
# Restrukturisasi parsial PHASE 07 hasil temuan audit MAJOR awal.
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.7 -> v1.8) -- Sesi 29 (Audit VALID-001 s.d 006)
# ------------------------------------------------------------------------------
# Perbaikan sistemik pada urutan implementasi Domain Engine (PHASE 07):
# 1. Task 701 dioptimalkan sebagai Swing Provider (Single Source of Truth).
# 2. Pemisahan eksplisit antara Deteksi Fakta (702) dan Analisis Tren (704).
# 3. Penambahan Task 711 untuk implementasi SZoneContext (Abstraksi Zona).
# 4. Task 710 difokuskan pada Ownership dan Lifecycle zona terhadap Registry.
# 5. Task 717 didefinisikan sebagai Confluence Engine (Integrator Sinyal).
# 6. Task 720 menjamin enkapsulasi melalui I/O Contract Validation.
#
# Seluruh 177 Task kini memiliki rujukan arsitektur yang sinkron dan tuntas.
#
# Keputusan User, Sesi 29.
# ==============================================================================

# 1. PURPOSE

Dokumen ini merupakan panduan implementasi resmi TradeAssistant Framework.
Menjelaskan urutan pengodean secara rinci untuk 177 Task guna menjamin
pengembangan berlangsung sistematis, terukur, dan bebas dari hutang teknis.

Seluruh pekerjaan implementasi wajib mengikuti urutan dokumen ini.


==============================================================================
2. IMPLEMENTATION PRINCIPLES
==============================================================================

Seluruh implementasi mengikuti prinsip:
Design First -> Specification -> Interface -> Implementation -> Test -> Lock.

Module yang sudah LOCK tidak boleh diubah kecuali ditemukan Critical Bug.


==============================================================================
3. IMPLEMENTATION STATUS
==============================================================================

Setiap Module memiliki Status:
TODO -> DESIGN -> IMPLEMENTING -> TEST -> REVIEW -> LOCKED -> PRODUCTION READY.

Tidak boleh melompati Status.


==============================================================================
4. PHASE 01 - FOUNDATION (101 - 115)
==============================================================================

101 Project Structure: Membuat struktur folder sesuai PROJECT_STRUCTURE_SPEC.
102 Namespace: Deklarasi Namespace resmi TA_ dan prefix C/I/S/ENUM.
103 Core Types: Implementasi Base Types, Common Struct, Global Enum.
104 Constants: Implementasi Global Constants (TA_*).
105 Utilities: Implementasi String, Math, Array Utility.
106 Error System: Implementasi Contract & Code Standard (ERROR_HANDLING_SPEC).
107 Logger: Implementasi Async Queue Logger (LOGGING_SPEC).
108 Configuration: Implementasi Schema & Loader (CONFIGURATION_SPEC).
109 Diagnostics: Implementasi Performance Monitoring (PERFORMANCE_SPEC).
110 Build Information: Implementasi Struct Build Metadata.
111 Version Manager: SVersionInfo & Compatibility Check.
112 Boot Loader: MT5 OnInit() Bootstrap & Startup Order.
113 Shutdown Manager: MT5 OnDeinit() & Shutdown Order.
114 Startup Validation: Pre-flight check terminal dan perizinan DLL.
115 Framework Entry Point: Pembuatan TA_Framework.mqh Central Include.


==============================================================================
5. PHASE 02 - INFRASTRUCTURE (201 - 215)
==============================================================================

201 Event Bus: Implementasi Dispatcher & Subscriber Registry (EVENT_SYSTEM_SPEC).
202 Service Container: Implementasi Resolver & Registry (SERVICE_CONTAINER_SPEC).
203 State Machine: Implementasi Transition Logic & Validator (STATE_MACHINE_SPEC).
204 Scheduler Core: Implementasi Job Queue & Task Priority Handler.
205 Memory Manager: Tracking alokasi pointer aktif dan deteksi leak.
206 Cache Manager: Implementasi Key-Value storage lokal dengan TTL.
207 Object Registry: Implementasi Object Indexing O(1) (OBJECT_REGISTRY_SPEC).
208 Workspace Manager: Implementasi Layout Serializer (WORKSPACE_SPEC).
209 Theme Manager: Style Token Registry (THEME_SYSTEM_SPEC).
210 Resource Manager: Abstraksi akses file resource (Icons/Images).
211 Plugin Manager: Implementasi Discovery & Manifest Validator (PLUGIN_SDK_SPEC).
212 Configuration Service: Registration of IConfiguration to Service Container.
213 Time & Timer Engine: Wall-clock integration (GMT/Local) into IScheduler.
214 Performance Monitor: Agregasi metrik performa untuk konsumsi Dashboard.
215 Metrics Collector: Function Timing & Statistics collection.


==============================================================================
6. PHASE 03 - GUI FRAMEWORK (301 - 315)
==============================================================================
Rujukan: GUI_FRAMEWORK_SPEC.md v1.3

301 GUI Core            | 302 Widget Base        | 303 Window Manager
304 Panel Manager       | 305 Layout Engine      | 306 Docking Engine
307 Tooltip Manager     | 308 Popup Manager      | 309 Notification Manager
310 Shortcut Manager    | 311 Input Manager      | 312 Focus Manager
313 Animation Manager   | 314 Property Inspector | 315 Widget Library


==============================================================================
7. PHASE 04 - DRAWING ENGINE (401 - 415)
==============================================================================
Rujukan: DRAW_ENGINE_SPEC.md v1.6

401 Drawing Core        | 402 Renderer           | 403 Primitive
404 Geometry            | 405 Layer Manager      | 406 Style Manager
407 Drawing Cache       | 408 Dirty Region       | 409 Smart Objects
410 Hit Test            | 411 Selection          | 412 Animation
413 Batch Update        | 414 Viewport           | 415 Draw Debugger


==============================================================================
8. PHASE 05 - CHART ENGINE (501 - 515)
==============================================================================

501 Chart Manager       | 502 Symbol Manager     | 503 Timeframe Manager
504 Candle Cache        | 505 Zoom Manager       | 506 Scroll Manager
507 Session Manager     | 508 Multi Chart        | 509 Multi Symbol
510 Coordinate Converter | 511 Price Scale       | 512 Time Scale
513 Chart Snapshot      | 514 Replay Support     | 515 Chart Diagnostics


==============================================================================
9. PHASE 06 - MARKET ENGINE (601 - 615)
==============================================================================

601 Tick Engine         | 602 Bar Engine         | 603 Price Engine
604 Spread Engine       | 605 Volume Engine      | 606 ATR Cache
607 Symbol Info         | 608 Indicator Cache    | 609 History Cache
610 Session Clock       | 611 Trading Session    | 612 Economic Calendar
613 Market Status       | 614 Data Validator     | 615 Market Replay Adapter


==============================================================================
10. PHASE 07 - DOMAIN ENGINE (701 - 720)
==============================================================================

----------------------------------------------------------------------
701 Swing Provider Service (SSOT)
----------------------------------------------------------------------
Task:
□ Implementasi ISwingProvider sebagai sumber data swing tunggal.
□ Seluruh engine Domain dilarang menghitung swing sendiri.

----------------------------------------------------------------------
702 Market Structure Engine (Fact)
----------------------------------------------------------------------
Task:
□ Deteksi BOS, CHOCH, HH, LL, LH, HL sebagai fakta harga.
□ Output: SStructureFact (Kontrak data mentah).

----------------------------------------------------------------------
703 Structure State Manager
----------------------------------------------------------------------
Task:
□ Pengelolaan persistensi dan status transisi struktur.
□ Sinkronisasi data struktur antar timeframe (jika ada).

----------------------------------------------------------------------
704 Trend Analyzer Engine (Interpretation)
----------------------------------------------------------------------
Task:
□ Interpretasi SStructureFact menjadi bias arah (STrendState).
□ Kalkulasi Strength (%) dan Confidence Score.

----------------------------------------------------------------------
705 Adaptive Trend Logic
----------------------------------------------------------------------
Task:
□ Implementasi logika tren dinamis (Macro vs Micro bias).

----------------------------------------------------------------------
706 Liquidity Engine
----------------------------------------------------------------------
Task:
□ Deteksi Liquidity Pools & Sweeps berdasarkan Swing Provider.
□ Output wajib dibungkus ke SZoneContext.

----------------------------------------------------------------------
707 Fair Value Gap Engine
----------------------------------------------------------------------
Task:
□ Deteksi Inbalance dan Gap Filling.
□ Pemetaan data ke SZoneContext.

----------------------------------------------------------------------
708 Order Block Engine
----------------------------------------------------------------------
Task:
□ Identifikasi zona origin dan akumulasi volume.
□ Pemetaan data ke SZoneContext.

----------------------------------------------------------------------
709 Support & Resistance Engine
----------------------------------------------------------------------
Task:
□ Deteksi zona reaksi harga dinamis.
□ Pemetaan data ke SZoneContext.

----------------------------------------------------------------------
710 Zone Lifecycle & Ownership Manager
----------------------------------------------------------------------
Task:
□ Manajemen mitigasi zona dan penghapusan objek di Registry.
□ Sinkronisasi status zona antara Domain dan Drawing Engine.

----------------------------------------------------------------------
711 Common Zone Abstraction Layer
----------------------------------------------------------------------
Task:
□ Implementasi mapper dari Engine Spesifik (OB/FVG/Liq) ke SZoneContext.
□ Standarisasi metadata zona untuk konsumsi Renderer.

----------------------------------------------------------------------
712 Breaker & Mitigation Block Logic
----------------------------------------------------------------------
Task:
□ Logika transisi zona OB menjadi Breaker/Mitigation.

----------------------------------------------------------------------
713 Premium & Discount Engine
----------------------------------------------------------------------
Task:
□ Kalkulasi range harga berdasarkan swing aktif.

----------------------------------------------------------------------
714 Session & Kill Zone Engine
----------------------------------------------------------------------
Task:
□ Filter operasional berdasarkan waktu sesi pasar.

----------------------------------------------------------------------
715 SMT & MSS Correlation Engine
----------------------------------------------------------------------
Task:
□ Analisis divergensi antar simbol berkorelasi.

----------------------------------------------------------------------
716 POI (Point of Interest) Aggregator
----------------------------------------------------------------------
Task:
□ Pengumpulan seluruh zona aktif untuk identifikasi titik temu.

----------------------------------------------------------------------
717 Confluence Engine
----------------------------------------------------------------------
Task:
□ Integrasi hasil seluruh engine (Structure + Zone + Trend).
□ Kalkulasi SConfluenceResult untuk instruksi final.

----------------------------------------------------------------------
718 Signal Engine
----------------------------------------------------------------------
Task:
□ Generasi sinyal teknis berdasarkan hasil Confluence.

----------------------------------------------------------------------
719 Alert & Notification Engine
----------------------------------------------------------------------
Task:
□ Distribusi notifikasi sinyal ke UI dan eksternal.

----------------------------------------------------------------------
720 Domain I/O Contract Validator
----------------------------------------------------------------------
Task:
□ Validasi enkapsulasi input/output antar engine domain.


==============================================================================
11. PHASE 08 - TRADING ENGINE (801 - 815)
==============================================================================

801 Position Manager    | 802 Order Manager      | 803 Execution Engine
804 Risk Manager        | 805 Money Management   | 806 Partial Close
807 Break Even          | 808 Trailing Stop      | 809 Multi TP
810 Pending Order       | 811 Trade Recovery     | 812 Trade Journal
813 Statistics          | 814 Trade Replay       | 815 Execution Validator


==============================================================================
12. PHASE 09 - DASHBOARD (901 - 915)
==============================================================================
Rujukan: GUI_LAYOUT_BLUEPRINT.md

901 Dashboard Core      | 902 Workspace Explorer | 903 Market Panel
904 Trade Panel         | 905 Signal Panel       | 906 Risk Panel
907 Object Explorer     | 908 Property Inspector | 909 Status Bar
910 Notification Center | 911 Mini Chart         | 912 Performance Panel
913 Debug Console       | 914 Strategy Panel     | 915 Settings Panel


==============================================================================
13. PHASE 10 - AI ASSISTANT (1001 - 1010)
==============================================================================

1001 Strategy Builder   | 1002 Prompt Engine     | 1003 Recommendation
1004 Rule Engine        | 1005 Market Analyzer   | 1006 Trade Review
1007 Optimization       | 1008 Report Generator  | 1009 Journal Analyzer
1010 Auto Configuration


==============================================================================
14. PHASE 11 - TESTING (1101 - 1112)
==============================================================================
Rujukan: TESTING_SPEC.md

1101 Unit Test          | 1102 Component Test    | 1103 Integration Test
1104 GUI Test           | 1105 Drawing Test      | 1106 Domain Test
1107 Trade Test         | 1108 Stress Test       | 1109 Replay Test
1110 Regression Test    | 1111 Acceptance Test   | 1112 Release Candidate


==============================================================================
15. PHASE 12 - OPTIMIZATION (1201 - 1210)
==============================================================================

1201 Memory Opt         | 1202 CPU Opt           | 1203 Cache Opt
1204 GUI Opt            | 1205 Drawing Opt       | 1206 Event Opt
1207 Trade Opt          | 1208 Startup Opt       | 1209 Workspace Opt
1210 Plugin Opt


==============================================================================
16. PHASE 13 - RELEASE (1301 - 1305)
==============================================================================

1301 Final Build        | 1302 Documentation Tag | 1303 Release Notes
1304 Package Install    | 1305 Distribution


==============================================================================
17. SUCCESS CRITERIA
==============================================================================

✓ Seluruh 13 Phase (177 Task) selesai diimplementasikan.
✓ Arsitektur mematuhi prinsip SSOT (Single Source of Truth).
✓ Performa OnTick stabil di bawah 0.5ms.
✓ Tidak ditemukan inkonsistensi data antar engine Domain.


==============================================================================
18. DOCUMENT STATUS
==============================================================================

Version : 1.8
Status  : MASTER IMPLEMENTATION PLAN
Reconciled against 177 Tasks and Major Finding VALID-001 s.d 006.