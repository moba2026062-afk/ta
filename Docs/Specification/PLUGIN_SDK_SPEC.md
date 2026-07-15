# ==============================================================================
# TradeAssistant Framework Specification
# ==============================================================================
#
# Document : PLUGIN_SDK_SPEC.md
# Project  : TradeAssistant Framework
# Version  : 1.3 (RECONCILED, ARCHITECTURE LOCK)
# Status   : ARCHITECTURE LOCK
#
# Depends On :
#     FRAMEWORK_SPEC.md           (ARCHITECTURE LOCK - authoritative for Layer)
#     EVENT_SYSTEM_SPEC.md        (ARCHITECTURE LOCK - authoritative for Event Catalog)
#     SERVICE_CONTAINER_SPEC.md   (ARCHITECTURE LOCK - authoritative for Core/Optional Service)
#     STATE_MACHINE_SPEC.md       (ARCHITECTURE LOCK - authoritative for LOADING_PLUGINS)
#     GUI_FRAMEWORK_SPEC.md
#     DRAW_ENGINE_SPEC.md
#     OBJECT_REGISTRY_SPEC.md
#     WORKSPACE_SPEC.md
#     DATA_CONTRACT_SPEC.md       (ARCHITECTURE LOCK - authoritative for Plugin Contract)
#     ERROR_HANDLING_SPEC.md      (ARCHITECTURE LOCK - authoritative for Error Code PLUGIN-XXX)
#     CODING_STANDARD.md          (ARCHITECTURE LOCK - authoritative for Interface Naming)
#     PROJECT_STRUCTURE_SPEC.md   (ARCHITECTURE LOCK - authoritative for Plugins/ folder)
#     PERFORMANCE_SPEC.md         (ARCHITECTURE LOCK - authoritative for Startup Budget)
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.0 -> v1.1) -- Sesi 12, audit penuh (Temuan P1-P8)
# ------------------------------------------------------------------------------
# Metodologi: verifikasi silang penuh ke seluruh dokumen terkait (bukan hanya
# 8 Depends On v1.0), sesuai pelajaran Sesi 7->11.
#
# P1 [KRITIS] Section 12 (11 Event Plugin) tidak terdaftar di EVENT_SYSTEM_
# SPEC.md Section 7. Diperbaiki: domino-added ke EVENT_SYSTEM_SPEC.md v1.7
# Section 7 (grup baru "Plugin Event"). Section 12 di bawah ditulis ulang
# agar merujuk eksplisit ke katalog resmi tersebut.
#
# P2 [KRITIS] SERVICE_CONTAINER_SPEC.md mengklasifikasikan "Plugin Service"
# sebagai Optional (Section 7) padahal Startup/Shutdown Order (Section 8/14)
# menempatkan Plugin Manager sebagai tahap tetap wajib. Diperbaiki:
# SERVICE_CONTAINER_SPEC.md v1.3 mendisambiguasi Plugin Manager (Core,
# ditambahkan ke Section 6) vs Plugin Instance Service (Optional, Section 7,
# milik masing-masing Plugin). Section 8 di bawah ditulis ulang selaras.
#
# P3 [TINGGI] SERVICE_CONTAINER_SPEC.md Section 15 Rule 4 memberi Plugin
# Manager privilese Register Service saat Runtime, tapi mekanismenya tidak
# pernah dijelaskan di sini. Diperbaiki: Section 8 & 11 di bawah menjelaskan
# Plugin Manager sebagai satu-satunya perantara registrasi Plugin Instance
# Service; Plugin sendiri tidak pernah memanggil Service Container langsung.
#
# P4 [TINGGI] DATA_CONTRACT_SPEC.md Section 22 (LOCK) sudah punya field
# "Permission" sebagai data resmi, sementara Section 19 (di bawah) menaruh
# "Plugin Permission System" di FUTURE EXTENSION. Diperbaiki: field/slot
# data Permission memang sudah ada (DATA_CONTRACT_SPEC.md v1.5
# SPluginRuntime), tapi ENFORCEMENT/UI Permission System tetap Future
# Extension -- disambiguasi ditambahkan di Section 14 & 19.
#
# P5 [SEDANG-TINGGI] Field Section 9 (Manifest) tidak sinkron dengan
# DATA_CONTRACT_SPEC.md Section 22 (field "SDK Version" dipakai Section 16
# tapi tidak ada di Manifest). Diperbaiki: "SDK Version" ditambahkan
# additive ke Section 9; DATA_CONTRACT_SPEC.md v1.5 Section 22 dipecah
# SPluginManifest/SPluginRuntime selaras Section 9 ini.
#
# P6 [SEDANG] Section 12 tidak mengaitkan EVT_PLUGIN_ERROR ke Error Code
# resmi ERROR_HANDLING_SPEC.md Section 4 & 8 (kategori "Plugin Error",
# format PLUGIN-XXX). Diperbaiki: referensi ditambahkan ke Section 12.
#
# P7 [SEDANG] Section 7 tidak memberi nama resmi Interface (konvensi
# prefix "I" -- CODING_STANDARD.md Section 7: ITrendEngine, ILogger,
# IEventBus). Diperbaiki: Interface diberi nama resmi IPlugin.
#
# P8 [RENDAH] Section 5 (Plugin Components) tidak dipetakan ke struktur
# folder fisik PROJECT_STRUCTURE_SPEC.md Section 17 (12_Plugins/). Section
# baru 21 (PROJECT STRUCTURE MAPPING) ditambahkan untuk menutup ini.
#
# Keputusan User, Sesi 12.
# ==============================================================================
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.1 -> v1.2) -- Sesi 13
# ------------------------------------------------------------------------------
# Ditemukan saat audit PERFORMANCE_SPEC.md (PROGRESS_LEDGER.md Section 2,
# Sesi 13, temuan PF3): Section 18 (PERFORMANCE TARGET, "Plugin Load
# < 100 ms") tidak pernah menjelaskan APAKAH "Load" ini bagian dari
# Application Startup (< 2 Detik, PERFORMANCE_SPEC.md Section 4) atau
# proses terpisah -- ambigu, berpotensi kontradiksi matematis jika 100+
# Plugin (Section 11 PERFORMANCE_SPEC.md) di-Load penuh saat Startup.
# Diperbaiki: Section 6 (PLUGIN LIFECYCLE) ditambah catatan eksplisit
# yang memisahkan tahap Register (ringan, bagian Startup, State
# LOADING_PLUGINS) dari Initialize (berat, hingga 100ms/Plugin, Async/
# On-Demand SETELAH Application Ready -- tidak menghambat Startup
# Budget). Section 18 ditambah catatan yang menegaskan angka "< 100 ms"
# berlaku untuk Initialize per-Plugin secara individual/paralel, BUKAN
# akumulasi seluruh Plugin di dalam window Startup. Selaras dengan
# STATE_MACHINE_SPEC.md v1.2 Section 5 (LOADING_PLUGINS) dan PERFORMANCE_
# SPEC.md v1.1 Section 6.
#
# Keputusan User, Sesi 13.
# ==============================================================================
# RECONCILIATION NOTE (v1.2 -> v1.3) -- Sesi 17, menutup O12 & Temuan 2
# ------------------------------------------------------------------------------
# O12: Plugin Manager terdaftar sebagai Core Service (SERVICE_CONTAINER_
# SPEC.md Section 6) tapi tidak punya nama Interface/Implementation resmi
# di manapun. Diperbaiki: IPluginManager/CPluginManager dideklarasikan
# formal di Section 8 dokumen ini, domino SERVICE_CONTAINER_SPEC.md
# Section 16 (v1.3->v1.4, lihat RECONCILIATION NOTE dokumen tersebut).
#
# Temuan 2: daftar "Responsibilities" Section 8 berpotensi disalahartikan
# sebagai Public API literal. Diperbaiki: catatan disambiguasi ditambahkan,
# cross-reference ke API_GUIDELINE.md Section 14.
#
# CATATAN RETROAKTIF (ditambahkan Sesi 18): entri changelog ini ditulis
# ulang Sesi 18 karena Sesi 17 menaikkan header ke v1.3 TANPA menambahkan
# blok RECONCILIATION NOTE ini -- gap ditemukan pada audit full-sweep Sesi
# 18 (Temuan 6, PROGRESS_LEDGER.md).
#
# Keputusan User, Sesi 17 (dicatat ulang Sesi 18).
# ==============================================================================

