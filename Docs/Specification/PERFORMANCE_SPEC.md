# ==============================================================================
# TradeAssistant Framework Specification
# ==============================================================================
#
# Document : PERFORMANCE_SPEC.md
# Project  : TradeAssistant Framework
# Version  : 1.2 (RECONCILED, ARCHITECTURE LOCK)
# Status   : ARCHITECTURE LOCK
#
# Depends On :
#     FRAMEWORK_SPEC.md           (ARCHITECTURE LOCK - authoritative for Layer, Section 10 pointer)
#     EVENT_SYSTEM_SPEC.md        (ARCHITECTURE LOCK - authoritative for Event Bus mechanism)
#     SERVICE_CONTAINER_SPEC.md   (ARCHITECTURE LOCK - authoritative for Diagnostics Service, Startup/Shutdown Order)
#     STATE_MACHINE_SPEC.md       (ARCHITECTURE LOCK - authoritative for LOADING_PLUGINS/Startup sequencing)
#     GUI_FRAMEWORK_SPEC.md       (ARCHITECTURE LOCK - authoritative for Widget Lookup index)
#     DRAW_ENGINE_SPEC.md         (ARCHITECTURE LOCK - authoritative for Object/Layer Lookup index)
#     OBJECT_REGISTRY_SPEC.md     (ARCHITECTURE LOCK - authoritative for Object Limit target)
#     WORKSPACE_SPEC.md           (ARCHITECTURE LOCK - authoritative for Workspace Load/Save)
#     PLUGIN_SDK_SPEC.md          (ARCHITECTURE LOCK - authoritative for Plugin Lifecycle)
#     ERROR_HANDLING_SPEC.md      (ARCHITECTURE LOCK - authoritative for Error Code PERFORMANCE-XXX)
#     PROJECT_STRUCTURE_SPEC.md   (ARCHITECTURE LOCK - authoritative for Performance/Profiler/Diagnostics folder)
#     CODING_STANDARD.md          (ARCHITECTURE LOCK - authoritative for Naming Convention)
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.0 -> v1.1) -- Sesi 13, audit penuh (Temuan PF1-PF7)
# ------------------------------------------------------------------------------
# Metodologi: verifikasi silang penuh ke seluruh dokumen terkait (bukan
# hanya 9 Depends On v1.0), sesuai pelajaran eksplisit Sesi 7->12.
#
# PF1 [KRITIS] Section 11 (OBJECT LIMIT, Drawing Object 10.000+) sudah
# selaras standar Framework (OBJECT_REGISTRY_SPEC.md Section 20, D8), TAPI
# verifikasi silang menemukan DRAW_ENGINE_SPEC.md (LOCK sejak Sesi 9) masih
# memakai "5000+" di Section 17 & 22 -- bug laten yang lolos audit T28-T41.
# Diperbaiki: DRAW_ENGINE_SPEC.md v1.4, Section 17 & 22 dikoreksi ke
# 10.000+.
#
# PF2 [KRITIS] FRAMEWORK_SPEC.md Section 10 (PERFORMANCE RULES, LOCK, 6
# aturan) duplikat persis dengan Section 3 & 18 dokumen ini tanpa Source
# of Truth (pola sama T22). Diperbaiki: FRAMEWORK_SPEC.md v1.3, Section 10
# di-trim jadi ringkasan + pointer eksplisit ke dokumen ini sebagai Source
# of Truth detail.
#
# PF3 [KRITIS, kontradiksi internal] Section 4 menetapkan Application
# Startup < 2 Detik total, tapi Section 6 & 11 menetapkan Plugin
# Initialize < 100ms/Plugin dengan target 100+ Plugin -- kontradiksi
# matematis (worst case 10 detik) jika seluruh Plugin di-Initialize penuh
# saat Startup. Diperbaiki: Section 4 & 6 ditulis ulang, memisahkan tahap
# Register (ringan, bagian window Startup) dari Initialize (berat, Async/
# On-Demand SETELAH Application Ready). Selaras STATE_MACHINE_SPEC.md
# v1.2 Section 5 (LOADING_PLUGINS, sudah mengantisipasi ini sejak Sesi 3)
# dan PLUGIN_SDK_SPEC.md v1.2 Section 6.
#
# PF4 [SEDANG] Section 17 (DIAGNOSTICS METRICS) & Section 19 (PROFILING)
# menjelaskan tanggung jawab Diagnostics Service (IDiagnostics/CDiagnostics,
# SERVICE_CONTAINER_SPEC.md Section 6/13/16) tanpa pernah menyebut Service
# ini. Diperbaiki: Section baru 20 (SERVICE IDENTITY & OWNERSHIP)
# ditambahkan.
#
# PF5 [SEDANG] ERROR_HANDLING_SPEC.md Section 4 sudah mereservasi kategori
# "Performance Error" sejak v1.0, tidak pernah dipetakan ke Error Code.
# Diperbaiki: ERROR_HANDLING_SPEC.md ditambahkan ke Depends On + contoh
# PERFORMANCE-001 (v1.2); Section baru 21 (ERROR HANDLING) ditambahkan di
# dokumen ini, memetakan Rule 1-8 (Section 18) ke format PERFORMANCE-NNN.
#
# PF6 [RENDAH] PROJECT_STRUCTURE_SPEC.md sudah punya folder Performance/,
# Profiler/, Diagnostics/ tapi tidak pernah dipetakan dari dokumen ini.
# Diperbaiki: Section baru 22 (PROJECT STRUCTURE MAPPING) ditambahkan.
#
# PF7 [RENDAH, cross-cutting, TIDAK diperbaiki sesi ini] "Developer Mode"
# dipakai di 9 dokumen (6 di antaranya LOCK) tanpa pernah didefinisikan
# resmi di manapun. Di luar scope audit dokumen ini -- dicatat sebagai
# Item Terbuka baru O9 di PROGRESS_LEDGER.md, bukan diperbaiki sekarang.
#
# Keputusan User, Sesi 13.
# ==============================================================================
# RECONCILIATION NOTE (v1.1 -> v1.2) -- Sesi 17, menutup Temuan 5 (audit
# lintas-dokumen Logging vs OnTick)
# ------------------------------------------------------------------------------
# LOGGING_SPEC.md Section 18 ("Log System tidak boleh menghambat OnTick")
# berupa anjuran umum tanpa larangan keras eksplisit dan tanpa cross-
# reference balik ke dokumen ini. Diperbaiki: Section 5 dokumen ini
# ditambah kalimat eksplisit "Logging di dalam OnTick/OnTimer WAJIB
# mengikuti LOGGING_SPEC.md Section 18" dan "Synchronous File I/O dari
# OnTick/OnTimer DILARANG tanpa pengecualian", cross-reference dua arah ke
# LOGGING_SPEC.md.
#
# CATATAN RETROAKTIF (ditambahkan Sesi 18): entri changelog ini ditulis
# ulang Sesi 18 karena Sesi 17 menaikkan header ke v1.2 TANPA menambahkan
# blok RECONCILIATION NOTE ini -- gap ditemukan pada audit full-sweep Sesi
# 18 (Temuan 6, PROGRESS_LEDGER.md).
#
# Keputusan User, Sesi 17 (dicatat ulang Sesi 18).
# ==============================================================================

