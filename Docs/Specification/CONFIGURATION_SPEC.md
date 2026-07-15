# ==============================================================================
# TradeAssistant Framework Specification
# ==============================================================================
#
# Document : CONFIGURATION_SPEC.md
# Project  : TradeAssistant Framework
# Version  : 1.5 (RECONCILED, ARCHITECTURE LOCK)
# Status   : ARCHITECTURE LOCK
#
# Depends On :
#     FRAMEWORK_SPEC.md           (ARCHITECTURE LOCK - authoritative for Layer/Service)
#     EVENT_SYSTEM_SPEC.md        (ARCHITECTURE LOCK - authoritative for Event Catalog)
#     SERVICE_CONTAINER_SPEC.md   (ARCHITECTURE LOCK - authoritative for Service Access Pattern)
#     STATE_MACHINE_SPEC.md       (ARCHITECTURE LOCK - authoritative for Global App State)
#     WORKSPACE_SPEC.md
#     DATA_CONTRACT_SPEC.md       (ARCHITECTURE LOCK - authoritative for Configuration Contract)
#     ERROR_HANDLING_SPEC.md
#     LOGGING_SPEC.md
#     PERFORMANCE_SPEC.md         (ARCHITECTURE LOCK - authoritative for Performance First principle)
#     CODING_STANDARD.md          (ARCHITECTURE LOCK - authoritative for Naming Convention)
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.0 -> v1.1) -- Sesi 10, domino dari audit WORKSPACE_SPEC.md
# ------------------------------------------------------------------------------
# W6: Section 9 (Configuration Storage) dan Section 11 (Workspace
# Configuration) diberi catatan disambiguasi eksplisit terhadap
# WORKSPACE_SPEC.md v1.1 -- `Configuration/Workspace/` adalah cache
# kategori pada Merge Chain, BUKAN penyimpanan utama data Workspace.
#
# W7: dicatat sebagai antrian audit penuh terpisah (ditutup Sesi 11 --
# lihat catatan v1.1 -> v1.2 di bawah).
# ==============================================================================
# RECONCILIATION NOTE (v1.1 -> v1.2) -- Sesi 11, Audit Penuh (temuan C1-C9)
# ------------------------------------------------------------------------------
# Audit independen penuh (bukan cuma ke "Depends On" v1.1) menemukan 9 temuan:
#
#   C1. [Domino ke SERVICE_CONTAINER_SPEC.md] Section 11 dokumen itu memakai
#       "CConfig" padahal Section 16-nya sendiri "CConfiguration". Diperbaiki
#       di SERVICE_CONTAINER_SPEC.md v1.1->v1.2, bukan di dokumen ini.
#
#   C2. Section 18 memakai EVT_CONFIG_LOADED/SAVED, padahal EVENT_SYSTEM_
#       SPEC.md Section 7 (katalog resmi) sudah memakai bentuk dasar
#       EVT_CONFIG_LOAD/SAVE. Diperbaiki: dipakai ulang bentuk resmi.
#
#   C3. 6 Event (RESET, BACKUP, RESTORED, IMPORTED, EXPORTED, INVALID) di
#       Section 18 belum terdaftar di EVENT_SYSTEM_SPEC.md Section 7. Domino:
#       ditambahkan additive ke EVENT_SYSTEM_SPEC.md v1.5->v1.6.
#
#   C4. Section 6 tidak pernah menyebut Service Container Access Pattern
#       (IConfiguration, Register/Resolve, Service Lifecycle) walau
#       Configuration is Core Service PERTAMA yang diregistrasi
#       (SERVICE_CONTAINER_SPEC.md Section 13). Diperbaiki: Section 6
#       ditulis ulang dengan pattern ini secara eksplisit.
#
#   C5. Section 8 (Configuration Contract) mendefinisikan field sendiri
#       tanpa pernah terdaftar di DATA_CONTRACT_SPEC.md walau dokumen itu
#       adalah dependency resmi. Domino: DATA_CONTRACT_SPEC.md v1.3->v1.4,
#       Section 21 (CONFIGURATION CONTRACT) baru berisi SConfigEntry.
#       Section 8 dokumen ini diberi referensi silang.
#
#   C6. Section 7 (Configuration Lifecycle) tidak pernah dikaitkan dengan
#       Global Application State STATE_MACHINE_SPEC.md (LOADING_
#       CONFIGURATION -> LOADING_SERVICES -> LOADING_PLUGINS ->
#       LOADING_WORKSPACE), dan berpotensi circular dependency dengan
#       proses Load Workspace milik CWorkspaceManager (WORKSPACE_SPEC.md).
#       Diperbaiki: Section 7 ditulis ulang dengan pemetaan eksplisit +
#       resolusi circular dependency (Configuration Service subscribe ke
#       EVT_WORKSPACE_LOAD untuk re-merge kategori Workspace, bukan
#       menunggu Workspace aktif sebelum Service lain boleh Ready).
#
#   C7. Naming Convention CODING_STANDARD.md tidak dipakai di seluruh
#       dokumen. Diperbaiki: CConfiguration/IConfiguration/SConfigEntry/
#       ENUM_CONFIG_LAYER/ENUM_CONFIG_CATEGORY ditambahkan.
#
#   C8. [Domino ke THEME_SYSTEM_SPEC.md] THEME_SYSTEM_SPEC.md mencantumkan
#       dokumen ini sebagai dependency tapi tidak pernah memakainya, dan
#       kepemilikan kategori "Theme Configuration" tidak didisambiguasi.
#       Diperbaiki di THEME_SYSTEM_SPEC.md v1.1->v1.2, bukan di dokumen ini.
#
#   C9. Section 25 (Document Status) masih tertulis Version 1.0 padahal
#       header sudah 1.1 sejak Sesi 10. Diperbaiki: disinkronkan ke 1.2.
#
# Status dinaikkan dari "ARCHITECTURE LOCK (belum direview penuh)" menjadi
# ARCHITECTURE LOCK penuh (W7/O8 ditutup).
#
# Keputusan User, Sesi 11.
# ==============================================================================
# RECONCILIATION NOTE (v1.2 -> v1.3) -- Sesi 15, Penutupan Item Terbuka O9
# ------------------------------------------------------------------------------
# O9: Draf awal menambahkan Section 15.B (Developer Mode State Policy).
# Draf ini KEMUDIAN ditemukan cacat pada audit independen Sesi 16 (lihat
# catatan v1.3 -> v1.4 di bawah) -- dipertahankan di riwayat ini apa adanya
# untuk jejak audit, TIDAK lagi berlaku sebagai isi dokumen.
#
# Keputusan User, Sesi 15.
# ==============================================================================
# RECONCILIATION NOTE (v1.3 -> v1.4) -- Sesi 16, Audit Independen atas Sesi 15
# ------------------------------------------------------------------------------
# Audit independen (bukan hanya membaca RECONCILIATION NOTE Sesi 15 itu
# sendiri -- sesuai pelajaran berulang Sesi 7->14) menemukan Section 15.B
# hasil Sesi 15 CACAT pada 6 titik:
#
#   F1. [STRUKTURAL] Penomoran "15.B" adalah satu-satunya section
#       berpenomoran huruf di dokumen ini -- seluruh 25 section lain
#       memakai penomoran sekuensial murni. Diperbaiki: dijadikan Section
#       11 bernomor urut penuh, seluruh section sesudahnya digeser +1
#       (lama 11-25 menjadi baru 12-26).
#
#   F2. [KONTRADIKSI TERSEMBUNYI] Section 12 (Module Configuration) dan
#       Section 15/16 (Runtime Configuration) sudah lama memiliki field/
#       item "Debug Mode" SEBELUM Section 15.B ditambahkan, tanpa
#       penjelasan hubungannya dengan "Developer Mode" (global) yang baru.
#       Diperbaiki: Section 11 baru mendefinisikan "Debug Mode" per-Module
#       sebagai override granular yang HANYA efektif jika Developer Mode
#       global = true. Catatan silang ditambahkan di Section 13 & 17.
#
#   F3. [TIDAK TERINTEGRASI] Section 5 (ENUM_CONFIG_CATEGORY) sudah
#       mencantumkan kategori "Developer Configuration" tanpa pernah
#       dihubungkan ke kebijakan Developer Mode. Diperbaiki: Section 11
#       baru menyatakan CONFIG_FRAMEWORK_DEV_MODE bernaung di kategori ini.
#
#   F4. [TIDAK TERINTEGRASI] Section 10 (Framework Configuration) tidak
#       mencantumkan Developer Mode padahal parameternya adalah Framework-
#       level. Diperbaiki: baris "Developer Mode" ditambahkan ke Section 10.
#
#   F5. [MEKANISME HILANG] Mekanisme propagasi perubahan (Configuration
#       Service + EVT_CONFIG_CHANGED, Event Driven, bukan polling) yang
#       menjadi solusi inti Item Terbuka O9 tidak pernah ditulis di draf
#       Sesi 15. Diperbaiki: dijelaskan eksplisit di Section 11 baru.
#
#   F6. [RISIKO PERFORMA BARU] Draf Sesi 15 mengizinkan "override eksplisit"
#       agar Developer Mode aktif di akun riil -- bertentangan dengan
#       PERFORMANCE_SPEC.md (Performance First) dan TIDAK dapat ditegakkan
#       karena Framework tidak memiliki mekanisme resmi deteksi akun riil
#       vs demo di dokumen manapun. Diperbaiki: mekanisme override dihapus;
#       Developer Mode WAJIB false secara Default, aktivasi selalu manual
#       dan eksplisit oleh User yang menjalankan Framework.
#
# Dampak: Section 11 (DEVELOPER MODE) ditulis ulang sebagai section
# mandiri, Section 12-25 lama digeser menjadi Section 13-26 (Document
# Status kini Section 26). PERFORMANCE_SPEC.md ditambahkan ke Depends On
# (rujukan Batasan Akun Riil).
#
# Keputusan User, Sesi 16.
# ==============================================================================
# RECONCILIATION NOTE (v1.4 -> v1.5) -- Sesi 17, menutup Temuan 2 (audit
# lintas-dokumen Public API vs Responsibilities)
# ==============================================================================
# Audit independen Sesi 17 menemukan daftar "Responsibilities" Section 6
# (Service Container Access Pattern) berisi istilah bergaya verb bebas
# (Load/Save/Cache/dsb) yang berpotensi disalahartikan sebagai daftar
# method Public API literal, padahal Public API riil lintas-Module terkunci
# pada 10 method resmi API_GUIDELINE.md Section 14. Diperbaiki: catatan
# disambiguasi "Conceptual Responsibility, bukan daftar Public API literal"
# ditambahkan setelah daftar Responsibilities di Section 6, dengan
# cross-reference ke API_GUIDELINE.md Section 14 (yang juga diperbarui
# dengan penjelasan simetris). Perubahan sama diterapkan additive ke 4
# dokumen Core Service lain (WORKSPACE_SPEC.md, OBJECT_REGISTRY_SPEC.md x2,
# PLUGIN_SDK_SPEC.md, SERVICE_CONTAINER_SPEC.md).
#
# CATATAN RETROAKTIF (ditambahkan Sesi 18): entri changelog ini ditulis
# ulang Sesi 18 karena Sesi 17 menaikkan header ke v1.5 TANPA menambahkan
# blok RECONCILIATION NOTE ini -- gap ditemukan pada audit full-sweep Sesi
# 18 (Temuan 6, PROGRESS_LEDGER.md). Isi teknis perbaikan tetap seperti
# tercatat di ledger Sesi 17 (Keputusan User, Sesi 17, Temuan 2/D15), hanya
# jejak changelog dalam dokumen ini yang baru dilengkapi sekarang.
#
# Keputusan User, Sesi 17 (dicatat ulang Sesi 18).
# ==============================================================================


