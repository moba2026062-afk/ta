# ==============================================================================
# TradeAssistant Framework Specification
# ==============================================================================
#
# Document : STATE_MACHINE_SPEC.md
# Project  : TradeAssistant Framework
# Version  : 1.2 (RECONCILED, ARCHITECTURE LOCK)
# Status   : ARCHITECTURE LOCK
#
# Depends On :
#     FRAMEWORK_SPEC.md           (ARCHITECTURE LOCK - authoritative for Layer)
#     EVENT_SYSTEM_SPEC.md        (ARCHITECTURE LOCK - authoritative for Event Catalog)
#     SERVICE_CONTAINER_SPEC.md   (ARCHITECTURE LOCK - authoritative for Startup/Shutdown Order)
#     LOGGING_SPEC.md             (ARCHITECTURE LOCK - authoritative for Log Level)
#     ERROR_HANDLING_SPEC.md      (ARCHITECTURE LOCK - authoritative for Error Severity)
#     PROJECT_STRUCTURE_SPEC.md   (ARCHITECTURE LOCK - authoritative for Directory)
#     PLUGIN_SDK_SPEC.md          (ARCHITECTURE LOCK - authoritative for Plugin Lifecycle)
#     PERFORMANCE_SPEC.md         (ARCHITECTURE LOCK - authoritative for Startup Budget)
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.0 -> v1.1)
# ------------------------------------------------------------------------------
# Audit Sesi 3 menemukan 4 konflik antara STATE_MACHINE_SPEC.md v1.0 (DRAFT)
# dengan dokumen ARCHITECTURE LOCK lain. Diperbaiki sebagai berikut:
#
#   S1. Section 8 (STATE EVENTS) sebelumnya mendefinisikan Event baru sendiri
#       (EVT_APP_BOOT, EVT_APP_INITIALIZING, EVT_APP_RUNNING, EVT_APP_PAUSED,
#       EVT_APP_SAVING, EVT_APP_SHUTDOWN, EVT_APP_TERMINATED) yang tidak ada
#       di EVENT_SYSTEM_SPEC.md Section 7 (Application Event, ARCHITECTURE
#       LOCK). Ditulis ulang total: memakai ulang 6 Event Application yang
#       sudah terdaftar (EVT_APP_START, EVT_APP_READY, EVT_APP_PAUSE,
#       EVT_APP_RESUME, EVT_APP_STOP, EVT_APP_EXIT) ditambah Event domain
#       lain yang sudah ada (EVT_CONFIG_LOAD, EVT_WORKSPACE_LOAD,
#       EVT_WORKSPACE_SAVE, EVT_CONFIG_SAVE, EVT_ERROR). State internal
#       murni (BOOT, INITIALIZING, LOADING_SERVICES, LOADING_PLUGINS) tidak
#       lagi dipaksa memiliki Event dedicated; cukup dicatat di Logger
#       (lihat S4). Tidak ada satupun Event baru ditambahkan ke
#       EVENT_SYSTEM_SPEC.md.
#
#   S2. State ERROR dipakai di Section 11 (Failure Handling) tanpa pernah
#       terdaftar resmi di Section 4/5. Ditambahkan sebagai State ke-13,
#       lengkap dengan deskripsi, Event (EVT_ERROR, sudah ada di
#       EVENT_SYSTEM_SPEC.md System Event), dan jalur transisi masuk/keluar
#       di Section 6 & 7. Section 11 ditulis ulang agar seluruh jalur
#       kegagalan (Startup maupun Service Core saat RUNNING) konsisten
#       melalui ERROR, bukan sebagian melompat langsung ke SHUTDOWN.
#
#   S3. Urutan internal LOADING_SERVICES tidak sama dengan SERVICE_
#       CONTAINER_SPEC.md Section 13 (STARTUP ORDER, ARCHITECTURE LOCK,
#       "Urutan Startup tidak boleh diubah"), dan Workspace/Theme muncul
#       dua kali (sebagai registrasi Service di LOADING_SERVICES, dan
#       sebagai data di LOADING_WORKSPACE) tanpa disambiguasi. Urutan
#       LOADING_SERVICES disamakan persis dengan Section 13. Ditambahkan
#       catatan eksplisit: LOADING_SERVICES = registrasi Service kosong
#       (termasuk Workspace Service dan Theme Service sebagai wadah
#       kosong), LOADING_WORKSPACE = memuat data ke dalam Service yang
#       sudah teregistrasi tersebut (Layout, Profile, Theme aktif, Chart
#       Setting, User Preference).
#
#   S4. Rule 5 ("State harus tercatat di Logger") tidak dapat dipenuhi
#       secara harfiah untuk BOOT, INITIALIZING, dan LOADING_CONFIGURATION,
#       karena Logger Service sendiri baru diregistrasikan pada
#       LOADING_SERVICES (Section 5, sesuai SERVICE_CONTAINER_SPEC.md
#       Section 13). Ditambahkan Bootstrap Log Buffer: 3 State pertama
#       dicatat ke buffer sementara di memory, di-flush ke Logger begitu
#       Logger selesai diregistrasikan. Level Log per State turut
#       ditentukan mengikuti 8 Level LOGGING_SPEC.md Section 5.
#
# Karena seluruh dependency (FRAMEWORK_SPEC, EVENT_SYSTEM_SPEC,
# SERVICE_CONTAINER_SPEC) berstatus LOCK dan audit tidak menemukan konflik
# lebih lanjut setelah S1-S4 diperbaiki, status dinaikkan dari DRAFT
# menjadi ARCHITECTURE LOCK.
# ==============================================================================
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.1 -> v1.2) -- Sesi 13
# ------------------------------------------------------------------------------
# Ditemukan saat audit PERFORMANCE_SPEC.md (PROGRESS_LEDGER.md Section 2,
# Sesi 13, temuan PF3): PERFORMANCE_SPEC.md menetapkan Application Startup
# < 2 Detik total, tapi juga menetapkan Plugin Initialize < 100ms/Plugin
# dengan target 100+ Plugin -- kontradiksi matematis jika seluruh Plugin
# di-Initialize penuh saat Startup. Diverifikasi: dokumen ini SUDAH
# mengantisipasi pemisahan ini sejak Sesi 3 (Section 5, LOADING_PLUGINS:
# "Plugin didaftarkan. Plugin belum dijalankan."), namun tidak pernah
# ditegaskan eksplisit bahwa pemisahan ini SENGAJA dirancang untuk
# menghindari kontradiksi Startup Budget. Section 5 (LOADING_PLUGINS)
# ditambah catatan eksplisit: tahap ini HANYA Discover+Validate+Register
# (ringan, bagian window Startup 2 detik); Initialize() penuh per-Plugin
# (berat, hingga 100ms/Plugin) berjalan Async/On-Demand SETELAH
# Application Ready, tidak menghambat Startup. Lihat PERFORMANCE_SPEC.md
# v1.1 Section 6 dan PLUGIN_SDK_SPEC.md v1.2 Section 6 untuk detail
# lengkap resolusi PF3.
#
# Keputusan User, Sesi 13.
# ==============================================================================

