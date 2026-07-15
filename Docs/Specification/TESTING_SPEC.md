# ==============================================================================
# TradeAssistant Framework Specification
# ==============================================================================
#
# Document : TESTING_SPEC.md
# Project  : TradeAssistant Framework
# Version  : 1.3 (RECONCILED, ARCHITECTURE LOCK)
# Status   : ARCHITECTURE LOCK
#
# Depends On :
#     FRAMEWORK_SPEC.md           (ARCHITECTURE LOCK - authoritative for Layer Definitions)
#     EVENT_SYSTEM_SPEC.md        (ARCHITECTURE LOCK)
#     SERVICE_CONTAINER_SPEC.md   (ARCHITECTURE LOCK)
#     STATE_MACHINE_SPEC.md       (ARCHITECTURE LOCK)
#     GUI_FRAMEWORK_SPEC.md       (ARCHITECTURE LOCK)
#     DRAW_ENGINE_SPEC.md         (ARCHITECTURE LOCK)
#     OBJECT_REGISTRY_SPEC.md     (ARCHITECTURE LOCK)
#     WORKSPACE_SPEC.md           (ARCHITECTURE LOCK)
#     PLUGIN_SDK_SPEC.md          (ARCHITECTURE LOCK)
#     PERFORMANCE_SPEC.md         (ARCHITECTURE LOCK)
#     CODING_STANDARD.md          (ARCHITECTURE LOCK - authoritative for Testing Rules, Section 19)
#     PROJECT_STRUCTURE_SPEC.md   (ARCHITECTURE LOCK - authoritative for Tests/ folder mapping, Section 20)
#     DATA_CONTRACT_SPEC.md       (ARCHITECTURE LOCK - authoritative for Contract diuji Validation Test)
#     CONFIGURATION_SPEC.md       (ARCHITECTURE LOCK - authoritative for Configuration diuji Validation Test)
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.0 -> v1.1) -- Sesi 14, audit penuh (Temuan TS1-TS3)
# ------------------------------------------------------------------------------
# Metodologi: verifikasi silang penuh ke seluruh dokumen terkait (bukan hanya
# 11 Depends On v1.0), sesuai pelajaran Sesi 7->13.
#
# TS1 [KRITIS] Section 17 berjudul "DOMAIN TEST" tapi isinya mencampur item
# Layer Domain (Trend/BOS/CHOCH/Liquidity/Order Block/FVG/Signal Generation,
# FRAMEWORK_SPEC.md Section 5) dengan item Layer Trading (Risk Calculation,
# Trade Validation) -- dua Layer yang eksplisit dipisahkan FRAMEWORK_SPEC.md.
# Selain itu, PROJECT_STRUCTURE_SPEC.md Section 20 (TESTS) hanya punya 11
# folder, tidak cukup untuk memetakan 14 Test Level/Type resmi dokumen ini
# (Component, System, Failure, Recovery, Security, Domain tidak punya folder).
# Diperbaiki: Section 17 diganti judul jadi "DOMAIN & TRADING TEST" +
# pemisahan eksplisit per Layer. PROJECT_STRUCTURE_SPEC.md v1.5->v1.6,
# Section 20 dilengkapi 8 folder baru (lihat dokumen tersebut untuk detail).
#
# TS2 [SEDANG, TIDAK diperbaiki sesi ini] Section 20 (TEST COVERAGE) hanya
# mencantumkan target untuk sebagian Layer (Business Logic/Domain, Core
# Service, Event System, Trade Engine/Trading, Drawing Engine, Workspace,
# Plugin SDK, GUI, Utility) -- 5 dari 13 Layer resmi FRAMEWORK_SPEC.md
# Section 5 (Foundation, Application, Chart, Market, Dashboard, AI) tidak
# punya target Coverage sama sekali. Menetapkan angka Coverage adalah
# keputusan kebijakan baru (bukan koreksi nilai yang sudah ada), bukan
# koreksi terhadap standar resmi yang sudah ditetapkan -- di luar wewenang
# audit ini untuk diputuskan sepihak. Dicatat sebagai Item Terbuka baru O10
# di PROGRESS_LEDGER.md, TIDAK diperbaiki sekarang, perlu keputusan User.
#
# TS3 [KRITIS] CODING_STANDARD.md Section 19 (ARCHITECTURE LOCK) mewajibkan
# setiap Module memiliki 5 jenis Test: Unit Test, Integration Test,
# Validation Test, Regression Test, Smoke Test (Minimal). Dokumen ini
# (Source of Truth Testing) sebelumnya hanya mendefinisikan 3 dari 5 (Unit,
# Integration, Regression) -- Validation Test dan Smoke Test tidak pernah
# didefinisikan di manapun, walau juga dirujuk MODULE_IMPLEMENTATION_
# CHECKLIST.md. Diperbaiki: Section baru 22 (SMOKE TEST) dan 23 (VALIDATION
# TEST) ditambahkan (FUTURE EXTENSION -> 25, DOCUMENT STATUS -> 26).
# Section 4 (TEST LEVELS) pipeline diperbarui memasukkan keduanya pada
# posisi yang benar secara berurutan.
#
# Keputusan User, Sesi 14.
# ==============================================================================
# RECONCILIATION NOTE (v1.1 -> v1.2) -- Sesi 15, Penutupan Item Terbuka O10
# ------------------------------------------------------------------------------
# O10: Draf awal menambahkan target coverage nominal untuk 5 layer yang
# sebelumnya absen, plus rename "Trade Engine" -> "Trading Layer". Draf ini
# KEMUDIAN ditemukan cacat pada audit independen Sesi 16 (lihat catatan
# v1.2 -> v1.3 di bawah) -- dipertahankan di riwayat ini apa adanya untuk
# jejak audit, TIDAK lagi berlaku sebagai isi dokumen.
#
# Keputusan User, Sesi 15.
# ==============================================================================
# RECONCILIATION NOTE (v1.2 -> v1.3) -- Sesi 16, Audit Independen atas Sesi 15
# ------------------------------------------------------------------------------
# Audit independen Section 20 (bukan hanya membaca catatan Sesi 15 itu
# sendiri) menemukan 3 cacat:
#
#   F8. [ENTRY GANDA] Tabel hasil Sesi 15 memuat 14 baris untuk 13 Layer
#       resmi -- "Foundation Layer" (85%) dan "Utility & Tools" (90%) hadir
#       sebagai entry terpisah, padahal FRAMEWORK_SPEC.md Section 5
#       mendefinisikan Foundation sebagai "utility dasar, type, constant,
#       error primitive, dan Platform API" -- tumpang tindih tanpa
#       disambiguasi. Diperbaiki: baris "Utility & Tools" dihapus, seluruh
#       cakupannya dilebur ke satu baris "Foundation Layer".
#
#   F9. [STRUKTUR HILANG] "Event System" dan "Workspace" pada draf Sesi 15
#       dilebur diam-diam ke baris "Services Layer" walau keduanya adalah
#       Service dengan dokumen ARCHITECTURE LOCK tersendiri (EVENT_SYSTEM_
#       SPEC.md, WORKSPACE_SPEC.md) yang layak target Coverage eksplisit
#       sendiri, terpisah dari granularitas Layer. Diperbaiki: Section baru
#       21 (SERVICE COVERAGE) ditambahkan, Section 21-26 lama digeser ke
#       22-27.
#
#   F10. [ANGKA DIFINALKAN] Angka Coverage 5 Layer yang sebelumnya absen
#        (Foundation, Application, Chart, Market, Dashboard) serta AI
#        difinalkan menggunakan aturan tingkatan eksplisit (bukan angka ad
#        hoc): 100% untuk Layer yang menyentuh State/Uang/API MT5 langsung
#        (Core, Services, Application, Drawing, Chart, Market, Domain,
#        Trading, Plugins), 95% untuk Layer presentation murni tanpa
#        logika trading (GUI, Dashboard), 90% untuk Layer utility/advisory
#        yang secara inheren sulit di-cover penuh (Foundation, AI). Aturan
#        tingkatan ini dicatat eksplisit di pembuka Section 20 agar target
#        Layer baru di masa depan (mis. saat Layer ke-14 ditambahkan)
#        mengikuti aturan yang sama, bukan angka baru yang ad hoc.
#
# Keputusan User, Sesi 16.
# ==============================================================================