# 1. PURPOSE

Configuration Framework merupakan sistem resmi untuk mengelola
seluruh konfigurasi TradeAssistant Framework.

Tidak diperbolehkan ada Module yang menyimpan konfigurasi sendiri.

Seluruh konfigurasi harus dikelola oleh Configuration Service.

Configuration harus mendukung perubahan tanpa perlu
mengubah source code.


==============================================================================
2. OBJECTIVES
==============================================================================

Configuration Framework harus memenuhi.

• Centralized

• Modular

• Versioned

• Validated

• Hot Reload

• Persistent

• Workspace Aware

• User Friendly

• Extensible

• Enterprise Ready


==============================================================================
3. CONFIGURATION PHILOSOPHY
==============================================================================

Framework mengikuti prinsip.

Default Configuration

↓

Framework Configuration

↓

Workspace Configuration

↓

Module Configuration

↓

Plugin Configuration

↓

User Configuration

↓

Runtime Configuration

↓

Session Configuration

Layer yang lebih bawah dapat melakukan Override
terhadap layer di atas.


==============================================================================
4. CONFIGURATION HIERARCHY (ENUM_CONFIG_LAYER)
==============================================================================

Priority tertinggi.

Session

↓

Runtime

↓

User

↓

Plugin

↓

Module

↓