# 1. PURPOSE

State Machine bertanggung jawab mengendalikan seluruh Lifecycle Framework.

Framework hanya boleh berada pada satu State dalam satu waktu.

Seluruh Module wajib mengetahui State Framework sebelum melakukan pekerjaan.

Tidak diperbolehkan menjalankan Module pada State yang tidak sesuai.


==============================================================================
2. OBJECTIVES
==============================================================================

State Machine harus memenuhi syarat berikut.

• Deterministic

• Predictable

• Easy Debugging

• Safe Startup

• Safe Shutdown

• Prevent Invalid Transition

• High Reliability

• Centralized Lifecycle Control


==============================================================================
3. HIGH LEVEL ARCHITECTURE
==============================================================================

Application

↓

State Machine

↓

Current State

↓

Allowed Transition

↓

Module Execution


Seluruh Framework mengikuti State Machine.

Tidak ada Module yang boleh mengatur State sendiri.


==============================================================================
4. FRAMEWORK STATES
==============================================================================

BOOT

↓

INITIALIZING

↓

LOADING_CONFIGURATION

↓

LOADING_SERVICES

↓

LOADING_PLUGINS

↓

LOADING_WORKSPACE

↓

READY

↓

RUNNING

↓

PAUSED

↓

SAVING

↓

