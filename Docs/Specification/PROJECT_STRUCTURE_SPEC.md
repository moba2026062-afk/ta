\# ==============================================================================

\# TradeAssistant Framework Specification

\# ==============================================================================

\#

\# Document : PROJECT\_STRUCTURE\_SPEC.md

\# Project  : TradeAssistant Framework

\# Version  : 1.9 (RECONCILED)

\# Status   : ARCHITECTURE LOCK

\#

\# Depends On :

\#     MASTER\_DEVELOPMENT\_BLUEPRINT.md

\#     IMPLEMENTATION\_ROADMAP.md

\#     MODULE\_IMPLEMENTATION\_CHECKLIST.md

\#

\# ------------------------------------------------------------------------------

\# RECONCILIATION NOTE (v1.0 -> v1.1)

\# ------------------------------------------------------------------------------

\# Menutup celah dokumentasi yang dicatat di CODING\_STANDARD.md (v1.1,

\# baris pembuka): folder 03\_Application, 06\_Chart, 07\_Market pada Section 4

\# (Source Structure) sebelumnya tidak punya rincian subfolder. Section-section

\# berikut ditambahkan:

\#

\#   - Section 8  APPLICATION (folder 03\_Application)

\#   - Section 11 CHART       (folder 06\_Chart)

\#   - Section 12 MARKET      (folder 07\_Market)

\#

\# Audit lanjutan turut menemukan 2 folder lain pada Section 4 yang juga

\# belum punya rincian (di luar 3 yang sudah dicatat sebelumnya), sehingga

\# ditambahkan sekalian agar Section 4 sepenuhnya konsisten dengan isi dokumen:

\#

\#   - Section 18 TOOLS        (folder 13\_Tools)

\#   - Section 19 TEST SUPPORT (folder 14\_TestSupport)

\#

\# Section DEPENDENCY RULES (sebelumnya Section 22, sekarang Section 27) juga

\# diperbaiki: folder Chart tidak tercantum dalam rantai dependency walaupun

\# sudah ada di Source Structure. Ditambahkan di antara Drawing dan Market.

\#

\# Seluruh Section setelah Section 7 (SERVICES) dan Section 14 (PLUGIN SDK)

\# dinomori ulang akibat penyisipan Section baru. Tidak ada isi Section lama

\# yang dihapus atau diubah maknanya, kecuali DEPENDENCY RULES dan DOCUMENT

\# STATUS sebagaimana dicatat di atas.

\#

\# ------------------------------------------------------------------------------

\# RECONCILIATION NOTE (v1.1 -> v1.2) — Sesi 5, audit GUI\_FRAMEWORK\_SPEC.md

\# ------------------------------------------------------------------------------

\# Section 9 (GUI): folder Focus/ dan Tooltip/ ditambahkan (sebelumnya tidak

\# ada folder untuk Focus Manager dan Tooltip Manager, T21). Subfolder

\# Widget/ dilengkapi dari 11 menjadi 30 folder agar satu-satu berkorespondensi

\# dengan 33 Standard Controls resmi GUI\_FRAMEWORK\_SPEC.md Section 8 (Window

\# dan Panel dikecualikan karena bukan Widget, sudah punya folder sendiri).

\# Folder Docking/ diberi catatan eksplisit sebagai lokasi Dock Manager.

\# Tidak ada folder lama yang dihapus atau dipindah.

\#

\# Keputusan User (rekomendasi Architect), Sesi 5.

\# ------------------------------------------------------------------------------

\# RECONCILIATION NOTE (v1.2 -> v1.3) — Sesi 6, verifikasi silang GUI_FRAMEWORK_SPEC.md

\# ------------------------------------------------------------------------------

\# T27 - Section 9 (GUI) masih mencantumkan subfolder Theme/ di bawah

\#       04\_GUI/, padahal GUI\_FRAMEWORK\_SPEC.md v1.1 Section 4 dan 12

\#       (Sesi 5, T22) sudah menegaskan GUI tidak memiliki Theme Manager

\#       maupun Theme System sendiri — Theme sepenuhnya menjadi Core