Workspace

↓

Framework

↓

Default

Jika nilai tidak ditemukan,
Framework mencari ke layer berikutnya.


==============================================================================
5. CONFIGURATION CATEGORY (ENUM_CONFIG_CATEGORY)
==============================================================================

Framework Configuration

Application Configuration

Workspace Configuration

GUI Configuration

Theme Configuration

Drawing Configuration

Chart Configuration

Market Configuration

Trading Configuration

Risk Configuration

Dashboard Configuration

Notification Configuration

Plugin Configuration

AI Configuration

Developer Configuration

Performance Configuration

Security Configuration

Catatan (Sesi 16, F3): kategori "Developer Configuration" di atas adalah
kategori resmi tempat bernaung CONFIG_FRAMEWORK_DEV_MODE dan seluruh
parameter turunan Developer Mode -- lihat Section 11 untuk definisi penuh.


==============================================================================
6. CONFIGURATION SERVICE
==============================================================================

CConfiguration (Core Service, mengimplementasikan interface IConfiguration)
bertanggung jawab.

Load

Save

Validate

Cache

Merge

Override

Reset

Backup

Restore

Export

Import

Migration

Version Check

Catatan: daftar di atas adalah Conceptual Responsibility, bukan daftar

nama Public API literal. Public API CConfiguration yang diekspos