SHUTDOWN

↓

TERMINATED


State di atas merupakan urutan standar Framework (Happy Path).

Selain 12 State di atas, terdapat 1 State tambahan di luar Happy Path:

ERROR

ERROR dapat dimasuki dari State manapun pada fase Startup (INITIALIZING
sampai LOADING_WORKSPACE) maupun dari RUNNING/PAUSED/SAVING apabila
terjadi kegagalan Service Core (lihat Section 11).


==============================================================================
5. STATE DESCRIPTION
==============================================================================

--------------------------------------------------
BOOT
--------------------------------------------------

Framework baru dibuat.

Belum ada Service.

Belum ada Module.

Belum ada Config.

Logger belum tersedia. Pencatatan menggunakan Bootstrap Log Buffer
(lihat Section 12 Rule 5).


--------------------------------------------------
INITIALIZING
--------------------------------------------------

Framework mulai melakukan inisialisasi.

Belum ada Module yang boleh berjalan.

Logger belum tersedia. Pencatatan menggunakan Bootstrap Log Buffer.


--------------------------------------------------
LOADING_CONFIGURATION
--------------------------------------------------

Configuration dimuat.

Belum ada Event Bus. Belum ada GUI. Belum ada Trading.

Logger belum tersedia. Pencatatan menggunakan Bootstrap Log Buffer.

Event: EVT_CONFIG_LOAD (sudah terdaftar di EVENT_SYSTEM_SPEC.md, tidak
dipancarkan ke Module lain karena Event Bus belum aktif; dicatat ke
Bootstrap Log Buffer saja).


--------------------------------------------------
LOADING_SERVICES
--------------------------------------------------

Core Service diregistrasikan dalam urutan berikut, persis mengikuti
SERVICE_CONTAINER_SPEC.md Section 13 (STARTUP ORDER):

Logger

↓

Diagnostics

↓

Event Bus

↓

Scheduler

↓

Object Registry

↓

Workspace (registrasi wadah kosong, belum ada data)

↓

Theme (registrasi wadah kosong, belum ada data)

Begitu Logger selesai diregistrasikan, Bootstrap Log Buffer di-flush.

State ini tidak memiliki Event dedicated (internal orchestration).
Setiap Service yang berhasil diregistrasikan dicatat ke Logger level
INFO.


--------------------------------------------------
LOADING_PLUGINS
--------------------------------------------------

Plugin Manager diregistrasikan (sesuai SERVICE_CONTAINER_SPEC.md
Section 13, tahap setelah Theme).

Plugin didaftarkan. Plugin belum dijalankan.

Catatan Startup Budget (PF3, Sesi 13): tahap ini HANYA mencakup Discover +
Validate + Register (baca Manifest, cek Dependency/Version -- ringan,
termasuk dalam window Application Startup < 2 Detik, PERFORMANCE_SPEC.md
Section 4). Initialize() penuh per-Plugin (berat, hingga 100ms/Plugin,
PERFORMANCE_SPEC.md Section 6 & PLUGIN_SDK_SPEC.md Section 18) SENGAJA
TIDAK dijalankan di sini -- baru dieksekusi Async/On-Demand setelah
Application Ready (lihat PLUGIN_SDK_SPEC.md Section 6, Plugin Lifecycle:
Register -> Initialize terpisah dari Startup State Machine).