\#       Service di 02\_Services/Theme/ (Section 7). Folder 04\_GUI/Theme/

\#       adalah sisa sebelum keputusan T22 dieksekusi dan tidak pernah

\#       dibersihkan. Diperbaiki: baris Theme/ dihapus dari Section 9,

\#       catatan penjelasan ditambahkan menyusul catatan Focus/Tooltip

\#       yang sudah ada.

\#

\#       Tambahan (bug administratif, ditemukan bersamaan): Section 30

\#       DOCUMENT STATUS tidak pernah diupdate sejak v1.0 — masih tertulis

\#       Version 1.1 walau header sudah 1.2 sejak Sesi 5. Diperbaiki

\#       menjadi 1.3 dengan ringkasan seluruh perubahan v1.1-v1.3.

\#

\# Keputusan User, Sesi 6.

\# ==============================================================================



\# ------------------------------------------------------------------------------

\# RECONCILIATION NOTE (v1.3 -> v1.4) -- Sesi 9, item bonus penutupan O6

\# ------------------------------------------------------------------------------

\# FRAMEWORK_SPEC.md Section 6 mengklaim "identik dengan PROJECT_STRUCTURE_

\# SPEC.md Section 27" tapi saat diverifikasi ulang, Section 27 hanya memuat

\# 2 dari 6 aturan yang diklaim sama (hilang: Tidak boleh Skip Layer,

\# Foundation tidak mengetahui Layer di atasnya, Domain tidak mengetahui

\# GUI, Hanya Application yang boleh mengubah State). Ditemukan bersamaan

\# saat audit Item Terbuka O6 (lihat PROGRESS_LEDGER.md). Diperbaiki: 4

\# aturan yang hilang ditambahkan ke Section 27, murni aditif -- tidak ada

\# isi lama yang dihapus atau diubah maknanya.

\#

\# Keputusan User, Sesi 9.

\# ==============================================================================

\# RECONCILIATION NOTE (v1.4 -> v1.5) -- Sesi 10, audit WORKSPACE_SPEC.md (W6)

\# ------------------------------------------------------------------------------

\# Root Directory (Section 3) sudah mendaftarkan folder `Workspace/` sejak

\# v1.0, tapi tidak pernah punya Section rincian sendiri -- pola bug yang

\# sama seperti T2 Sesi 1 yang dulu diperbaiki untuk Application/Chart/

\# Market/Tools/TestSupport, tapi Workspace/ terlewat karena WORKSPACE_

\# SPEC.md saat itu masih DRAFT. Diperbaiki: ditambahkan Section 30

\# WORKSPACE (rincian folder resmi, selaras WORKSPACE_SPEC.md v1.1 Section

\# 7 & 9). Ditempatkan di akhir (sebelum DOCUMENT STATUS, yang bergeser

\# dari 30 ke 31) alih-alih disisipkan sesuai urutan Root Directory, supaya

\# tidak memicu renumbering berantai ke Section 5-29 yang sudah dirujuk

\# dokumen lain (mis. CODING_STANDARD.md Section 29 untuk PROJECT RULES,

\# tidak berubah).

\#

\# Keputusan User, Sesi 10.

\# ==============================================================================



\# ------------------------------------------------------------------------------
\# RECONCILIATION NOTE (v1.5 -> v1.6) -- Sesi 14, audit TESTING\_SPEC.md (TS1)
\# ------------------------------------------------------------------------------
\# Ditemukan saat audit TESTING\_SPEC.md (PROGRESS\_LEDGER.md Section 2, Sesi 14,
\# temuan TS1): Section 20 (TESTS) hanya menyediakan 11 folder (Unit/,
\# Integration/, Performance/, Stress/, Replay/, Regression/, GUI/, Drawing/,
\# Trading/, Acceptance/, Automation/) untuk memetakan 14 Test Level/Type resmi
\# yang didefinisikan TESTING\_SPEC.md (Section 4-17) -- Component Test, System
\# Test, Failure Test, Recovery Test, Security Test, dan Domain Test tidak
\# punya folder. Diperbaiki: Section 20 dilengkapi 8 folder baru (Smoke/,
\# Component/, Validation/, System/, Failure/, Recovery/, Security/, Domain/)
\# -- Validation/ dan Smoke/ sekaligus menampung 2 Test Type baru yang
\# ditambahkan ke TESTING\_SPEC.md v1.1 (TS3, lihat dokumen tersebut). Murni
\# aditif, tidak ada folder lama yang diubah maknanya.
\#
\# Keputusan User, Sesi 14.
\# ==============================================================================