# 1. PURPOSE

Testing Specification mendefinisikan standar pengujian resmi untuk
seluruh TradeAssistant Framework.

Seluruh Module wajib diuji sebelum dinyatakan siap digunakan.

Tidak ada Module yang boleh masuk Production tanpa proses Testing.


==============================================================================
2. OBJECTIVES
==============================================================================

Testing harus memenuhi tujuan berikut.

• Reliability

• Stability

• Predictability

• Regression Protection

• Performance Validation

• Integration Validation

• Safety

• Repeatability

• Automation Ready

• Production Quality


==============================================================================
3. TESTING PHILOSOPHY
==============================================================================

Framework menggunakan prinsip.

Test Early

Test Often

Automate When Possible

Repeatable Test

Independent Test

Deterministic Result

Small Test

Fast Test

Continuous Validation


==============================================================================
4. TEST LEVELS
==============================================================================

Framework menggunakan beberapa level Testing.

Smoke Test

↓

Unit Test

↓

Component Test

↓

Validation Test

↓

Integration Test

↓

System Test

↓

Performance Test

↓

Stress Test

↓

Regression Test

↓

Acceptance Test

↓

Production Release


==============================================================================
5. UNIT TEST
==============================================================================

Setiap Class wajib memiliki Unit Test.

Contoh.