lintas-Module tetap tunduk pada API_GUIDELINE.md Section 14 (LOCK, 10

method resmi) -- lihat catatan Disambiguasi Responsibilities vs Public

API di sana untuk pemetaan dan penjelasan lengkap.

Ketentuan wajib (selaras SERVICE_CONTAINER_SPEC.md):

• CConfiguration WAJIB diregistrasi via Register(Config) SEBELUM Service
  Core lain (SERVICE_CONTAINER_SPEC.md Section 13, STARTUP ORDER --
  Configuration adalah Service PERTAMA yang diregistrasi, mendahului
  Logger sekalipun).

• Module lain TIDAK BOLEH membuat CConfiguration sendiri atau memegang
  referensi Class konkret. Akses HANYA melalui Resolve(IConfiguration).

• CConfiguration mengikuti Service Lifecycle resmi (SERVICE_CONTAINER_
  SPEC.md Section 8), dengan pengecualian: karena diregistrasi sebelum
  Logger, transisi Lifecycle-nya sendiri dicatat ke Bootstrap Log Buffer
  (STATE_MACHINE_SPEC.md Section 12 Rule 5), bukan ke Logger langsung.

CConfiguration is satu-satunya pengelola Configuration.



==============================================================================
7. CONFIGURATION LIFECYCLE
==============================================================================

Startup

↓

Load Default

↓

Load Framework

↓

Load Workspace

↓

Load Module

↓

Load Plugin

↓

Load User

↓

Runtime Override

↓

Running

↓

Save

↓

Shutdown