# 1. PURPOSE

Performance Specification mendefinisikan standar performa minimum yang harus
dipenuhi oleh seluruh TradeAssistant Framework.

Seluruh module wajib dirancang dengan pendekatan Performance First.

Framework tidak boleh mengalami penurunan performa walaupun jumlah Module,
Object, maupun Plugin bertambah.


==============================================================================
2. OBJECTIVES
==============================================================================

Framework harus memenuhi target berikut.

• High Performance

• Low Latency

• Stable FPS

• Low Memory Usage

• Fast Startup

• Fast Shutdown

• Incremental Processing

• Predictable Execution

• Scalability

• Efficient Resource Usage


==============================================================================
3. PERFORMANCE PHILOSOPHY
==============================================================================

Framework mengikuti prinsip berikut.

Calculate Once

Cache When Safe

Update Incrementally

Render Only Dirty Objects

Avoid Full Scan

Avoid Full Redraw

Avoid Duplicate Calculation

Avoid Memory Fragmentation

Avoid Blocking Process

Measure Everything


==============================================================================
4. PERFORMANCE TARGET
==============================================================================

Application Startup

< 2 Second

Catatan (PF3, Sesi 13): budget ini mencakup seluruh Startup Order resmi
SERVICE_CONTAINER_SPEC.md Section 13 (Configuration -> Logger ->
Diagnostics -> Event Bus -> Scheduler -> Object Registry -> Workspace ->
Theme -> Plugin Manager -> Application Ready) HANYA sampai tahap
registrasi/discovery ringan. Plugin Initialize per-Plugin (berat, lihat
Section 6) TIDAK termasuk dalam window ini -- lihat STATE_MACHINE_SPEC.md
Section 5 (LOADING_PLUGINS).

