# ==============================================================================
# TradeAssistant Framework Specification
# ==============================================================================
#
# Document : FRAMEWORK_SPEC.md
# Project  : TradeAssistant Framework
# Version  : 1.4 (RECONCILED, ARCHITECTURE LOCK)
# Status   : ARCHITECTURE LOCK
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.0 -> v1.1)
# ------------------------------------------------------------------------------
# FRAMEWORK_SPEC.md adalah dokumen fondasi yang menjadi Depends On bagi
# hampir seluruh dokumen ARCHITECTURE LOCK lain (CODING_STANDARD, API_
# GUIDELINE, ERROR_HANDLING_SPEC, dst), namun sebelumnya masih berstatus
# DRAFT dan isinya sudah menyimpang dari dokumen turunannya sendiri. Audit
# menemukan 2 konflik yang diperbaiki di versi ini:
#
#   F1. Section 4 (HIGH LEVEL ARCHITECTURE) dan Section 6 (DEPENDENCY
#       RULES) sebelumnya memakai model 6-Layer (Presentation, Application,
#       Service, Domain, Infrastructure, Platform) yang sudah dinyatakan
#       "arsitektural terbalik" dan digantikan oleh CODING_STANDARD.md v1.1
#       Section 14 dengan model 12/13-Layer mengikuti urutan build Blueprint.
#       FRAMEWORK_SPEC.md sendiri belum pernah diperbarui mengikuti
#       penggantian tersebut. Diganti total mengikuti PROJECT_STRUCTURE_SPEC.md
#       Section 4 & 27 (13 Layer, termasuk Chart yang sebelumnya belum ada
#       di Layer manapun). Section 5 (LAYER DEFINITIONS) turut ditulis ulang
#       agar selaras.
#
#   F2. Section 11 (ERROR HANDLING) hanya mencantumkan 6 Log Level (TRACE,
#       DEBUG, INFO, WARNING, ERROR, FATAL), tidak selaras dengan LOGGING_
#       SPEC.md Section 5 (8 Level, ARCHITECTURE LOCK). NOTICE dan CRITICAL
#       ditambahkan.
#
# Karena dokumen ini menjadi fondasi bagi seluruh dokumen LOCK lain dan
# audit tidak menemukan konflik lebih lanjut setelah F1 & F2 diperbaiki,
# status dinaikkan dari DRAFT menjadi ARCHITECTURE LOCK.
# ==============================================================================

# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.1 -> v1.2) -- Sesi 9, menutup Item Terbuka O6
# ------------------------------------------------------------------------------
# Audit Sesi 9 menemukan DRAW_ENGINE_SPEC.md (T39, Sesi 8) memakai
# mekanisme "Service Interface" (Section 9) untuk membenarkan Domain
# Engine memanggil Drawing API langsung -- Skip Layer nyata (melompati
# Chart dan Market), bertentangan dengan GUI_FRAMEWORK_SPEC.md Section 5
# (LOCK, Sesi 5/6) yang secara eksplisit menolak pola serupa untuk
# IGUIManager. Section 9 ditambah klarifikasi: mekanisme "Service
# Interface" hanya sah untuk Core Service resmi (SERVICE_CONTAINER_SPEC.md
# Section 6) atau pemanggilan ke Layer bisnis yang bertetangga langsung --
# BUKAN pembenaran umum untuk Skip Layer apa pun asal lewat Interface.
# Detail lengkap lihat DRAW_ENGINE_SPEC.md RECONCILIATION NOTE v1.2->v1.3
# dan PROGRESS_LEDGER.md Item Terbuka O6 (ditutup Sesi 9).
#
# Keputusan User, Sesi 9.
# ==============================================================================
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.2 -> v1.3) -- Sesi 13
# ------------------------------------------------------------------------------
# Ditemukan saat audit PERFORMANCE_SPEC.md (PROGRESS_LEDGER.md Section 2,
# Sesi 13, temuan PF2): Section 10 (PERFORMANCE RULES) dokumen ini
# mendefinisikan 6 aturan yang tumpang tindih persis dengan PERFORMANCE_
# SPEC.md Section 3 (PHILOSOPHY) dan Section 18 (RULES, 8 aturan lebih
# rinci) tanpa Source of Truth yang dideklarasikan -- pola sama dengan
# T22 (duplikasi Theme System antara GUI_FRAMEWORK_SPEC.md dan THEME_
# SYSTEM_SPEC.md). Diperbaiki mengikuti pola resolusi T22: Section 10
# ditulis ulang jadi ringkasan prinsip + pointer eksplisit ke PERFORMANCE_
# SPEC.md sebagai Source of Truth detail. Tidak ada prinsip yang dihapus
# atau diubah maknanya, hanya dipersempit cakupannya (ringkasan, bukan
# definisi rinci).
#
# Keputusan User, Sesi 13.
# ==============================================================================
# RECONCILIATION NOTE (v1.3 -> v1.4) -- Sesi 18, domino dari penutupan O11
# ==============================================================================
# SERVICE_CONTAINER_SPEC.md v1.4->v1.5 (Sesi 18) menghapus Clock Service dan
# Timer Service dari Section 6 (Core Services), melebur fungsinya ke
# Scheduler Service (lihat RECONCILIATION NOTE dokumen tersebut untuk
# rasional lengkap). Section 6 (DEPENDENCY RULES) dokumen ini mengutip
# daftar Core Service SERVICE_CONTAINER_SPEC.md Section 6 secara langsung
# ("Logger, Configuration, Event Bus, Clock, Timer, Scheduler, Diagnostics,
# Object Registry, Workspace, Theme") sebagai bagian klarifikasi Skip Layer
# (menutup O6, Sesi 9) -- kutipan ini kini basi. Diperbaiki: "Clock, Timer,"
# dihapus dari daftar kutipan agar tetap sinkron dengan Source of Truth-nya.
#
# Keputusan User, Sesi 18.
# ==============================================================================