--------------------------------------------------
CATATAN INTEGRASI STATE MACHINE (selaras STATE_MACHINE_SPEC.md v1.1)
--------------------------------------------------

Pemetaan resmi ke Global Application State:

• LOADING_CONFIGURATION : "Startup" -> "Load Default" -> "Load Framework"
  terjadi di sini. Belum ada Service lain teregistrasi (bahkan Logger
  belum), belum ada Event Bus -- hanya membaca file Default/ dan
  Framework/ mentah ke memori. Dicatat ke Bootstrap Log Buffer.

• LOADING_SERVICES : CConfiguration sendiri sudah aktif sejak
  LOADING_CONFIGURATION (diregistrasi lebih dulu dari Service lain,
  SERVICE_CONTAINER_SPEC.md Section 13), maka pada tahap ini
  CConfiguration hanya melayani Resolve(IConfiguration) dari Service lain
  yang baru diregistrasi (Logger, Diagnostics, Event Bus, dst).

• LOADING_PLUGINS : "Load Plugin" terjadi di sini, setelah Plugin Manager
  diregistrasi.

• LOADING_WORKSPACE : "Load Workspace" dan "Load Module" terjadi di sini.

RESOLUSI CIRCULAR DEPENDENCY: "Load Workspace" pada Lifecycle di atas TIDAK
menunggu CWorkspaceManager selesai memuat data penuh (WORKSPACE_SPEC.md
Section 5, yang juga baru terjadi di State LOADING_WORKSPACE). Urutan
sebenarnya:

  1. CConfiguration memuat nilai override kategori Workspace dari cache
     `Configuration/Workspace/<Workspace ID terakhir aktif>/` (jika ada,
     dari sesi sebelumnya) -- operasi CEPAT, tidak butuh CWorkspaceManager.
  2. CWorkspaceManager memuat data Workspace penuh (Profile + Content).
  3. CWorkspaceManager memancarkan EVT_WORKSPACE_LOAD setelah selesai.
  4. CConfiguration SUBSCRIBE ke EVT_WORKSPACE_LOAD dan me-re-merge
     kategori Workspace begitu Event diterima -- bukan sebaliknya
     (CWorkspaceManager tidak menunggu Configuration).

Dengan pola ini, CConfiguration tidak pernah blocking menunggu Workspace
aktif ditentukan, dan tidak ada Service yang saling menunggu (no deadlock).

"Load Module" pada Lifecycle di atas mengacu ke Module Configuration
(Section 13) untuk Domain Module bisnis, dijalankan setelah kategori
Workspace di-merge, masih di dalam State LOADING_WORKSPACE (belum ada
State global khusus "LOADING_MODULES").



==============================================================================
8. CONFIGURATION CONTRACT (SConfigEntry)
==============================================================================

Setiap Configuration memiliki.

Configuration ID

Category

Version

Owner

Created

Modified

Checksum

Source

Priority

State

Flags

Selaras DATA_CONTRACT_SPEC.md Section 21 (CONFIGURATION CONTRACT) --
SConfigEntry adalah Struct resmi, satu-satunya sumber kebenaran untuk
skema di atas.


==============================================================================
9. CONFIGURATION STORAGE
==============================================================================

Configuration/

├── Framework/

├── Workspace/

├── Module/

├── Plugin/

├── User/

├── Runtime/

├── Session/

└── Backup/


Setiap kategori memiliki folder sendiri.

Catatan Disambiguasi (ditambahkan Sesi 10, audit WORKSPACE_SPEC.md W6):
`Configuration/Workspace/` adalah cache kategori Workspace pada
Configuration Merge Chain (Section 4) — BUKAN penyimpanan utama data
Workspace. Penyimpanan utama data Workspace (SWorkspaceProfile +
SWorkspaceContent) ada di root folder `Workspace/` yang terpisah
(PROJECT_STRUCTURE_SPEC.md Section 30), dikelola oleh CWorkspaceManager
(WORKSPACE_SPEC.md), bukan oleh Configuration Service.


==============================================================================
10. FRAMEWORK CONFIGURATION
==============================================================================

Berisi.

Version

Language

Default Theme