Workspace Load

< 500 ms

GUI Initialization

< 300 ms

Plugin Registration (Discover + Validate + Register, bagian Application
Startup -- lihat Section 6 untuk pemisahan dari Initialize)

Termasuk dalam window Application Startup, tidak ada budget terpisah
(operasi ringan: baca Manifest, cek Dependency/Version)

Plugin Initialize (Async/On-Demand, dijalankan SETELAH Application
Ready -- lihat Section 6, catatan Startup Budget PF3, dan STATE_
MACHINE_SPEC.md Section 5 LOADING_PLUGINS)

< 100 ms / Plugin (di luar window Application Startup < 2 Detik di atas,
tidak diakumulasikan terhadapnya)

Shutdown

< 2 Second


==============================================================================
5. ONTICK PERFORMANCE
==============================================================================

OnTick merupakan jalur paling kritis.

Target.

Average

< 0.5 ms

Maximum

< 2 ms

Heavy Calculation

Tidak diperbolehkan.

OnTick hanya boleh.

Read Market

Publish Event

Schedule Task

Update Cache

Trigger Signal


Logging di dalam OnTick/OnTimer WAJIB mengikuti LOGGING_SPEC.md Section

18 (Log Performance) -- Log Write hanya boleh enqueue ke Async Queue,

Synchronous File I/O dari OnTick/OnTimer DILARANG tanpa pengecualian.


==============================================================================
6. ONTIMER PERFORMANCE
==============================================================================

OnTimer digunakan untuk.

Background Task

Cleanup

Statistics

Diagnostics

Auto Save

Animation

Refresh Queue

Task dibagi menjadi.

High Frequency

Medium Frequency

Low Frequency

Background


Catatan Plugin Initialize (PF3, Sesi 13): Initialize per-Plugin (berat,
< 100ms/Plugin, Section 4) dijalankan sebagai Task Background/Low
Priority (lihat Section 10, TASK SCHEDULER) SETELAH Application Ready,
BUKAN bagian OnTimer periodik biasa -- dipicu satu kali per Plugin saat
Plugin Manager memprosesnya secara incremental (satu atau beberapa
Plugin per siklus OnTimer, tidak seluruhnya sekaligus dalam satu frame).
Ini yang membuat window Application Startup < 2 Detik (Section 4) tidak
bergantung pada jumlah Plugin terinstall. Plugin yang belum selesai
Initialize tetap dalam status Loading (PLUGIN_SDK_SPEC.md Section 6,
Plugin Lifecycle) dan tidak menghalangi Plugin lain maupun Framework
mencapai RUNNING.


==============================================================================
7. RENDER PERFORMANCE
==============================================================================

GUI Target

60 FPS

Drawing Refresh

Dirty Object Only

Batch Rendering

Enabled

Viewport Culling

Enabled

Layer Rendering

Enabled

Incremental Rendering

Enabled

No Full Redraw

Default


==============================================================================
8. MEMORY MANAGEMENT
==============================================================================

Framework harus.

Reuse Object

Reuse Buffer

Reuse Array

Avoid Dynamic Allocation

Release Unused Memory

Validate Reference

Prevent Memory Leak

Object Pool

Recommended


==============================================================================
9. CACHE STRATEGY
==============================================================================

Cache diperbolehkan untuk.

Indicator Result

Trend Result

Structure Result

Liquidity Result

FVG Result

Order Block

Chart Geometry

Font

Theme

Layout

Workspace


Cache harus memiliki mekanisme invalidasi.


==============================================================================
10. TASK SCHEDULER
==============================================================================

Task dibagi menjadi.

Realtime

High Priority

Normal

Low Priority

Background

Task Scheduler menentukan kapan Task dijalankan.

Task berat tidak boleh berjalan di OnTick.


==============================================================================
11. OBJECT LIMIT
==============================================================================

Target minimum.

Drawing Object

10.000+

GUI Widget

1.000+

Dashboard Control

500+

Plugin

100+

Workspace

Unlimited

Signal

10.000+

History Record

Unlimited


Framework tetap harus stabil.

Catatan (PF1, Sesi 13): angka Drawing Object 10.000+ adalah standar
resmi Framework sejak Sesi 4 (OBJECT_REGISTRY_SPEC.md Section 20,
Keputusan D8/D9 PROGRESS_LEDGER.md). Audit dokumen ini menemukan
DRAW_ENGINE_SPEC.md v1.3 masih memakai angka lama 5000+ yang tidak
pernah disinkronkan -- diperbaiki di DRAW_ENGINE_SPEC.md v1.4 Section
17 & 22 pada sesi yang sama.