Trend Engine

Liquidity Engine

Order Block Engine

FVG Engine

Signal Engine

Trade Engine

Workspace Manager

Drawing Engine

Event Bus

Service Container

GUI Widget

Plugin Manager


Unit Test menguji satu Class saja.


==============================================================================
6. COMPONENT TEST
==============================================================================

Component Test menguji satu Module.

Contoh.

Trend Module

GUI Module

Drawing Module

Workspace Module

Plugin Module

Trade Module

Configuration Module

Scheduler Module


==============================================================================
7. INTEGRATION TEST
==============================================================================

Integration Test menguji komunikasi antar Module.

Contoh.

Trend

↓

Signal Engine

↓

Dashboard


Workspace

↓

GUI

↓

Drawing


Trade Engine

↓

Risk Engine

↓

Execution


==============================================================================
8. SYSTEM TEST
==============================================================================

System Test menguji seluruh Framework.

Scenario.

Startup

Workspace Load

GUI

Drawing

Signal

Trade

Plugin

Shutdown

Semua berjalan dalam satu siklus.


==============================================================================
9. REGRESSION TEST
==============================================================================

Regression Test memastikan perubahan baru
tidak merusak fitur lama.

Regression wajib dijalankan sebelum Release.


==============================================================================
10. PERFORMANCE TEST
==============================================================================

Performance Test mengukur.

Startup Time

Shutdown Time

Tick Time

GUI FPS

Render Time

Drawing Time

Signal Time

Trade Time

Memory Usage

CPU Usage

Plugin Load

Workspace Load


==============================================================================
11. STRESS TEST
==============================================================================

Stress Test dilakukan menggunakan.

10.000 Drawing Object

1.000 GUI Widget

100 Plugin

100 Workspace

100.000 Event

1.000 Signal

Multi Symbol

Multi Timeframe


Framework harus tetap stabil.


==============================================================================
12. FAILURE TEST
==============================================================================

Framework harus diuji terhadap.

Plugin Failure

Workspace Corruption

Configuration Missing

Invalid Event

Memory Leak

Invalid Object

Trade Failure

Chart Closed

Terminal Restart

Unexpected Shutdown


==============================================================================
13. RECOVERY TEST
==============================================================================

Recovery Test menguji.

Crash Recovery

Workspace Recovery

Auto Save Recovery

Plugin Recovery

Configuration Recovery

Restart Recovery


==============================================================================
14. SECURITY TEST
==============================================================================

Security Test menguji.