\# RECONCILIATION NOTE (v1.6 -> v1.7) -- Sesi 17, menutup Temuan 4 (audit
\# lintas-dokumen penamaan file)

\# Audit independen Sesi 17 menemukan inkonsistensi penamaan file:
\# "TrendConfig.mqh" (baris 1960 versi lama) vs "TrendConfiguration.mqh"
\# (baris 2030) merujuk entitas yang sama dengan dua nama berbeda.
\# Diperbaiki: disamakan ke bentuk penuh "TrendConfiguration.mqh" di kedua
\# lokasi, sesuai konvensi penamaan penuh (bukan singkatan) yang dipakai
\# konsisten di seluruh dokumen ini.

\# CATATAN RETROAKTIF (ditambahkan Sesi 18): entri changelog ini ditulis
\# ulang Sesi 18 karena Sesi 17 menaikkan header ke v1.7 TANPA menambahkan
\# blok RECONCILIATION NOTE ini -- gap ditemukan pada audit full-sweep Sesi
\# 18 (Temuan 6, PROGRESS_LEDGER.md).

\# Keputusan User, Sesi 17 (dicatat ulang Sesi 18).
\# ==============================================================================

\# RECONCILIATION NOTE (v1.7 -> v1.8) -- Sesi 23, menutup O17 poin e/f/h
\# (audit isi GUI_LAYOUT_BLUEPRINT.md, Sesi 22, PROGRESS_LEDGER.md)

\# Section 9 (04_GUI): folder ScrollArea/ ditambahkan di bawah Widget/ --
\# container scrollable (dipakai GUI_LAYOUT_BLUEPRINT.md Section 3 Tab 2
\# sebagai `CScrollArea`) sebelumnya tidak punya folder resmi, hanya ada
\# ScrollBar/ (widget bar-nya saja). Lihat GUI_FRAMEWORK_SPEC.md v1.1->v1.2
\# Section 8 (T27) untuk definisi kategori Control-nya.

\# Section 15 (10_Dashboard): 2 folder ditambahkan -- Monitor/ (dipakai
\# GUI_LAYOUT_BLUEPRINT.md Section 5 sebagai `CMonitorPanel`, sebelumnya
\# tidak terdaftar sama sekali di 11 folder resmi) dan Robot/ (Tab 7
\# GUI_LAYOUT_BLUEPRINT.md, sebelumnya tidak punya folder pemilik apapun).
\# Folder `Risk/` (sudah terdaftar sejak awal, sebelumnya tidak dipakai
\# Tab manapun) kini resmi dipetakan ke Tab 4 (Instant/Quick Action, Panic
\# Emergency Console) menggantikan label lama "Performance/ Tab 4
\# Diagnostics" di GUI_LAYOUT_BLUEPRINT.md yang terbukti kontradiktif
\# dengan definisi Tab 4 dokumen itu sendiri (lihat GUI_LAYOUT_BLUEPRINT.md
\# RECONCILIATION NOTE v1.5->v1.6 untuk detail penuh pemetaan 7 Tab -> 12
\# folder 10_Dashboard/). Folder Market/, Status/, Notification/, Debug/,
\# Settings/ TETAP terdaftar tapi TIDAK dipakai GUI_LAYOUT_BLUEPRINT.md --
\# dicadangkan untuk cakupan PHASE 09 Dashboard yang lebih luas di luar
\# 7-Tab Panel Trading Console dokumen tsb.

\# (Keputusan User, Sesi 23)
\# ==============================================================================