# 1. PURPOSE

Plugin SDK merupakan standar resmi untuk mengembangkan Extension,
Module, Indicator, Strategy, Tool, maupun fitur tambahan pada
TradeAssistant Framework.

Seluruh Plugin wajib menggunakan Plugin SDK.

Plugin tidak diperbolehkan mengakses Core Framework secara langsung.

Plugin hanya boleh berinteraksi melalui Interface resmi yang
disediakan Framework.


==============================================================================
2. OBJECTIVES
==============================================================================

Plugin SDK harus memenuhi syarat berikut.

• Modular

• Safe

• Isolated

• Extensible

• Version Compatible

• Easy Development

• Easy Deployment

• Easy Update

• Easy Disable

• Easy Debugging


==============================================================================
3. HIGH LEVEL ARCHITECTURE
==============================================================================

Plugin

↓

Plugin Interface

↓

Plugin Manager

↓

Framework Services

↓

Framework Core


Plugin tidak pernah mengakses Core secara langsung.


==============================================================================
4. PLUGIN TYPES
==============================================================================

Framework mendukung Plugin berikut.

Analysis Plugin

Strategy Plugin

Indicator Plugin

Drawing Plugin

Dashboard Plugin

Notification Plugin

Risk Plugin

Trade Plugin

Utility Plugin