# 1. PURPOSE

TradeAssistant Framework adalah sebuah framework profesional yang berjalan di
atas MetaTrader 5.

Framework ini bukan sekadar Expert Advisor (EA), tetapi merupakan platform
pengembangan aplikasi trading yang dapat digunakan untuk membangun berbagai
jenis aplikasi dengan menggunakan Core yang sama.

Contoh implementasi:

- Manual Trading Assistant
- Semi Automatic Trading
- Fully Automatic Trading
- Market Analyzer
- Dashboard Professional
- Replay System
- Strategy Builder
- AI Trading Assistant
- Plugin Marketplace

Tujuan utama framework adalah memastikan seluruh sistem dapat berkembang
selama bertahun-tahun tanpa perlu merombak arsitektur inti.


==============================================================================
2. DESIGN GOALS
==============================================================================

Framework harus memenuhi tujuan berikut.

1. Stability

Core tidak berubah ketika fitur baru ditambahkan.

2. Modularity

Setiap fitur berada pada module terpisah.

3. Scalability

Framework harus mampu berkembang menjadi ratusan module.

4. Extensibility

Fitur baru cukup ditambahkan sebagai module atau plugin.

5. Maintainability

Module dapat diperbaiki tanpa mempengaruhi module lain.

6. Performance

Seluruh sistem tetap ringan walaupun jumlah module bertambah.

7. Consistency

Seluruh project memiliki standar yang sama.


==============================================================================
3. DESIGN PRINCIPLES
==============================================================================

Framework menggunakan prinsip berikut.

--------------------------------------------------
Single Responsibility Principle
--------------------------------------------------

Satu class hanya mempunyai satu tanggung jawab.

--------------------------------------------------
Open Closed Principle
--------------------------------------------------

Core terbuka terhadap penambahan.

Core tertutup terhadap perubahan.

--------------------------------------------------
Dependency Inversion
--------------------------------------------------

Module bergantung pada Interface.

Tidak bergantung pada implementasi.

--------------------------------------------------
Event Driven
--------------------------------------------------

Module tidak saling memanggil secara langsung.

Module hanya:

- Publish Event
- Subscribe Event

--------------------------------------------------
Contract First
--------------------------------------------------

Seluruh data yang dipertukarkan harus menggunakan Data Contract.

Contract menjadi sumber kebenaran.

--------------------------------------------------
Layer Separation
--------------------------------------------------

Setiap Layer hanya memiliki satu tanggung jawab.

Tidak boleh mencampur fungsi antar layer.


==============================================================================
4. HIGH LEVEL ARCHITECTURE
==============================================================================

Foundation

↓

Core

↓

Services

↓

Application

↓

GUI

↓

Drawing

↓

Chart

↓

Market

↓

Domain

↓

Trading

↓

Dashboard

↓

AI

↓

Plugins


Arsitektur di atas merupakan struktur permanen framework, selaras
satu-ke-satu dengan Source Structure di PROJECT_STRUCTURE_SPEC.md
Section 4 dan Dependency Rules di PROJECT_STRUCTURE_SPEC.md Section 27.

Istilah "Presentation", "Service", "Infrastructure", dan "Platform" yang
dipakai pada dokumen ini maupun dokumen lain merupakan pengelompokan
konsep informal, bukan Layer tersendiri:

- Presentation  = GUI + Drawing + Chart + Dashboard
- Service       = Services
- Infrastructure = Foundation + Core
- Platform      = Foundation/Platform/ (subfolder, akses MT5 API)

PROJECT_STRUCTURE_SPEC.md tetap menjadi sumber kebenaran tunggal untuk
urutan dan penamaan Layer resmi.