Default Workspace

Performance Target

Logging Level

Error Level

Developer Mode

Cache Policy

Plugin Policy

Security Policy

Catatan (Sesi 16, F4): "Developer Mode" di atas adalah parameter
CONFIG_FRAMEWORK_DEV_MODE -- lihat Section 11 untuk definisi, efek, dan
mekanisme toggle secara penuh. Ditempatkan di sini karena bersifat
Framework-level (bukan per-Module, per-Workspace, atau per-Plugin).


==============================================================================
11. DEVELOPER MODE
==============================================================================

(Ditambahkan Sesi 15 sebagai Section 15.B, ditulis ulang penuh Sesi 16
menutup Item Terbuka O9 -- lihat RECONCILIATION NOTE v1.3->v1.4 di atas
untuk daftar 6 cacat draf sebelumnya yang diperbaiki di sini)

Developer Mode (DM) adalah flag Runtime-level bersifat GLOBAL, disimpan
sebagai parameter boolean CONFIG_FRAMEWORK_DEV_MODE (SConfigEntry, Category
"Developer Configuration" -- Section 5), dikelola sepenuhnya oleh
Configuration Service (Section 6) sebagai bagian Framework Configuration
(Section 10).

Developer Mode BUKAN Service, BUKAN Module, dan TIDAK memiliki folder
Service tersendiri. Ia murni satu nilai Configuration yang dibaca lintas
Layer melalui mekanisme Core Service resmi (FRAMEWORK_SPEC.md Section 9),
sehingga Layer manapun boleh membacanya tanpa pernah melanggar aturan Skip
Layer (FRAMEWORK_SPEC.md Section 6).

--------------------------------------------------
Hubungan dengan Debug Mode per-Module (Section 13) dan Runtime (Section 17)
--------------------------------------------------

Developer Mode adalah master switch level-Framework. Field "Debug Mode"
pada Module Configuration (Section 13) dan item "Debug Mode" pada Runtime
Configuration (Section 17) adalah override GRANULAR per-Module/per-Sesi
yang HANYA berlaku efektif apabila Developer Mode = true. Jika Developer
Mode = false, seluruh Debug Mode per-Module/Runtime diabaikan (tidak
dievaluasi sama sekali oleh Module terkait), terlepas dari nilai
konfigurasinya masing-masing -- mencegah kebocoran overhead Debug ke akun
produksi walau ada Module yang lupa mematikan Debug Mode miliknya sendiri.

--------------------------------------------------
Efek Developer Mode = true
--------------------------------------------------

1. Logger Service (LOGGING_SPEC.md) memproses level TRACE dan DEBUG.
   Developer Mode = false membuang kedua level ini di titik masuk Logger
   itu sendiri (bukan di titik pemanggilan tiap Module), agar Module tidak
   perlu mengecek Developer Mode sendiri-sendiri sebelum memanggil Logger.

2. Diagnostics Service menaikkan frekuensi sampling metrik performa
   (PERFORMANCE_SPEC.md, Section PROFILING) ke mode High-Frequency.

3. Setiap Layer yang memiliki section DEBUGGING/PROFILING/LIVE LOG MONITOR
   pada dokumen spesifikasinya masing-masing (mis. OBJECT_REGISTRY_SPEC.md
   Section 19, GUI_FRAMEWORK_SPEC.md, EVENT_SYSTEM_SPEC.md, STATE_MACHINE_
   SPEC.md, PLUGIN_SDK_SPEC.md, WORKSPACE_SPEC.md, LOGGING_SPEC.md)
   menampilkan panel/data terkait HANYA ketika Developer Mode = true.
   Ketika false, panel tersebut tidak dirender sama sekali (bukan
   disembunyikan lewat CSS/visibility -- mencegah pemrosesan data yang
   tidak ditampilkan).

--------------------------------------------------
Mekanisme Toggle & Propagasi (menutup F5)
--------------------------------------------------