Invalid Configuration

Invalid Plugin

Invalid Version

Duplicate Object

Duplicate Service

Circular Dependency

Invalid State

Invalid Event


==============================================================================
15. GUI TEST
==============================================================================

GUI harus diuji.

Button

Checkbox

Textbox

Slider

Dropdown

Table

Tree

Dock

Resize

Move

Theme

Animation

Tooltip

Popup

Notification

Shortcut


==============================================================================
16. DRAWING TEST
==============================================================================

Drawing Engine diuji.

Create Object

Delete Object

Update Object

Layer

Visibility

Animation

Selection

Group

Performance

Registry


==============================================================================
17. DOMAIN & TRADING TEST
==============================================================================

Domain Engine diuji (Layer Domain).

Trend Detection

BOS Detection

CHOCH Detection

Liquidity Detection

Order Block

Fair Value Gap

Signal Generation

Trading Engine diuji (Layer Trading).

Risk Calculation

Trade Validation


==============================================================================
18. ACCEPTANCE CRITERIA
==============================================================================

Module dinyatakan LULUS apabila.

✓ Seluruh Unit Test berhasil.

✓ Seluruh Integration Test berhasil.

✓ Tidak ada Memory Leak.

✓ Tidak ada Crash.

✓ Performance memenuhi target.

✓ Coding Standard terpenuhi.

✓ Dokumentasi lengkap.

✓ Tidak ada Critical Bug.

✓ Tidak ada Regression.


==============================================================================
19. TEST REPORT
==============================================================================

Setiap Testing menghasilkan laporan.

Module Name

Version

Build Number

Tester

Test Date

Test Duration

Test Result

Failed Test

Passed Test

Coverage

Performance Result

Bug List

Recommendation


==============================================================================
20. TEST COVERAGE
==============================================================================

Target minimum cakupan kode (coverage) resmi framework per Layer, mengacu
1:1 ke 13 Layer resmi FRAMEWORK_SPEC.md Section 5 (nama Layer harus sama
persis -- tidak boleh dipakai istilah informal seperti "Trade Engine" atau
"Utility").

Aturan Tingkatan (dipakai untuk menetapkan angka di bawah, dan wajib
dipakai kembali bila di masa depan ada Layer baru ditambahkan):

- 100% : Layer yang menyentuh State Aplikasi, transaksi/uang, atau
  memanggil MT5 API secara langsung (risiko Critical Bug = risiko
  finansial atau korupsi State).
- 95%  : Layer presentation murni yang tidak mengandung logika trading.
- 90%  : Layer utility/advisory yang secara inheren sulit di-cover penuh
  (mis. bergantung pada Platform API eksternal atau parsing heuristik).

Foundation Layer
90% (utility dasar, type, constant, error primitive, Platform API --
     sebagian bergantung pada mock MT5 API eksternal, sulit 100%)

Core Layer
100% (Kernel, Bootstrap, Lifecycle, Factory dasar Framework)

Services Layer
100% (Logger, Configuration, Event Bus, Diagnostics, Scheduler, Theme,
      Registry, Performance, Cache, Plugin Loader, Resource)

Application Layer
100% (satu-satunya Layer yang berhak mengubah State -- FRAMEWORK_SPEC.md
      Section 5, risiko Critical Bug tertinggi bila korupsi State)

GUI Layer
95%  (Window, Panel, Widget, Theme, Notification, Docking, Input --
      presentation murni, tidak mengandung logika trading)

Drawing Layer
100% (satu-satunya Layer yang boleh memanggil ObjectCreate()/ObjectDelete())

Chart Layer
100% (state chart, symbol/timeframe binding, sinkronisasi antar chart --
      kesalahan binding berdampak langsung ke data yang dipakai Domain/
      Trading)

Market Layer
100% (feed, tick, quote, symbol specification, jam perdagangan -- data
      yang salah berarti keputusan Domain/Trading yang salah)

Domain Layer
100% (Trend Engine, Structure Engine, Liquidity Engine, Order Block
      Engine, Fair Value Gap Engine, Session Engine, Signal Engine)