\# ------------------------------------------------------------------------------
\# RECONCILIATION NOTE (v1.8 -> v1.9) -- Sesi 24, menutup O16 (GUI Phase 03
\# Task/Manager Reconciliation, PROGRESS_LEDGER.md)
\# ------------------------------------------------------------------------------

\# Section 9 (04_GUI): baris folder Panel/ dilengkapi cross-reference ke
\# Panel Manager (GUI_FRAMEWORK_SPEC.md v1.2->v1.3 Section 4, T28) --
\# folder ini sudah ada sejak awal tapi sebelumnya tidak punya Manager
\# pemilik eksplisit terdaftar di dokumen manapun, pola sama dengan
\# Docking/ (Dock Manager) yang sudah eksplisit sejak T21.

\# (Keputusan User, Sesi 24 -- menutup O16, PROGRESS_LEDGER.md D21)
\# ==============================================================================

\# 1. PURPOSE



Dokumen ini mendefinisikan struktur proyek resmi TradeAssistant Framework.



Seluruh source code, resource, dokumentasi, plugin, workspace,

test, configuration, maupun asset wajib mengikuti struktur ini.



Struktur Project tidak boleh diubah tanpa Architecture Review.



==============================================================================

2\. OBJECTIVES

==============================================================================



Project Structure harus memenuhi.



• Modular



• Easy Navigation



• Scalable



• Easy Maintenance



• Easy Testing



• Easy Packaging



• Easy Versioning



• Easy Collaboration



• Enterprise Ready





==============================================================================

3\. ROOT DIRECTORY

==============================================================================



TradeAssistant/



│



├── Source/



├── Docs/



├── Resources/



├── Workspace/



├── Configuration/



├── Plugins/



├── Tests/



├── Examples/



├── Build/



├── Distribution/



├── Tools/



├── Scripts/



├── Logs/



└── Archive/





Tidak diperbolehkan membuat folder di luar struktur ini.





==============================================================================

4\. SOURCE STRUCTURE

==============================================================================



Source/



│



├── 00\_Foundation/



├── 01\_Core/



├── 02\_Services/



├── 03\_Application/



├── 04\_GUI/



├── 05\_Drawing/



├── 06\_Chart/



├── 07\_Market/



├── 08\_Domain/



├── 09\_Trading/



├── 10\_Dashboard/



├── 11\_AI/



├── 12\_Plugins/



├── 13\_Tools/



├── 14\_TestSupport/



└── Main.mq5





Semua source berada di folder Source.





==============================================================================

5\. FOUNDATION

==============================================================================



00\_Foundation/



Common/



Base/



Utility/



Types/



Constants/



Error/



Memory/



Reflection/



Platform/



Version/



Build/





Foundation tidak memiliki dependency ke Module lain.





==============================================================================

6\. CORE

==============================================================================



01\_Core/



Application/



Bootstrap/



Kernel/



Lifecycle/



Engine/



Startup/



Shutdown/



Context/



Factory/





Core hanya bergantung pada Foundation.





==============================================================================

7\. SERVICES

==============================================================================



02\_Services/



Logger/



Configuration/



Diagnostics/



EventBus/



Scheduler/



Workspace/



Theme/



Registry/



Performance/



Metrics/



Cache/



Plugin/



Resource/





Setiap Service berada pada folder sendiri.





==============================================================================

8\. APPLICATION

==============================================================================



03\_Application/



Orchestrator/



StateOwner/



Command/



Workflow/



Session/



EventHandler/



Policy/



Notification/





Application Layer adalah satu-satunya Layer yang berhak mengubah State

(selaras STATE\_MACHINE\_SPEC.md).



Application Layer mengoordinasikan Service dan Domain, tetapi tidak

mengetahui logika trading maupun detail Platform (selaras FRAMEWORK\_SPEC.md).



Catatan: 01\_Core/Application/ berisi abstraksi dasar (base class,

interface) yang digunakan Kernel saat Bootstrap. 03\_Application/ berisi

implementasi konkret orkestrasi bisnis. Keduanya berbeda tanggung jawab

dan tidak boleh saling duplikasi kode.





==============================================================================

9\. GUI