AI Plugin

Replay Plugin

Backtest Plugin

Developer Plugin


==============================================================================
5. PLUGIN COMPONENTS
==============================================================================

Setiap Plugin minimal memiliki.

Plugin Manifest

Plugin Configuration

Plugin Interface

Plugin Implementation

Plugin Resource

Plugin Icon

Plugin Documentation

Plugin Version

Plugin License

Plugin Tests


==============================================================================
6. PLUGIN LIFECYCLE
==============================================================================

Discover

↓

Validate

↓

Register

↓

Initialize

↓

Ready

↓

Running

↓

Paused

↓

Resume

↓

Shutdown

↓

Unload


Plugin wajib mengikuti Lifecycle di atas.

Catatan Startup Budget (PF3, Sesi 13): Discover -> Validate -> Register
adalah tahap RINGAN (baca Manifest, cek Dependency/Version, tanpa
menjalankan kode Plugin) yang berjalan di dalam State LOADING_PLUGINS
(STATE_MACHINE_SPEC.md Section 5), termasuk window Application Startup
< 2 Detik (PERFORMANCE_SPEC.md Section 4). Initialize -> Ready adalah
tahap BERAT (hingga 100ms/Plugin, PERFORMANCE_SPEC.md Section 6 &
Section 18 di bawah) yang SENGAJA dijalankan Async/On-Demand SETELAH
Application Ready -- setiap Plugin diinisialisasi secara independen
(paralel/incremental), tidak memblokir Startup maupun Plugin lain.
Plugin yang gagal Initialize tidak menggagalkan Startup Framework;
Plugin tersebut masuk status Error (lihat Section 15, Plugin Rules) dan
dicatat via EVT_PLUGIN_ERROR (Section 12).


==============================================================================
7. PLUGIN INTERFACE
==============================================================================

Nama Interface resmi: IPlugin (konvensi prefix "I" sesuai
CODING_STANDARD.md Section 7 -- selaras ITrendEngine, ILogger, IEventBus).

Seluruh Plugin wajib mengimplementasikan IPlugin.

Initialize()

Shutdown()

Start()

Stop()

Pause()

Resume()

Update()

LoadConfiguration()

SaveConfiguration()

GetInformation()

GetVersion()

GetState()


Method di atas merupakan Interface minimum.


==============================================================================
8. PLUGIN MANAGER
==============================================================================

Plugin Manager adalah Core Service (SERVICE_CONTAINER_SPEC.md Section 6,
wajib, bagian tetap Startup Order sebelum Application Ready dan Shutdown
Order pertama). Ini berbeda dari Plugin individual, yang statusnya
Optional (dapat di-enable/disable, lihat SERVICE_CONTAINER_SPEC.md
Section 7, Plugin Instance Service).

Naming (ditambahkan Sesi berjalan, menutup gap audit konsistensi --

selaras SERVICE_CONTAINER_SPEC.md Section 16, CODING_STANDARD.md Section

8): Interface resmi IPluginManager, Implementation resmi CPluginManager.

Module lain TIDAK BOLEH membuat CPluginManager sendiri atau memegang

referensi Class konkret -- akses HANYA melalui Resolve(IPluginManager)