==============================================================================
5. LAYER DEFINITIONS
==============================================================================

--------------------------------------------------
Foundation
--------------------------------------------------

Berisi utility dasar, type, constant, error primitive, dan Platform API
(akses langsung ke MT5). Tidak memiliki dependency ke Module lain.

Tidak ada Layer lain yang boleh mengakses MT5 API secara langsung
kecuali melalui Foundation/Platform/.


--------------------------------------------------
Core
--------------------------------------------------

Mengatur Bootstrap, Kernel, Lifecycle, dan Factory dasar Framework.
Hanya bergantung pada Foundation.


--------------------------------------------------
Services
--------------------------------------------------

Berisi layanan umum yang digunakan seluruh Framework: Logger,
Configuration, Event Bus, Diagnostics, Scheduler, Workspace, Theme,
Registry, Performance, Cache, Plugin Loader, Resource.

Services tidak memiliki logika trading.


--------------------------------------------------
Application
--------------------------------------------------

Mengoordinasikan Service dan Domain. Satu-satunya Layer yang berhak
mengubah State (selaras STATE_MACHINE_SPEC.md).

Application Layer tidak mengetahui logika trading maupun detail
Platform secara langsung.


--------------------------------------------------
GUI
--------------------------------------------------

Bertanggung jawab terhadap interaksi pengguna: Window, Panel, Widget,
Theme, Notification, Docking, Input.

GUI tidak boleh mengandung logika trading.


--------------------------------------------------
Drawing
--------------------------------------------------

Menggambar seluruh Primitive dan Smart Object di chart. Satu-satunya
Layer yang boleh memanggil ObjectCreate()/ObjectDelete().


--------------------------------------------------
Chart
--------------------------------------------------

Mengelola state chart: multi-chart, timeframe, symbol binding,
viewport, sinkronisasi antar chart, dan riwayat data per chart.

Chart tidak menggambar Primitive secara langsung (tetap tanggung
jawab Drawing).


--------------------------------------------------
Market
--------------------------------------------------

Menyediakan data pasar: feed, tick, quote, symbol specification, jam
perdagangan, kalender ekonomi.

Market tidak mengetahui logika Domain maupun Trading.


--------------------------------------------------
Domain
--------------------------------------------------

Berisi seluruh logika bisnis analitik: Trend Engine, Structure Engine,
Liquidity Engine, Order Block Engine, Fair Value Gap Engine, Session
Engine, Signal Engine.

Domain tidak mengetahui GUI.


--------------------------------------------------
Trading
--------------------------------------------------

Berisi Execution, Position, Order, Risk, Money Management. Satu-satunya
Layer yang boleh memanggil OrderSend()/PositionModify().


--------------------------------------------------
Dashboard
--------------------------------------------------

Menyajikan ringkasan Market, Trade, Risk, Signal kepada pengguna
melalui GUI.


--------------------------------------------------
AI
--------------------------------------------------

Berisi Analyzer, Recommendation, Strategy Assistant berbasis AI.


--------------------------------------------------
Plugins
--------------------------------------------------

Berisi seluruh Plugin pihak ketiga, diakses melalui Plugin SDK.
Plugin tidak boleh diakses langsung oleh Layer lain di luar mekanisme
SDK.


==============================================================================
6. DEPENDENCY RULES
==============================================================================

Dependency hanya boleh bergerak ke bawah, mengikuti urutan Section 4
(HIGH LEVEL ARCHITECTURE) di atas, identik dengan PROJECT_STRUCTURE_SPEC.md
Section 27 (DEPENDENCY RULES):

Foundation → Core → Services → Application → GUI → Drawing → Chart →
Market → Domain → Trading → Dashboard → AI → Plugins


Aturan:

- Tidak boleh Circular Dependency.
- Tidak boleh Skip Layer.
- Foundation tidak mengetahui Layer di atasnya.
- Domain tidak mengetahui GUI.
- Hanya Application yang boleh mengubah State.


==============================================================================
7. CORE CHARACTERISTICS
==============================================================================

Core harus memiliki karakteristik berikut.

- Modular
- Stateless jika memungkinkan
- Predictable
- Deterministic
- Reusable
- Testable
- High Performance
- Easy Profiling
- Easy Debugging


==============================================================================
8. MODULE STANDARD
==============================================================================

Setiap module wajib memiliki struktur berikut.

Module

├── Interface
├── Configuration
├── Events
├── Data Contract
├── Implementation
├── Renderer (opsional)
├── Tests
└── README

Seluruh module mengikuti struktur yang sama.


==============================================================================
9. COMMUNICATION RULES
==============================================================================

Module hanya boleh berkomunikasi menggunakan:

1. Event Bus

2. Service Interface

3. Data Contract

Selain tiga mekanisme tersebut dilarang.