==============================================================================



04\_GUI/



Core/



Window/



Panel/ (Panel Manager, GUI_FRAMEWORK_SPEC.md Section 4, T28 Sesi 24)



Layout/



Widget/



Animation/



Docking/ (Dock Manager, GUI\_FRAMEWORK\_SPEC.md Section 4)



Notification/



Popup/



Input/



Focus/



Shortcut/



Tooltip/



Inspector/



PropertyGrid/



Canvas/





Focus/ menampung Focus Manager (GUI\_FRAMEWORK\_SPEC.md Section 14); Tooltip/

menampung Tooltip Manager (GUI\_FRAMEWORK\_SPEC.md Section 4) — keduanya

sebelumnya tidak punya folder resmi (T21, PROGRESS\_LEDGER.md Sesi 5).



Folder Theme/ yang sebelumnya ada di sini DIHAPUS (T27, PROGRESS\_LEDGER.md

Sesi 6) — GUI\_FRAMEWORK\_SPEC.md v1.1 Section 4/12 sudah menegaskan GUI

TIDAK memiliki Theme System maupun Theme Manager sendiri; Source of Truth

satu-satunya adalah THEME\_SYSTEM\_SPEC.md, berlokasi di 02\_Services/Theme/

(lihat Section 7 dokumen ini). Folder 04\_GUI/Theme/ adalah sisa sebelum

keputusan T22 dieksekusi dan tidak pernah dipakai.





Widget dibagi lagi. Daftar berikut WAJIB satu-satu berkorespondensi dengan

Standard Controls resmi (GUI\_FRAMEWORK\_SPEC.md Section 8) — sebelumnya

(v1.1) daftar ini hanya memuat 11 dari 33 Control resmi (T21, PROGRESS\_

LEDGER.md Sesi 5); dilengkapi agar sepenuhnya sinkron.



Button/



ToggleButton/



Checkbox/



RadioButton/



Label/



Textbox/



PasswordBox/



NumberBox/



ComboBox/



DropDown/



ListBox/



Tree/



Table/



Tab/



Menu/



ContextMenu/



Toolbar/



StatusBar/



ScrollBar/



ScrollArea/ (container scrollable, ditambahkan Sesi 23 -- lihat
RECONCILIATION NOTE v1.7->v1.8 di atas; T27 pada GUI\_FRAMEWORK\_SPEC.md
adalah kode changelog dokumen tsb, bukan dokumen ini)



ProgressBar/



Slider/



Gauge/



ColorPicker/



DatePicker/



TimePicker/



Chart/



Image/



Icon/



Separator/



GroupBox/





Window/ dan Panel/ (bukan bagian Widget/) menampung Control non-Widget

Standard Controls (Window, Panel) — lihat GUI\_FRAMEWORK\_SPEC.md Section 8.





==============================================================================

10\. DRAWING

==============================================================================



05\_Drawing/



Core/



Renderer/



Primitive/



Geometry/



Layer/



Style/



Animation/



Selection/



Viewport/



SmartObject/



Debug/



Cache/





==============================================================================

11\. CHART

==============================================================================



06\_Chart/



Core/



MultiChart/



Timeframe/



SymbolBinding/



ChartViewport/



Sync/



History/



IndicatorHost/



Snapshot/



Cache/





Chart Engine mengelola state chart (multi-chart, timeframe, symbol,

scroll/zoom, sinkronisasi antar chart) dan riwayat data per chart.



Chart Engine tidak menggambar Primitive secara langsung; rendering visual

tetap menjadi tanggung jawab 05\_Drawing/ (Drawing Engine).



04\_GUI/Widget/Chart/ merupakan Widget kontrol GUI yang menampilkan Chart;

06\_Chart/ adalah Engine yang memiliki dan mengelola data/state di baliknya.





==============================================================================

12\. MARKET

==============================================================================



07\_Market/



Core/



Feed/



Symbol/



Quote/



Tick/



OrderBook/



MarketHours/



Calendar/



Volatility/



Cache/





Market Engine bertanggung jawab atas data pasar (feed, tick, quote,

symbol specification, jam perdagangan, kalender ekonomi).