Trading Layer
100% (satu-satunya Layer yang boleh memanggil OrderSend()/PositionModify())

Dashboard Layer
95%  (menyajikan ringkasan Market/Trade/Risk/Signal via GUI -- presentation
      murni, tidak mengeksekusi logika trading sendiri)

AI Layer
90%  (Analyzer, Recommendation, Strategy Assistant berbasis AI -- bersifat
      advisory/rekomendasi, bukan eksekusi otonom, dan heuristik/parsing
      output AI secara inheren sulit di-cover penuh)

Plugins Layer
100% (SDK dan mekanisme akses Plugin itu sendiri wajib solid walau isi
      Plugin pihak ketiga bervariasi -- lihat PLUGIN_SDK_SPEC.md)


==============================================================================
21. SERVICE COVERAGE
==============================================================================

(Ditambahkan Sesi 16, menutup F9 -- target Coverage granular untuk Service
tertentu di dalam Layer Services yang memiliki dokumen ARCHITECTURE LOCK
tersendiri, terpisah dari target per-Layer di Section 20 agar tidak
mencampur granularitas Layer dengan granularitas Service)

Event System
100% (EVENT_SYSTEM_SPEC.md -- Event Bus adalah satu-satunya mekanisme
      komunikasi antar Module bisnis non-tetangga, wajib bebas cacat)

Workspace
100% (WORKSPACE_SPEC.md -- korupsi Workspace berarti kehilangan seluruh
      state kerja User)

Target di atas TIDAK menggantikan target "Services Layer" (100%) pada
Section 20 -- keduanya sama-sama 100% pada Layer ini, sehingga tidak ada
kontradiksi nilai, hanya perbedaan granularitas pelaporan Test Report
(Section 19).


==============================================================================
22. RELEASE GATE
==============================================================================

Framework tidak boleh Release apabila.

Ada Critical Bug.

Ada Memory Leak.

Ada Regression.

Ada Test gagal.

Coverage di bawah standar.

Performance tidak memenuhi target.


Semua syarat harus terpenuhi.


==============================================================================
23. SMOKE TEST
==============================================================================

Smoke Test memverifikasi Module dapat berjalan minimal sebelum Test Level
lain dijalankan. Dijalankan paling awal, sebelum Unit Test (Section 4).

Application Start

Service Ready

GUI Muncul

Workspace Termuat

Plugin Terdaftar

Smoke Test wajib Cepat dan Minimal -- bukan pengganti Unit/Integration Test.


==============================================================================
24. VALIDATION TEST
==============================================================================

Validation Test memverifikasi Input/Output dan skema resmi sesuai dokumen
Source of Truth masing-masing, sebelum Module dinyatakan valid.

Data Contract Validation (DATA_CONTRACT_SPEC.md)

Configuration Validation (CONFIGURATION_SPEC.md)

Plugin Manifest Validation (PLUGIN_SDK_SPEC.md)

Event Payload Validation (EVENT_SYSTEM_SPEC.md)

State Transition Validation (STATE_MACHINE_SPEC.md)


==============================================================================
25. AUTOMATION
==============================================================================

Framework harus siap mendukung.

Automatic Unit Test

Automatic Regression Test

Automatic Performance Test

Automatic Report

Automatic Coverage

Automatic Build Validation


==============================================================================
26. FUTURE EXTENSION
==============================================================================

Visual Test

Replay Test

AI Test Generator

Mutation Test

Load Test

Chaos Test

Distributed Test

Cloud Test

Continuous Integration

Continuous Delivery


Semua Extension tetap mengikuti Testing Framework.


==============================================================================
27. DOCUMENT STATUS
==============================================================================

Version

1.3 (RECONCILED, Sesi 16, Temuan F8-F10)

Status

ARCHITECTURE LOCK

Testing Specification merupakan standar resmi pengujian
TradeAssistant Framework.

Seluruh Module, Service, GUI, Drawing Engine,
Trade Engine, Plugin, Dashboard, maupun Framework Core
wajib memenuhi spesifikasi ini sebelum dinyatakan
Production Ready.