Developer Mode diubah melalui jalur Configuration Service resmi (Section
6) seperti Configuration lain -- TIDAK ADA API toggle khusus di luar jalur
ini. Setiap perubahan nilai memicu EVT_CONFIG_CHANGED (Section 19) dengan
Configuration ID = CONFIG_FRAMEWORK_DEV_MODE. Layer manapun yang perlu
bereaksi (mis. menampilkan/menyembunyikan panel Debug pada GUI, mengubah
frekuensi sampling Diagnostics) WAJIB subscribe Event ini, BUKAN melakukan
polling nilai Configuration secara berkala -- selaras prinsip Event Driven
(FRAMEWORK_SPEC.md Section 3).

--------------------------------------------------
Batasan Akun Riil (menutup F6)
--------------------------------------------------

Developer Mode WAJIB bernilai false secara Default pada Framework
Configuration (Section 10). TIDAK ADA mekanisme override yang mengizinkan
Developer Mode = true secara otomatis pada akun riil -- Framework saat ini
tidak memiliki cara resmi untuk mendeteksi status akun riil vs demo di
dokumen manapun, sehingga izin override semacam itu tidak dapat
diverifikasi maupun ditegakkan secara teknis, dan berisiko membocorkan
overhead Debug (logging TRACE/DEBUG, sampling High-Frequency) ke akun
produksi -- bertentangan dengan PERFORMANCE_SPEC.md (prinsip Performance
First). Aktivasi Developer Mode selalu manual dan eksplisit oleh User yang
menjalankan Framework, tidak pernah otomatis maupun kondisional.


==============================================================================
12. WORKSPACE CONFIGURATION
==============================================================================

Berisi.

Workspace Layout

Chart Layout

Theme

Panel Position

Window Position

Dashboard

Opened Symbol

Opened Timeframe

Drawing Visibility

Module State

Catatan (Sesi 10): daftar di atas adalah kategori nilai override pada
Configuration Merge Chain, bukan skema lengkap. Skema lengkap data
Workspace (SWorkspaceProfile + SWorkspaceContent) adalah otoritas
WORKSPACE_SPEC.md Section 6 & 8 dan DATA_CONTRACT_SPEC.md Section 20.


==============================================================================
13. MODULE CONFIGURATION
==============================================================================

Setiap Module memiliki.

Enabled

Refresh Rate

Cache Size

Performance Mode

Color

Drawing Option

Validation Rule

Debug Mode

Catatan (Sesi 16, F2): "Debug Mode" di atas adalah override per-Module,
HANYA efektif apabila Developer Mode global (Section 11) = true.


==============================================================================
14. PLUGIN CONFIGURATION
==============================================================================

Setiap Plugin memiliki.

Plugin State

Permission

Dependency

Custom Setting

Version

Author

Compatibility

License


==============================================================================
15. USER CONFIGURATION
==============================================================================

Berisi.

Username

Language

Theme

Shortcut

Notification

Risk Profile

Favorite Symbol

Favorite Timeframe

UI Preference

Accessibility


==============================================================================
16. RUNTIME CONFIGURATION
==============================================================================

Runtime digunakan untuk.

Temporary Setting

Optimization

Replay

Backtesting

Performance Override

Debug Mode

Session Variable


Runtime tidak disimpan permanen.

Catatan (Sesi 16, F2): "Debug Mode" di atas adalah override per-Sesi,
HANYA efektif apabila Developer Mode global (Section 11) = true.


==============================================================================
17. HOT RELOAD
==============================================================================

Configuration mendukung.

Reload Module

Reload Theme

Reload Dashboard

Reload Workspace

Reload Plugin

Reload Runtime

Reload Language


Restart Framework tidak diperlukan.


==============================================================================
18. CONFIGURATION VALIDATION
==============================================================================

Semua Configuration harus divalidasi.

Type

Version

Range

Required Field

Dependency

Compatibility

Checksum

Permission


Configuration tidak valid ditolak.


==============================================================================
19. CONFIGURATION EVENTS
==============================================================================

EVT_CONFIG_LOAD

EVT_CONFIG_SAVE

EVT_CONFIG_CHANGED

EVT_CONFIG_RESET

EVT_CONFIG_BACKUP