(SERVICE_CONTAINER_SPEC.md Section 10-11). CPluginManager WAJIB

diregistrasi sebagai Core Service melalui Register(PluginManager)

(SERVICE_CONTAINER_SPEC.md Section 9) sebelum Framework Ready, dan

mengikuti Service Lifecycle resmi (SERVICE_CONTAINER_SPEC.md Section 8).

CPluginManager adalah satu-satunya pengelola Plugin.

Plugin Manager bertanggung jawab terhadap.

Discover Plugin

Load Plugin

Unload Plugin

Enable Plugin

Disable Plugin

Validate Plugin

Version Check

Dependency Check

Configuration

Lifecycle Management

Statistics

Diagnostics

Catatan: daftar di atas adalah Conceptual Responsibility, bukan daftar

nama Public API literal. Public API Plugin Manager yang diekspos

lintas-Module tetap tunduk pada API_GUIDELINE.md Section 14 (LOCK, 10

method resmi) -- lihat catatan Disambiguasi Responsibilities vs Public

API di sana untuk pemetaan dan penjelasan lengkap.

Register/Unregister Plugin Instance Service ke Service Container atas
nama Plugin yang di-load/enable (SERVICE_CONTAINER_SPEC.md Section 15
Rule 4, satu-satunya pengecualian Register Service saat Framework
Running). Plugin Manager adalah satu-satunya perantara antara Plugin dan
Service Container -- lihat Section 11 (Plugin Communication).


==============================================================================
9. PLUGIN MANIFEST
==============================================================================

Setiap Plugin wajib memiliki Manifest.

Plugin ID

Plugin Name

Author

Company

Version

Framework Version

Plugin Type

Description

License

Dependencies

Minimum Framework Version

Maximum Framework Version

Supported Platform

Build Number

SDK Version

Manifest ini adalah sumber otoritatif untuk SPluginManifest
(DATA_CONTRACT_SPEC.md Section 22). Data runtime (State, Permission,
Dependency Resolved, Configuration Reference, Statistics, Health)
dipisah sebagai SPluginRuntime pada Contract yang sama -- lihat Section
16 (VERSION COMPATIBILITY) untuk pemakaian field SDK Version.


==============================================================================
10. PLUGIN DEPENDENCY
==============================================================================

Plugin hanya boleh bergantung pada.

Framework Interface

Framework Service

Event Bus

Data Contract

Configuration

Logger


Plugin tidak boleh bergantung pada Plugin lain secara langsung.


==============================================================================
11. PLUGIN COMMUNICATION
==============================================================================

Plugin hanya boleh berkomunikasi menggunakan.

Event Bus

Service Container (tidak langsung -- Plugin me-resolve Service Framework
yang sudah teregistrasi melalui Interface resmi, tapi tidak pernah
mendaftarkan Service baru sendiri; pendaftaran Plugin Instance Service ke
Container selalu dimediasi Plugin Manager, lihat Section 8)

Shared Data Contract

Plugin API


Pemanggilan langsung antar Plugin dilarang.


==============================================================================
12. PLUGIN EVENTS
==============================================================================

EVT_PLUGIN_DISCOVERED

EVT_PLUGIN_REGISTERED

EVT_PLUGIN_INITIALIZED

EVT_PLUGIN_STARTED

EVT_PLUGIN_STOPPED

EVT_PLUGIN_PAUSED

EVT_PLUGIN_RESUMED

EVT_PLUGIN_ENABLED

EVT_PLUGIN_DISABLED

EVT_PLUGIN_UNLOADED

EVT_PLUGIN_ERROR


Seluruh perubahan Plugin menghasilkan Event.

Kesebelas Event di atas terdaftar resmi di EVENT_SYSTEM_SPEC.md Section 7
(grup "Plugin Event"). EVT_PLUGIN_ERROR wajib membawa Error Code format
PLUGIN-XXX (ERROR_HANDLING_SPEC.md Section 4 & 8, kategori "Plugin Error")
beserta Severity resmi (ERROR_HANDLING_SPEC.md Section 5) di payload
Data Contract-nya.


==============================================================================
13. PLUGIN CONFIGURATION
==============================================================================

Setiap Plugin memiliki Configuration sendiri.

Plugin Configuration disimpan terpisah dari Framework.

Plugin tidak boleh mengubah Configuration Framework.