Market Engine tidak mengetahui logika Domain (Trend, Liquidity, Order

Block, dsb) maupun logika Trading (Execution, Risk).



10\_Dashboard/Market/ merupakan Widget Dashboard yang menampilkan ringkasan

Market; 07\_Market/ adalah Engine sumber datanya.





==============================================================================

13\. DOMAIN

==============================================================================



08\_Domain/



Trend/



Swing/



BOS/



CHOCH/



Liquidity/



FVG/



OrderBlock/



Breaker/



Mitigation/



SMT/



MSS/



POI/



Session/



KillZone/



Signal/



Alert/



Confluence/





Setiap Engine memiliki folder sendiri.





==============================================================================

14\. TRADING

==============================================================================



09\_Trading/



Execution/



Position/



Order/



Risk/



MoneyManagement/



Journal/



Statistics/



Recovery/



Replay/



Validator/





==============================================================================

15\. DASHBOARD

==============================================================================



10\_Dashboard/



Core/



Market/



Trade/



Monitor/ (ditambahkan Sesi 23, lihat RECONCILIATION NOTE v1.7->v1.8 --
CMonitorPanel, GUI_LAYOUT_BLUEPRINT.md Tab 2)



Risk/



Signal/



Workspace/



Status/



Notification/



Performance/



Debug/



Settings/



Robot/ (ditambahkan Sesi 23, lihat RECONCILIATION NOTE v1.7->v1.8 --
CRobotPanel, GUI_LAYOUT_BLUEPRINT.md Tab 7)



Pemetaan 7 Tab GUI_LAYOUT_BLUEPRINT.md ke 13 folder di atas (Sesi 23):
Core/ = Tab 1 Dashboard, Monitor/ = Tab 2, Trade/ = Tab 3, Risk/ = Tab 4
(Instant/Quick Action), Market/ = Tab 5 (Market Engine), Signal/ = Tab 6,
Robot/ = Tab 7. Workspace/ = fitur lintas-Tab (Workspace Explorer, bukan
Tab tersendiri). Status/, Notification/, Performance/, Debug/, Settings/
TETAP terdaftar tapi TIDAK dipakai dokumen 7-Tab tsb -- dicadangkan untuk
cakupan PHASE 09 Dashboard yang lebih luas (MASTER_DEVELOPMENT_BLUEPRINT.md
Section 4), bukan bagian Panel Trading 7-Tab yang dikunci GUI_LAYOUT_
BLUEPRINT.md.





==============================================================================

16\. AI

==============================================================================



11\_AI/



Prompt/



Analyzer/



Recommendation/



Optimization/



Strategy/



Rule/



Report/



Assistant/





==============================================================================

17\. PLUGIN SDK

==============================================================================



12\_Plugins/



API/



SDK/



Interfaces/



Examples/



Template/



Loader/



Marketplace/





Plugin tidak boleh ditempatkan di folder lain.





==============================================================================

18\. TOOLS

==============================================================================



13\_Tools/



CodeGen/



Migration/



Analyzer/



Linter/



Profiler/



Documentation/





Source/13\_Tools/ berisi tooling internal yang dikompilasi sebagai bagian

dari Framework (contoh: in-terminal Profiler Panel, Code Analyzer).



Berbeda dengan root /Tools/ (Section 3) yang berisi tooling eksternal

non-MQL5 (contoh: script build, script release) dan tidak dikompilasi

menjadi bagian Framework.





==============================================================================

19\. TEST SUPPORT

==============================================================================



14\_TestSupport/



Mock/



Stub/



Fixture/



TestData/



Harness/



Helper/





Source/14\_TestSupport/ berisi kode pendukung pengujian (Mock, Stub,

Fixture) yang dipakai bersama oleh seluruh Test di /Tests/ (Section 20).



TestSupport bukan Test itu sendiri, dan tidak boleh berisi assertion.





==============================================================================

20\. TESTS

==============================================================================



Tests/



Smoke/



Unit/



Component/



Validation/



Integration/



System/



Performance/



Stress/