KLARIFIKASI (Audit Sesi 9, menutup Item Terbuka O6 -- lihat
PROGRESS_LEDGER.md): mekanisme "Service Interface" TIDAK BOLEH dipakai
untuk membenarkan Skip Layer (Section 6). Cakupan pemakaiannya terbatas
pada dua kondisi berikut:

- Module memanggil Core Service resmi (SERVICE_CONTAINER_SPEC.md Section
  6 -- Logger, Configuration, Event Bus, Scheduler,
  Diagnostics, Object Registry, Workspace, Theme). Core Service berada di
  Layer Services, posisi sebelum GUI, sehingga dapat diakses seluruh
  Layer bisnis di atasnya tanpa pernah melompati Layer bisnis lain.

- Module memanggil root Module/Facade Layer bisnis lain yang BERTETANGGA
  LANGSUNG dengannya dalam urutan Section 6 (mis. GUI → Drawing).

Module TIDAK BOLEH meresolusi Interface milik Layer bisnis yang bukan
tetangga langsungnya (mis. Domain meresolusi IDrawingManager) hanya
karena aksesnya lewat Interface dan Service Container -- Dependency
Inversion (bergantung ke Interface) menyelesaikan masalah implementasi
tersembunyi (SERVICE_CONTAINER_SPEC.md Section 11), BUKAN aturan Skip
Layer. Komunikasi ke Layer bisnis non-tetangga wajib memakai mekanisme
Event Bus.


==============================================================================
10. PERFORMANCE RULES
==============================================================================

Framework wajib mengikuti pendekatan Performance First di seluruh Layer.

Ringkasan prinsip (tidak mengikat secara rinci -- lihat PERFORMANCE_SPEC.md
sebagai Source of Truth untuk seluruh target angka, aturan detail, dan
mekanisme pengukuran):

- OnTick harus seringan mungkin.
- Tidak melakukan Full Scan tanpa trigger.
- Tidak melakukan Full Redraw tanpa perubahan.
- Menggunakan Cache bila aman.
- Menghindari alokasi object berulang.
- Menghindari blocking process.

Seluruh target performa terukur (Startup, OnTick, OnTimer, Render, Memory,
CPU, Event, Object Limit, dsb.) DIDEFINISIKAN di PERFORMANCE_SPEC.md, bukan
di dokumen ini. FRAMEWORK_SPEC.md hanya menyatakan prinsip; PERFORMANCE_
SPEC.md adalah dokumen yang mengikat secara rinci dan wajib dipatuhi setiap
Module/Engine/Plugin/Service sebelum dinyatakan Production Ready.


==============================================================================
11. ERROR HANDLING
==============================================================================

Seluruh project menggunakan Logger yang sama.

Level log mengikuti LOGGING_SPEC.md Section 5 (8 Level):

TRACE

DEBUG

INFO

NOTICE

WARNING

ERROR

CRITICAL

FATAL


==============================================================================
12. CODING RULES
==============================================================================

Aturan permanen.

- Tidak ada Global Variable liar.
- Tidak ada Singleton liar.
- Tidak ada Hardcoded Configuration.
- Tidak ada Magic Number.
- Tidak ada ObjectCreate() di luar Drawing Engine.
- Tidak ada ObjectDelete() di luar Drawing Engine.
- Tidak ada OrderSend() di luar Trade Engine.
- Tidak ada PositionModify() di luar Trade Engine.


==============================================================================
13. LONG TERM VISION
==============================================================================

Framework dirancang agar mampu berkembang menjadi:

- Trading Assistant
- Dashboard Professional
- Semi Automatic Trading
- Fully Automatic Trading
- Replay System
- Strategy Builder
- AI Integration
- Portfolio Manager
- Plugin Marketplace

Tanpa mengubah Core.


==============================================================================
14. DOCUMENT STATUS
==============================================================================

Version

1.3 (RECONCILED)

Status

ARCHITECTURE LOCK

Framework ini telah direview ulang, diselaraskan dengan seluruh dokumen
ARCHITECTURE LOCK turunannya (PROJECT_STRUCTURE_SPEC.md, CODING_STANDARD.md,
LOGGING_SPEC.md), dan disetujui untuk menjadi dasar Phase 01 (Foundation
Framework). v1.2 (Sesi 9) menambah klarifikasi Section 9 (cakupan
mekanisme Service Interface tidak boleh membenarkan Skip Layer) sebagai
bagian penutupan Item Terbuka O6. v1.3 (Sesi 13) mempersempit Section 10
(PERFORMANCE RULES) jadi ringkasan + pointer ke PERFORMANCE_SPEC.md
sebagai Source of Truth detail (PF2) -- lihat PROGRESS_LEDGER.md.

Perubahan lebih lanjut terhadap dokumen ini wajib melalui Architecture
Review.