==============================================================================
14. PLUGIN SECURITY
==============================================================================

Plugin wajib.

Memiliki ID unik.

Memiliki Version.

Memiliki Manifest.

Menggunakan Interface resmi.

Tidak mengakses Internal Framework.

Tidak mengubah Core.

Tidak memodifikasi Service Registry.

Tidak memodifikasi State Machine.

Catatan: slot data Permission sudah tersedia di SPluginRuntime
(DATA_CONTRACT_SPEC.md Section 22) sejak v1.5, namun mekanisme
enforcement/UI-nya (Permission System) belum didesain -- tetap Future
Extension (lihat Section 19). Nilai default kosong/none diperbolehkan
sampai Permission System diimplementasikan.


==============================================================================
15. PLUGIN RULES
==============================================================================

Rule 1

Plugin tidak boleh membuat Thread sendiri.

--------------------------------------------------

Rule 2

Plugin tidak boleh memanggil ObjectCreate().

--------------------------------------------------

Rule 3

Plugin tidak boleh memanggil OrderSend() secara langsung.

--------------------------------------------------

Rule 4

Plugin harus menggunakan Drawing Engine.

--------------------------------------------------

Rule 5

Plugin harus menggunakan Trade Engine.

--------------------------------------------------

Rule 6

Plugin wajib menggunakan Logger.

--------------------------------------------------

Rule 7

Plugin wajib menggunakan Event Bus.

--------------------------------------------------

Rule 8

Plugin wajib kompatibel dengan Framework Version.


==============================================================================
16. VERSION COMPATIBILITY
==============================================================================

Plugin Manager wajib memeriksa.

Framework Version

Plugin Version

API Version

SDK Version

Build Number

Dependency Version


Plugin yang tidak kompatibel tidak boleh dijalankan.


==============================================================================
17. DEBUGGING
==============================================================================

Developer Mode harus menampilkan.

Plugin Count

Loaded Plugin

Disabled Plugin

Plugin State

Plugin Version

Plugin Load Time

Plugin Memory Usage

Plugin Error

Plugin Dependency

Plugin Event Count


==============================================================================
18. PERFORMANCE TARGET
==============================================================================

Plugin Discovery

Startup Only

Plugin Load (Initialize per-Plugin, Async/On-Demand setelah Application
Ready -- lihat Section 6, catatan Startup Budget PF3)

< 100 ms

Plugin Lookup

O(1)

Plugin Enable

< 50 ms

Plugin Disable

< 50 ms

Plugin Event

O(1)


==============================================================================
19. FUTURE EXTENSION
==============================================================================

Plugin Marketplace

Plugin Auto Update

Plugin Digital Signature

Plugin Hot Reload

Plugin Sandbox

Plugin Package Manager

Plugin Remote Repository

Plugin Dependency Resolver

Plugin Permission System (enforcement/UI -- slot data sudah ada, lihat
Section 14)

Plugin Licensing


Semua Extension harus tetap menggunakan Plugin SDK.


==============================================================================
20. PROJECT STRUCTURE MAPPING
==============================================================================

Plugin Components (Section 5) dipetakan ke struktur folder resmi
PROJECT_STRUCTURE_SPEC.md Section 17 (12_Plugins/, tidak boleh
ditempatkan di folder lain).

Plugin Interface (IPlugin) -> 12_Plugins/Interfaces/

Plugin SDK API -> 12_Plugins/API/, 12_Plugins/SDK/

Plugin Implementation & Resource per-Plugin -> 12_Plugins/ (subfolder
per Plugin ID, di luar 6 folder resmi di atas)

Plugin Template -> 12_Plugins/Template/

Plugin Loader (bagian Plugin Manager) -> 12_Plugins/Loader/

Plugin Marketplace (Future Extension, Section 19) -> 12_Plugins/
Marketplace/ (folder sudah dicadangkan PROJECT_STRUCTURE_SPEC.md,
belum dipakai sampai fitur didesain)


==============================================================================
21. DOCUMENT STATUS
==============================================================================

Version

1.2

Status

ARCHITECTURE LOCK


Plugin SDK merupakan satu-satunya standar resmi untuk mengembangkan
Plugin pada TradeAssistant Framework.

Seluruh Extension, Indicator, Dashboard, Strategy,
Tool, maupun AI Module wajib mengikuti spesifikasi ini.