Replay/



Regression/



Failure/



Recovery/



Security/



GUI/



Drawing/



Domain/



Trading/



Acceptance/



Automation/





Semua Test dipisahkan berdasarkan kategori.



(Diperbarui Sesi 14, TS1 — audit TESTING\_SPEC.md) Pemetaan folder ke
Test Level/Type resmi (TESTING\_SPEC.md Section 4-17): Smoke/ (Smoke
Test), Unit/ (Unit Test), Component/ (Component Test), Validation/
(Validation Test), Integration/ (Integration Test), System/ (System
Test), Performance/ (Performance Test), Stress/ (Stress Test),
Regression/ (Regression Test), Failure/ (Failure Test), Recovery/
(Recovery Test), Security/ (Security Test), GUI/ (GUI Test), Drawing/
(Drawing Test), Domain/ (Domain Test, Layer Domain FRAMEWORK\_SPEC.md
Section 5), Trading/ (Trading Test, Layer Trading FRAMEWORK\_SPEC.md
Section 5), Acceptance/ (Acceptance Criteria, Section 18). Automation/
bukan folder Test Level tersendiri -- berisi harness/script yang
menjalankan folder lain secara otomatis (TESTING\_SPEC.md Section 22).
Replay/ pre-provisioned untuk Replay Test (TESTING\_SPEC.md Section 23,
FUTURE EXTENSION, belum diimplementasikan).





==============================================================================

21\. DOCUMENTATION

==============================================================================



Docs/



Architecture/



Blueprint/



Specification/



API/



Developer/



User/



ChangeLog/



ReleaseNote/



Meeting/



DecisionLog/



Audit/





Dokumen Architecture bersifat permanen.





==============================================================================

22\. RESOURCES

==============================================================================



Resources/



Icons/



Images/



Fonts/



Theme/



Language/



Template/



Cursor/



Animation/



Sound/





Semua Resource dipisahkan menurut jenisnya.





==============================================================================

23\. CONFIGURATION

==============================================================================



Configuration/



Default/



Workspace/



Theme/



Plugin/



User/



Risk/



Dashboard/



Hotkey/



Trading/





Hardcoded Configuration dilarang.





==============================================================================

24\. BUILD

==============================================================================



Build/



Debug/



Release/



Package/



Installer/



Backup/



Version/



Artifact/





Seluruh hasil Build berada di folder ini.





==============================================================================

25\. FILE NAMING STANDARD

==============================================================================



Class



CTrendEngine.mqh



Interface



ITrendEngine.mqh



Structure



TrendTypes.mqh



Event



TrendEvents.mqh



Configuration



TrendConfiguration.mqh



Constant



TrendConstants.mqh



Test



TrendEngineTest.mq5



Documentation



README.md





==============================================================================

26\. MODULE STRUCTURE

==============================================================================



Contoh.



Trend/



│



├── ITrendEngine.mqh



├── CTrendEngine.mqh



├── TrendTypes.mqh



├── TrendEvents.mqh



├── TrendConstants.mqh



├── TrendConfiguration.mqh



├── README.md



├── CHANGELOG.md



└── Tests/





Seluruh Module wajib mengikuti struktur ini.





==============================================================================

27\. DEPENDENCY RULES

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





Dependency hanya boleh mengarah ke bawah.



Circular Dependency dilarang.



Tidak boleh Skip Layer.



Foundation tidak mengetahui Layer di atasnya.



Domain tidak mengetahui GUI.



Hanya Application yang boleh mengubah State.



\# CATATAN (Audit Sesi 9): 4 baris di atas ("Tidak boleh Skip Layer" dst.)

\# ditambahkan agar Section ini benar-benar identik dengan FRAMEWORK\_SPEC.md

\# Section 6, sesuai klaim eksplisit FRAMEWORK\_SPEC.md Section 6 bahwa kedua

\# Section "identik". Sebelumnya Section ini hanya memuat 2 dari 6 aturan

\# yang diklaim sama -- lihat PROGRESS\_LEDGER.md untuk detail temuan.



==============================================================================

28\. VERSIONING