State ini tidak memiliki Event dedicated. Katalog Event khusus Plugin
sudah ditentukan di PLUGIN_SDK_SPEC.md Section 12 (ARCHITECTURE LOCK
sejak Sesi 12, grup "Plugin Event" 11 Event, EVENT_SYSTEM_SPEC.md
Section 7) -- referensi "masih DRAFT" di versi dokumen ini sebelumnya
sudah usang, diperbaiki Sesi 13.


--------------------------------------------------
LOADING_WORKSPACE
--------------------------------------------------

Data dimuat ke dalam Service yang sudah diregistrasikan pada
LOADING_SERVICES:

Layout GUI.

Profile.

Theme aktif (skin yang dipilih User, dimuat ke dalam Theme Service
yang wadahnya sudah diregistrasikan sebelumnya).

Chart Setting.

User Preference.

Event: EVT_WORKSPACE_LOAD (sudah terdaftar di EVENT_SYSTEM_SPEC.md).


--------------------------------------------------
READY
--------------------------------------------------

Seluruh Core sudah siap.

Framework menunggu perintah RUN.

Event: EVT_APP_READY.


--------------------------------------------------
RUNNING
--------------------------------------------------

Framework aktif.

Tick diproses.

GUI aktif.

Drawing aktif.

Signal aktif.

Trading aktif.

Event: EVT_APP_START (saat masuk pertama kali dari READY) atau
EVT_APP_RESUME (saat masuk kembali dari PAUSED).


--------------------------------------------------
PAUSED
--------------------------------------------------

Framework tetap hidup.

Namun Trading dihentikan.

Scheduler dapat tetap berjalan.

GUI tetap aktif.

Event: EVT_APP_PAUSE.


--------------------------------------------------
SAVING
--------------------------------------------------

Workspace disimpan.

Configuration disimpan.

Plugin menyimpan data.

Log di-flush.

Event: EVT_WORKSPACE_SAVE dan EVT_CONFIG_SAVE (keduanya sudah terdaftar
di EVENT_SYSTEM_SPEC.md, dipancarkan berurutan).


--------------------------------------------------
SHUTDOWN
--------------------------------------------------

Framework mulai dimatikan.

Service dihentikan mengikuti SERVICE_CONTAINER_SPEC.md Section 14
(SHUTDOWN ORDER).

Plugin dihentikan.

Queue dikosongkan.

Event: EVT_APP_STOP.


--------------------------------------------------
TERMINATED
--------------------------------------------------

Seluruh Resource dibebaskan.

Framework selesai.

Event: EVT_APP_EXIT.


--------------------------------------------------
ERROR
--------------------------------------------------

Framework gagal melanjutkan Lifecycle normal akibat kegagalan Startup
atau kegagalan Service Core saat RUNNING/PAUSED/SAVING (lihat Section
11 FAILURE HANDLING untuk kriteria kegagalan, mengikuti klasifikasi
Severity di ERROR_HANDLING_SPEC.md: CRITICAL atau FATAL).

Tidak ada Module yang dijalankan pada State ini selain proses menuju
SHUTDOWN.

Event: EVT_ERROR (sudah terdaftar di EVENT_SYSTEM_SPEC.md System
Event).

Log wajib level ERROR atau lebih tinggi (CRITICAL/FATAL sesuai
klasifikasi asal kegagalan).


==============================================================================
6. STATE TRANSITION
==============================================================================

Happy Path.

BOOT

↓

INITIALIZING

↓

LOADING_CONFIGURATION

↓

LOADING_SERVICES

↓

LOADING_PLUGINS

↓

LOADING_WORKSPACE

↓

READY

↓

RUNNING

↓

PAUSED

↓

RUNNING

↓

SAVING

↓

RUNNING (kembali aktif setelah Save selesai) atau SHUTDOWN (jika User
memilih keluar)

↓

SHUTDOWN

↓

TERMINATED


Jalur Kegagalan (lihat Section 11).