==============================================================================
12. CPU USAGE
==============================================================================

Framework harus.

Minimize CPU Usage

Avoid Busy Waiting

Avoid Infinite Loop

Avoid Duplicate Update

Sleep When Idle (Jika memungkinkan)

Measure CPU Usage

Detect Slow Module


==============================================================================
13. EVENT PERFORMANCE
==============================================================================

Publish Event

O(1)

Subscribe Lookup

O(1)

Dispatch

Incremental

Queue

FIFO

Duplicate Detection

Supported


Event tidak boleh menjadi Bottleneck.


==============================================================================
14. DRAWING PERFORMANCE
==============================================================================

Object Lookup

O(1)

Layer Lookup

O(1)

Dirty Check

O(1)

Batch Update

Supported

Visibility Check

Supported

Object Pool

Recommended


==============================================================================
15. GUI PERFORMANCE
==============================================================================

Widget Lookup

O(1)

Layout Update

Incremental

Theme Change

Incremental

Animation

Time Based

Focus Update

O(1)

No Full Layout Rebuild


==============================================================================
16. STORAGE PERFORMANCE
==============================================================================

Configuration Save

Incremental

Workspace Save

Incremental

Auto Save

Background

Plugin Save

Independent

Recovery

Fast Load


==============================================================================
17. DIAGNOSTICS METRICS
==============================================================================

Framework wajib mengukur.

FPS

Frame Time

CPU Usage

Memory Usage

Object Count

Widget Count

Plugin Count

Signal Count

Event Count

Queue Size

Cache Hit

Cache Miss

Average Tick Time

Maximum Tick Time

Average Render Time

Maximum Render Time


==============================================================================
18. PERFORMANCE RULES
==============================================================================

Rule 1

Tidak boleh melakukan Full History Scan setiap Tick.

--------------------------------------------------

Rule 2

Tidak boleh membuat Object baru jika dapat digunakan ulang.

--------------------------------------------------

Rule 3

Tidak boleh melakukan Full Redraw tanpa alasan.

--------------------------------------------------

Rule 4

Tidak boleh melakukan Dynamic Allocation berulang.

--------------------------------------------------

Rule 5

Tidak boleh menjalankan proses berat pada GUI Thread.

--------------------------------------------------

Rule 6

Tidak boleh menjalankan lebih dari satu perhitungan yang identik.

--------------------------------------------------

Rule 7

Semua Module wajib mendukung Profiling.

--------------------------------------------------

Rule 8

Semua Module wajib memiliki batas waktu eksekusi.


==============================================================================
19. PROFILING
==============================================================================

Developer Mode harus mampu menampilkan.

Application Startup Time

Current FPS

Tick Time

Render Time

GUI Time

Drawing Time

Event Dispatch Time

Plugin Execution Time

Signal Calculation Time

Trade Execution Time

Workspace Save Time

CPU Usage

Memory Usage


Semua metrik diperbarui secara realtime.


==============================================================================
20. SERVICE IDENTITY & OWNERSHIP
==============================================================================

(Ditambahkan Sesi 13, PF4)

Dokumen ini adalah standar TARGET/POLICY, bukan pemilik implementasi.
Pengumpulan, agregasi, dan eksposisi metrik pada Section 17 (DIAGNOSTICS
METRICS) dan Section 19 (PROFILING) adalah tanggung jawab Diagnostics
Service resmi:

Interface

IDiagnostics (SERVICE_CONTAINER_SPEC.md Section 16)

Implementation

CDiagnostics

Kategori

Core Service (SERVICE_CONTAINER_SPEC.md Section 6, wajib)

Startup Order

Posisi ke-3 (Configuration -> Logger -> Diagnostics -> ...,
SERVICE_CONTAINER_SPEC.md Section 13)

Shutdown Order

Diagnostics Save, sebelum Logger Flush (SERVICE_CONTAINER_SPEC.md
Section 14)

Folder

02_Services/Diagnostics/ (lihat Section 22 di bawah)


Developer Mode (Section 19, PROFILING) mengonsumsi data dari Diagnostics
Service, tidak mengumpulkan data sendiri secara terpisah. Modul lain
(GUI, Drawing, Plugin, dst.) TIDAK BOLEH mengekspos metrik performa
sendiri di luar Diagnostics Service -- mencegah duplikasi sumber data
(selaras prinsip Zero Duplicate Code Blueprint).