==============================================================================



Setiap Module memiliki.



Module Name



Version



Author



Created



Modified



Framework Version



Build Number



Compatibility





Version wajib dicatat.





==============================================================================

29\. PROJECT RULES

==============================================================================



Rule 1



Tidak boleh membuat folder baru tanpa Architecture Review.



\--------------------------------------------------



Rule 2



Satu Module satu folder.



\--------------------------------------------------



Rule 3



Satu Class satu file.



\--------------------------------------------------



Rule 4



Semua Module wajib memiliki README.



\--------------------------------------------------



Rule 5



Semua Module wajib memiliki Tests.



\--------------------------------------------------



Rule 6



Semua Module wajib memiliki CHANGELOG.



\--------------------------------------------------



Rule 7



Tidak boleh menyimpan Resource di Source.



\--------------------------------------------------



Rule 8



Tidak boleh mencampur Source dengan Test.



\--------------------------------------------------



Rule 9



Seluruh Asset menggunakan penamaan konsisten.



\--------------------------------------------------



Rule 10



Seluruh folder mengikuti Blueprint ini.





==============================================================================

30\. WORKSPACE

==============================================================================



Ditambahkan Sesi 10 (audit WORKSPACE\_SPEC.md, temuan W6). Root Directory

(Section 3) sudah mendaftarkan folder `Workspace/` sejak awal, tapi belum

pernah punya Section rincian sendiri (pola bug yang sama seperti Section

8/11/12/18/19 yang dulu diperbaiki Sesi 2 untuk Application/Chart/Market/

Tools/TestSupport).



Ditempatkan sebagai Section 30 (bukan disisipkan sesuai urutan Root

Directory) supaya tidak memicu renumbering berantai ke seluruh dokumen

yang mereferensikan nomor Section lain (mis. CODING\_STANDARD.md Section 29

untuk PROJECT RULES) --- hanya DOCUMENT STATUS yang bergeser dari 30 ke 31.



Workspace/



+-- Default/



+-- Scalping/



+-- Swing/



+-- PositionTrading/



+-- ICT/



+-- SMC/



+-- Backtesting/



+-- Replay/



+-- Development/



+-- Custom/



Satu folder per Workspace Type (selaras WORKSPACE\_SPEC.md Section 7 ---

taksonomi berbasis gaya trading, BUKAN berbasis Aset/Instrumen). Setiap

Workspace Instance (SWorkspaceProfile + SWorkspaceContent, DATA\_CONTRACT\_

SPEC.md Section 20) memiliki sub-folder sendiri di dalam folder Type-nya,

diidentifikasi oleh Workspace ID.



Folder ini terpisah dari `Configuration/Workspace/` (Section 23 dokumen

ini) --- `Workspace/` adalah satu-satunya penyimpanan utama data Workspace,

`Configuration/Workspace/` adalah cache kategori pada Configuration Merge

Chain (CONFIGURATION\_SPEC.md).


==============================================================================

31\. DOCUMENT STATUS

==============================================================================



Version



1.4 (RECONCILED)



Ringkasan histori: v1.1 menambah rincian folder 03\_Application,

06\_Chart, 07\_Market, 13\_Tools, 14\_TestSupport serta Chart pada

Dependency Rules. v1.2 (Sesi 5) menambah folder Focus/, Tooltip/ dan

melengkapi Widget/ menjadi 30 subfolder. v1.3 (Sesi 6) menghapus

folder yatim Theme/ dari Section 9 (T27). v1.4 (Sesi 9) melengkapi

Section 27 dengan 4 aturan yang hilang (Skip Layer, dst.) agar identik

dengan FRAMEWORK_SPEC.md Section 6, sesuai klaim aslinya (item bonus O6).



Status



ARCHITECTURE LOCK





Project Structure Specification merupakan standar resmi

struktur direktori TradeAssistant Framework.



Seluruh Developer, AI Assistant, Plugin Developer,

dan Contributor wajib mengikuti struktur ini.



Perubahan struktur proyek hanya dapat dilakukan

melalui Architecture Review dan persetujuan resmi.