INITIALIZING / LOADING_CONFIGURATION / LOADING_SERVICES /
LOADING_PLUGINS / LOADING_WORKSPACE

↓

ERROR

↓

SHUTDOWN

↓

TERMINATED


RUNNING / PAUSED / SAVING

↓

ERROR (hanya jika kegagalan berklasifikasi CRITICAL/FATAL)

↓

SHUTDOWN

↓

TERMINATED


Tidak boleh melompati State.


==============================================================================
7. INVALID TRANSITION
==============================================================================

Contoh yang tidak diperbolehkan.

BOOT

↓

RUNNING


READY

↓

SHUTDOWN


PAUSED

↓

BOOT


TERMINATED

↓

RUNNING


ERROR

↓

RUNNING


ERROR

↓

READY


Semua Invalid Transition wajib ditolak dan dicatat ke Logger level
WARNING (lihat Section 12 Rule 5).


==============================================================================
8. STATE EVENTS
==============================================================================

Tabel berikut memetakan State ke Event. Seluruh Event yang dipakai
sudah terdaftar di EVENT_SYSTEM_SPEC.md (ARCHITECTURE LOCK); dokumen
ini tidak mendefinisikan Event baru.

BOOT

↓

(tidak ada Event, Event Bus belum aktif; Bootstrap Log Buffer saja)


INITIALIZING

↓

(tidak ada Event, Event Bus belum aktif; Bootstrap Log Buffer saja)


LOADING_CONFIGURATION

↓

EVT_CONFIG_LOAD


LOADING_SERVICES

↓

(tidak ada Event dedicated, internal orchestration; log per Service)


LOADING_PLUGINS

↓

(tidak ada Event dedicated, katalog Plugin Event menyusul di
PLUGIN_SDK_SPEC.md)


LOADING_WORKSPACE

↓

EVT_WORKSPACE_LOAD


READY

↓

EVT_APP_READY


RUNNING (dari READY)

↓

EVT_APP_START


RUNNING (dari PAUSED)

↓

EVT_APP_RESUME


PAUSED

↓

EVT_APP_PAUSE


SAVING

↓

EVT_WORKSPACE_SAVE, EVT_CONFIG_SAVE


SHUTDOWN

↓

EVT_APP_STOP


TERMINATED

↓

EVT_APP_EXIT


ERROR

↓

EVT_ERROR


State tanpa Event dedicated tetap wajib dicatat ke Logger (lihat
Section 12 Rule 5). Kewajiban "seluruh perubahan State menghasilkan
Event" berlaku hanya untuk State yang memiliki Event terdaftar di atas.


==============================================================================
9. MODULE BEHAVIOR
==============================================================================

Module wajib memeriksa State sebelum bekerja.

Contoh.

RUNNING

↓

Signal Engine aktif


PAUSED

↓

Signal Engine berhenti


READY

↓

Menunggu


SHUTDOWN

↓

Release Resource


Module tidak boleh mengabaikan State.


==============================================================================
10. STATE AUTHORITY
==============================================================================

Hanya Application Layer yang berhak mengubah State (selaras
FRAMEWORK_SPEC.md Section 5, definisi Layer Application).

Module lain hanya boleh membaca State.

Tidak boleh ada Module yang mengubah State Framework.


==============================================================================
11. FAILURE HANDLING
==============================================================================

Seluruh jalur kegagalan wajib melalui State ERROR sebelum SHUTDOWN.
Tidak ada jalur kegagalan yang melompat langsung dari State manapun ke
SHUTDOWN tanpa singgah di ERROR.

--------------------------------------------------
Apabila Startup gagal
--------------------------------------------------

Berlaku untuk kegagalan pada INITIALIZING, LOADING_CONFIGURATION,
LOADING_SERVICES, LOADING_PLUGINS, atau LOADING_WORKSPACE.

<State saat gagal>

↓

ERROR

↓

SHUTDOWN

↓

TERMINATED


--------------------------------------------------
Apabila Plugin gagal
--------------------------------------------------