Relasi dengan FRAMEWORK_SPEC.md: dokumen ini adalah Source of Truth
DETAIL untuk seluruh target dan aturan performa Framework. FRAMEWORK_
SPEC.md Section 10 (v1.3, PF2) hanya memuat ringkasan prinsip dan
mereferensikan balik ke dokumen ini.


==============================================================================
21. ERROR HANDLING
==============================================================================

(Ditambahkan Sesi 13, PF5)

Kategori Error resmi: Performance Error (ERROR_HANDLING_SPEC.md Section
4, format kode PERFORMANCE-NNN, contoh PERFORMANCE-001 lihat Section 8
dokumen tersebut).

Pemetaan pelanggaran Section 18 (PERFORMANCE RULES) dan target Section
4-16 ke Error:

Rule 1-6, 8 dilanggar (Full History Scan, Object baru redundan, Full
Redraw tanpa alasan, Dynamic Allocation berulang, proses berat di GUI
Thread, perhitungan identik berulang, tanpa batas waktu eksekusi)

WARNING (Severity, ERROR_HANDLING_SPEC.md Section 5) -- Framework tetap
berjalan, dicatat Logger dan Diagnostics Service untuk ditinjau

Target angka terlampaui berulang (mis. Tick Time > Maximum, FPS di
bawah target berkelanjutan)

WARNING -> ERROR jika berkelanjutan (Section 6, ERROR_HANDLING_SPEC.md,
melalui Recovery Strategy: Fallback ke mode Reduced Quality/Skip Frame)

Module tidak mendukung Profiling (Rule 7 dilanggar)

Terdeteksi saat Validation (ERROR_HANDLING_SPEC.md Section 9), Error
non-fatal, mencegah Module dinyatakan Production Ready (Section 24 di
bawah)

Plugin Initialize melebihi 100ms (Section 4 & 6) secara konsisten

Dicatat via EVT_PLUGIN_ERROR (PLUGIN_SDK_SPEC.md Section 12), Error Code
PLUGIN-XXX (bukan PERFORMANCE-XXX -- kepemilikan tetap di kategori
Plugin, Performance Spec hanya mendefinisikan ambang batasnya)


==============================================================================
22. PROJECT STRUCTURE MAPPING
==============================================================================

(Ditambahkan Sesi 13, PF6)

Pemetaan ke folder fisik resmi (PROJECT_STRUCTURE_SPEC.md):

Diagnostics Service (implementasi IDiagnostics/CDiagnostics)

02_Services/Diagnostics/

Profiler / Developer Mode Panel (konsumsi data Diagnostics Service,
tampilan GUI)

04_GUI/Profiler/ (in-terminal Profiler Panel)

Performance Log (Section 12, LOGGING_SPEC.md)

Logs/Performance/ (LOGGING_SPEC.md Section 12/18) dan Configuration/
Performance/ (PROJECT_STRUCTURE_SPEC.md, bila ada preset threshold
tersimpan)

Dokumen ini sendiri (spesifikasi/kebijakan, bukan kode)

Tidak memiliki folder implementasi -- murni dokumen standar yang
diimplementasikan lintas seluruh folder Framework.


==============================================================================
23. FUTURE EXTENSION
==============================================================================

Multi Core Scheduler

SIMD Optimization

GPU Rendering

Parallel Task Queue

Smart Cache

Adaptive Refresh Rate

Predictive Rendering

Memory Compression

Performance Analyzer

Automatic Bottleneck Detection


Seluruh Extension harus tetap mengikuti standar Performance Framework.


==============================================================================
24. DOCUMENT STATUS
==============================================================================

Version

1.1 (RECONCILED)

Status

ARCHITECTURE LOCK


Performance Specification merupakan standar minimum performa
TradeAssistant Framework.

Seluruh Module, Engine, Plugin, GUI Framework,
Drawing Engine, Dashboard, maupun Service wajib memenuhi
spesifikasi performa ini sebelum dinyatakan Production Ready.

v1.1 (Sesi 13) menaikkan status DRAFT -> ARCHITECTURE LOCK setelah audit
penuh (temuan PF1-PF7, lihat RECONCILIATION NOTE di header dan
PROGRESS_LEDGER.md Section 2). Perubahan lebih lanjut terhadap dokumen
ini wajib melalui Architecture Review.