EVT_CONFIG_RESTORED

EVT_CONFIG_IMPORTED

EVT_CONFIG_EXPORTED

EVT_CONFIG_INVALID


Semua perubahan menghasilkan Event. Seluruh Event di atas terdaftar resmi
di EVENT_SYSTEM_SPEC.md Section 7 (grup Configuration Event).

Catatan Naming (memperbaiki C2, Sesi 11): EVT_CONFIG_LOAD dan
EVT_CONFIG_SAVE memakai bentuk dasar (bukan LOADED/SAVED) agar konsisten
dengan EVENT_SYSTEM_SPEC.md Section 7 dan STATE_MACHINE_SPEC.md.

Catatan (Sesi 16): EVT_CONFIG_CHANGED adalah Event resmi yang wajib
disubscribe Layer manapun yang bereaksi terhadap perubahan Developer Mode
(Section 11).


==============================================================================
20. CONFIGURATION CACHE
==============================================================================

Framework mendukung.

Memory Cache

Disk Cache

Workspace Cache

Module Cache

Plugin Cache

Configuration Lookup

O(1)


==============================================================================
21. IMPORT / EXPORT
==============================================================================

Configuration dapat.

Export

↓

Configuration Package

↓

Import

↓

Validation

↓

Merge

↓

Apply


Import tidak boleh menimpa tanpa konfirmasi.


==============================================================================
22. BACKUP & RECOVERY
==============================================================================

Framework membuat.

Automatic Backup

Manual Backup

Version Backup

Workspace Backup

Plugin Backup

Recovery Point


Recovery harus dapat dilakukan kapan saja.


==============================================================================
23. CONFIGURATION RULES
==============================================================================

Rule 1

Tidak boleh Hardcoded Configuration.

--------------------------------------------------

Rule 2

Seluruh Module menggunakan Configuration Service.

--------------------------------------------------

Rule 3

Configuration harus Versioned.

--------------------------------------------------

Rule 4

Configuration wajib tervalidasi.

--------------------------------------------------

Rule 5

Runtime Configuration tidak disimpan permanen.

--------------------------------------------------

Rule 6

Workspace Override diperbolehkan.

--------------------------------------------------

Rule 7

Plugin tidak boleh mengubah Framework Configuration.

--------------------------------------------------

Rule 8

Configuration wajib dapat di-Backup.

--------------------------------------------------

Rule 9

Developer Mode wajib false secara Default; aktivasi selalu manual dan
eksplisit oleh User, tidak pernah otomatis (Section 11).


==============================================================================
24. PERFORMANCE TARGET
==============================================================================

Configuration Load

< 100 ms

Configuration Save

< 100 ms

Lookup

O(1)

Reload

Incremental

Validation

Background


Framework tidak boleh Freeze.


==============================================================================
25. FUTURE EXTENSION
==============================================================================

Cloud Configuration

Configuration Sync

Profile Manager

Configuration Marketplace

Configuration Encryption

Version Migration

AI Configuration Optimizer

Live Configuration Sharing

Multi Device Sync

Enterprise Policy Manager


==============================================================================
26. DOCUMENT STATUS
==============================================================================

Version

1.4

Status

ARCHITECTURE LOCK

Direview dan direconciled penuh pada Sesi 11 (C1-C9). Diperbarui ke v1.3
pada Sesi 15 (draf awal Developer Mode, O9). Diperbaiki ke v1.4 pada Sesi
16 setelah audit independen menemukan 6 cacat struktural/integrasi pada
draf Sesi 15 (F1-F6) -- Developer Mode kini Section 11 bernomor urut
penuh, terintegrasi ke Section 5/10/13/17/19/23.

Configuration Specification merupakan standar resmi
pengelolaan seluruh konfigurasi TradeAssistant Framework.

Seluruh Module, Service, GUI, Drawing Engine,
Trade Engine, Dashboard, Plugin, dan AI wajib
menggunakan Configuration Service (Resolve(IConfiguration)).

Tidak diperbolehkan membuat sistem konfigurasi
di luar spesifikasi ini tanpa Architecture Review.