Plugin dinonaktifkan.

Framework tetap berjalan jika memungkinkan (tidak masuk ERROR;
kegagalan Plugin bersifat isolated, bukan kegagalan Framework).


--------------------------------------------------
Apabila Service Core gagal saat RUNNING / PAUSED / SAVING
--------------------------------------------------

Diklasifikasikan mengikuti Severity ERROR_HANDLING_SPEC.md:

WARNING/ERROR (recoverable) → Framework tetap di State semula, Recovery
dicoba dahulu (lihat Section 13 RECOVERY dan ERROR_HANDLING_SPEC.md
Section "Recovery wajib dicoba sebelum Shutdown").

CRITICAL/FATAL (tidak recoverable) →

RUNNING / PAUSED / SAVING

↓

ERROR

↓

SHUTDOWN

↓

TERMINATED


==============================================================================
12. STATE RULES
==============================================================================

Rule 1

Satu waktu hanya satu State aktif.

--------------------------------------------------

Rule 2

Transition harus valid.

--------------------------------------------------

Rule 3

Transition ke State yang memiliki Event terdaftar (Section 8) wajib
menghasilkan Event tersebut. Transition ke State tanpa Event terdaftar
tidak menghasilkan Event, namun tetap wajib dicatat ke Logger (Rule 5).

--------------------------------------------------

Rule 4

State tidak boleh berubah sendiri.

--------------------------------------------------

Rule 5

State harus tercatat di Logger, dengan Level mengikuti LOGGING_SPEC.md
Section 5 (8 Level):

BOOT, INITIALIZING, LOADING_CONFIGURATION → Level INFO, ditulis ke
Bootstrap Log Buffer (Logger belum tersedia), di-flush begitu Logger
selesai diregistrasikan pada LOADING_SERVICES.

LOADING_SERVICES, LOADING_PLUGINS, LOADING_WORKSPACE, READY, RUNNING,
PAUSED, SAVING, SHUTDOWN, TERMINATED → Level INFO.

Invalid Transition yang ditolak (Section 7) → Level WARNING.

Masuk ke State ERROR → Level ERROR, CRITICAL, atau FATAL mengikuti
klasifikasi Severity asal kegagalan (ERROR_HANDLING_SPEC.md).

--------------------------------------------------

Rule 6

State harus dapat ditampilkan di Diagnostics.


==============================================================================
13. RECOVERY
==============================================================================

Framework mendukung Recovery berikut.

RUNNING

↓

PAUSED

↓

RUNNING


RUNNING

↓

SAVING

↓

RUNNING


Kegagalan Service Core berklasifikasi WARNING/ERROR (recoverable, lihat
Section 11) dicoba Recovery di State semula tanpa masuk ERROR.

Framework tidak mendukung Recovery dari ERROR maupun TERMINATED.


==============================================================================
14. DEBUGGING
==============================================================================

Developer Mode harus menampilkan.

Current State

Previous State

Next State

Transition Time

Transition Count

Failed Transition

Last Error

Startup Duration

Shutdown Duration


==============================================================================
15. PERFORMANCE TARGET
==============================================================================

State Transition

< 1 ms

State Validation

O(1)

Current State Lookup

O(1)

State History

Ring Buffer


==============================================================================
16. FUTURE EXTENSION
==============================================================================

Maintenance Mode

Safe Mode

Replay Mode

Backtest Mode

Optimization Mode

Remote Control Mode

Cloud Session


Seluruh Extension harus mengikuti State Machine yang sama.


==============================================================================
17. DOCUMENT STATUS
==============================================================================

Version

1.1 (RECONCILED, ARCHITECTURE LOCK)

Status

ARCHITECTURE LOCK


State Machine merupakan satu-satunya mekanisme resmi untuk mengendalikan
Lifecycle Framework.

Seluruh Module wajib mengikuti State Machine ini.

Tidak diperbolehkan membuat Lifecycle sendiri di luar State Machine.
