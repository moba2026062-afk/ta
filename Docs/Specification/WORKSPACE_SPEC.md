# ==============================================================================
# TradeAssistant Framework Specification
# ==============================================================================
#
# Document : WORKSPACE_SPEC.md
# Project  : TradeAssistant Framework
# Version  : 1.2 (RECONCILED, ARCHITECTURE LOCK)
# Status   : ARCHITECTURE LOCK
#
# Depends On :
#     FRAMEWORK_SPEC.md           (ARCHITECTURE LOCK - authoritative for Layer/Service)
#     EVENT_SYSTEM_SPEC.md        (ARCHITECTURE LOCK - authoritative for Event Catalog)
#     SERVICE_CONTAINER_SPEC.md   (ARCHITECTURE LOCK - authoritative for Service Access Pattern)
#     STATE_MACHINE_SPEC.md       (ARCHITECTURE LOCK - authoritative for Global App State)
#     GUI_FRAMEWORK_SPEC.md       (ARCHITECTURE LOCK - authoritative for Layout Manager)
#     DRAW_ENGINE_SPEC.md         (ARCHITECTURE LOCK - authoritative for Drawing Visibility)
#     OBJECT_REGISTRY_SPEC.md     (ARCHITECTURE LOCK - authoritative for Object Reference Validation)
#     DATA_CONTRACT_SPEC.md       (ARCHITECTURE LOCK - authoritative for Workspace Data Schema)
#     PROJECT_STRUCTURE_SPEC.md   (ARCHITECTURE LOCK - authoritative for Directory)
#     CODING_STANDARD.md          (ARCHITECTURE LOCK - authoritative for Naming Convention)
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.0 -> v1.1)
# ------------------------------------------------------------------------------
# Audit Sesi 10 (lihat PROGRESS_LEDGER.md Section 2, entry SESI 10) menemukan
# 9 temuan (W1-W9) dari verifikasi silang penuh ke seluruh dokumen terkait,
# bukan hanya "Depends On" langsung v1.0. Diperbaiki sebagai berikut:
#
#   W1. Section 13 memakai EVT_WORKSPACE_LOADED/EVT_WORKSPACE_SAVED, padahal
#       EVENT_SYSTEM_SPEC.md Section 7 (Event Catalog resmi) dan
#       STATE_MACHINE_SPEC.md sudah memakai EVT_WORKSPACE_LOAD/SAVE (bentuk
#       dasar). Diperbaiki: dipakai ulang bentuk resmi LOAD/SAVE. Domino:
#       EVENT_SYSTEM_SPEC.md Section 11 (contoh naming yang salah kutip
#       LOADED) diperbaiki juga.
#
#   W2. 7 Event (CREATED, RENAMED, DELETED, BACKUP, RESTORED, IMPORTED,
#       EXPORTED) tidak terdaftar di EVENT_SYSTEM_SPEC.md Section 7. Domino:
#       ditambahkan additive ke EVENT_SYSTEM_SPEC.md Section 7 grup
#       Workspace Event.
#
#   W3. Service Container Access Pattern (IWorkspace, Register/Resolve,
#       Service Lifecycle) tidak pernah disebutkan walau SERVICE_CONTAINER_
#       SPEC.md sudah menetapkan Workspace sebagai Core Service wajib.
#       Diperbaiki: Section 3 ditulis ulang total untuk eksplisit
#       menyatakan CWorkspaceManager mengimplementasikan IWorkspace,
#       diregistrasi sebagai Core Service, diakses Module lain hanya
#       lewat Service Container.
#
#   W4. Workspace Lifecycle (Section 5) tidak dikaitkan dengan disambiguasi
#       resmi STATE_MACHINE_SPEC.md v1.1 S3 (LOADING_SERVICES = registrasi
#       Service kosong, LOADING_WORKSPACE = memuat data). Diperbaiki:
#       ditambahkan CATATAN INTEGRASI STATE MACHINE di Section 5 dengan
#       pemetaan eksplisit ke Global Application State.
#
#   W5. Field Workspace Content/Profile tidak sinkron dengan DATA_CONTRACT_
#       SPEC.md Section 20 (field berbeda total). Domino: DATA_CONTRACT_
#       SPEC.md Section 20 ditulis ulang jadi SWorkspaceProfile +
#       SWorkspaceContent, union dari Section 6 dan Section 8 dokumen ini.
#
#   W6. Section 9 (Storage) memakai taksonomi folder berbasis Aset
#       (Gold/Forex/Crypto) yang tidak cocok dengan Section 7 (Workspace
#       Types, berbasis gaya trading). Diperbaiki: Section 9 disamakan
#       dengan Section 7. Domino: PROJECT_STRUCTURE_SPEC.md ditambah
#       Section baru WORKSPACE (rincian folder resmi). CONFIGURATION_
#       SPEC.md Section 9/11 diberi catatan disambiguasi eksplisit
#       (Configuration/Workspace/ = cache kategori config pada merge
#       chain, BUKAN penyimpanan utama data Workspace).
#
#   W7. CONFIGURATION_SPEC.md berstatus ARCHITECTURE LOCK tapi belum
#       pernah direview ulang (bukan bug WORKSPACE_SPEC.md), dan
#       mencantumkan dokumen ini (saat itu DRAFT) sebagai dependency.
#       Item ini TIDAK diperbaiki di sesi ini (di luar cakupan audit
#       Workspace) — dicatat sebagai antrian audit CONFIGURATION_SPEC.md
#       penuh di PROGRESS_LEDGER.md Section 4.
#
#   W8. Naming Convention CODING_STANDARD.md (C.../I.../S.../ENUM_...)
#       tidak pernah dipakai di seluruh dokumen ini. Diperbaiki: seluruh
#       istilah kunci diberi nama resmi (CWorkspaceManager, CWorkspace,
#       IWorkspace, SWorkspaceProfile, SWorkspaceContent,
#       ENUM_WORKSPACE_TYPE, ENUM_WORKSPACE_STATE).
#
#   W9. Urutan wajib registrasi Object Registry sebelum Workspace
#       (OBJECT_REGISTRY_SPEC.md) tidak direferensikan. Diperbaiki:
#       ditambahkan catatan validasi Object Reference di Section 5.
#
# ==============================================================================
# RECONCILIATION NOTE (v1.1 -> v1.2) -- Sesi 17, menutup Temuan 2 (audit
# lintas-dokumen Public API vs Responsibilities)
# ------------------------------------------------------------------------------
# Daftar "Responsibilities" Section 4 berpotensi disalahartikan sebagai
# Public API literal. Diperbaiki: catatan disambiguasi "Conceptual
# Responsibility, bukan daftar Public API literal" ditambahkan setelah
# daftar Responsibilities, cross-reference ke API_GUIDELINE.md Section 14.
# Perubahan sama diterapkan additive ke 4 dokumen Core Service lain.
#
# CATATAN RETROAKTIF (ditambahkan Sesi 18): entri changelog ini ditulis
# ulang Sesi 18 karena Sesi 17 menaikkan header ke v1.2 TANPA menambahkan
# blok RECONCILIATION NOTE ini -- gap ditemukan pada audit full-sweep Sesi
# 18 (Temuan 6, PROGRESS_LEDGER.md).
#
# Keputusan User, Sesi 17 (dicatat ulang Sesi 18).
# ==============================================================================

# 1. PURPOSE

Workspace merupakan sistem yang menyimpan seluruh kondisi kerja pengguna.

Workspace memungkinkan pengguna berpindah antar konfigurasi trading
tanpa kehilangan pengaturan Dashboard, GUI, Chart, maupun preferensi pribadi.

Workspace bukan hanya menyimpan Layout, tetapi seluruh "Working Environment"
TradeAssistant Framework.


==============================================================================
2. OBJECTIVES
==============================================================================

Workspace harus memenuhi syarat berikut.

• Fast Loading

• Fast Saving

• Multiple Workspace

• Modular

• Versioned

• Auto Recovery

• Auto Backup

• Extensible

• User Friendly

• Independent


==============================================================================
3. HIGH LEVEL ARCHITECTURE
==============================================================================

Application

↓ (Resolve via Service Container — SERVICE_CONTAINER_SPEC.md Section 10)

IWorkspace (Interface)

↓

CWorkspaceManager (Core Service — "Workspace Service")

↓

CWorkspace (satu Workspace Instance aktif)

↓

Workspace Storage

↓

Workspace/ (root folder resmi — PROJECT_STRUCTURE_SPEC.md Section 30)


Ketentuan wajib (selaras SERVICE_CONTAINER_SPEC.md):

• CWorkspaceManager WAJIB diregistrasi sebagai Core Service melalui
  Register(Workspace) (SERVICE_CONTAINER_SPEC.md Section 9) sebelum
  Framework Ready.

• Module lain TIDAK BOLEH membuat CWorkspaceManager sendiri atau
  memegang referensi Class konkret. Akses HANYA melalui Resolve(IWorkspace)
  (SERVICE_CONTAINER_SPEC.md Section 10-11).

• CWorkspaceManager mengikuti Service Lifecycle resmi
  (SERVICE_CONTAINER_SPEC.md Section 8: Create→Register→Initialize→Ready→
  Running→Pause/Resume→Shutdown→Destroy). Lifecycle ini BERBEDA dari
  Workspace Lifecycle per-instance data di Section 5 — lihat CATATAN
  INTEGRASI STATE MACHINE di Section 5.

• CWorkspace merepresentasikan satu instance data Workspace aktif yang
  dikelola oleh CWorkspaceManager; CWorkspaceManager dapat mengelola
  banyak CWorkspace sepanjang hidup aplikasi, tapi hanya satu yang aktif
  (Rule 6, Section 14).

CWorkspaceManager adalah satu-satunya pengelola Workspace.


==============================================================================
4. RESPONSIBILITIES
==============================================================================

CWorkspaceManager bertanggung jawab terhadap.

• Create Workspace

• Load Workspace

• Save Workspace

• Rename Workspace

• Duplicate Workspace

• Delete Workspace

• Backup Workspace

• Restore Workspace

• Validate Workspace

• Export Workspace

• Import Workspace


Catatan: daftar di atas adalah Conceptual Responsibility, bukan daftar

nama Public API literal. Public API CWorkspaceManager yang diekspos

lintas-Module tetap tunduk pada API_GUIDELINE.md Section 14 (LOCK, 10

method resmi) -- lihat catatan Disambiguasi Responsibilities vs Public

API di sana untuk pemetaan dan penjelasan lengkap.


==============================================================================
5. WORKSPACE LIFECYCLE
==============================================================================

Create

↓

Initialize

↓

Load

↓

Ready

↓

Running

↓

Modified

↓

Auto Save

↓

Save

↓

Close

↓

Unload


Seluruh Workspace mengikuti Lifecycle di atas.


--------------------------------------------------
CATATAN INTEGRASI STATE MACHINE
(selaras STATE_MACHINE_SPEC.md v1.1, Reconciliation Note S3)
--------------------------------------------------

Lifecycle di atas adalah lifecycle PER-INSTANCE data Workspace (CWorkspace),
BUKAN Service Lifecycle CWorkspaceManager itu sendiri (lihat Section 3).

Pemetaan resmi ke Global Application State (STATE_MACHINE_SPEC.md):

• LOADING_SERVICES  : CWorkspaceManager diregistrasi sebagai wadah kosong
  (Register(Workspace)). Tahap "Create" Lifecycle di atas BELUM terjadi
  di sini; ini murni registrasi Service, bukan pembuatan data Workspace.

• LOADING_WORKSPACE : Tahap "Initialize" dan "Load" pada Lifecycle di atas
  terjadi di sini — data (SWorkspaceProfile, SWorkspaceContent) dimuat ke
  dalam CWorkspaceManager yang sudah teregistrasi. Event: EVT_WORKSPACE_LOAD
  (EVENT_SYSTEM_SPEC.md Section 7, sudah terdaftar).

• READY / RUNNING   : Tahap "Ready"/"Running"/"Modified" pada Lifecycle
  di atas selaras dengan State global yang sama.

• SAVING            : Tahap "Auto Save"/"Save" terjadi di sini. Event:
  EVT_WORKSPACE_SAVE (EVENT_SYSTEM_SPEC.md Section 7, sudah terdaftar).

• SHUTDOWN          : Tahap "Close"/"Unload" terjadi di sini.


--------------------------------------------------
VALIDASI OBJECT REFERENCE (selaras OBJECT_REGISTRY_SPEC.md)
--------------------------------------------------

Urutan registrasi resmi: Object Registry → Workspace → Theme → Plugin
Manager (OBJECT_REGISTRY_SPEC.md). Object Registry Service WAJIB sudah
teregistrasi SEBELUM tahap "Load" Workspace dijalankan.

Tahap "Load" WAJIB memvalidasi setiap Object Reference yang tersimpan di
Workspace Layout terhadap Object Registry SEBELUM transisi ke "Ready".
Workspace yang memuat Object Reference tidak valid mengikuti Section 16
(SECURITY) — tidak boleh langsung dimuat.


==============================================================================
6. WORKSPACE CONTENT (SWorkspaceContent)
==============================================================================

CWorkspace (via Struct SWorkspaceContent) menyimpan.

Application Configuration

GUI Layout

Window Position

Panel Position

Dock Layout

Theme (foreign-key ke Style Token — THEME_SYSTEM_SPEC.md, bukan warna literal)

Dashboard Configuration

Chart Configuration

Drawing Visibility

Enabled Modules

Plugin Configuration

Risk Setting

Watchlist

Favorite Symbol

Favorite Timeframe

Hotkey

Alert Configuration

User Preference


Workspace tidak menyimpan data Market.

Catatan Kepemilikan (Producer/Consumer, selaras pola GUI_FRAMEWORK_SPEC.md
Section 12): SWorkspaceContent hanya menyimpan REFERENSI/snapshot state
(mis. posisi Panel, foreign-key Theme, Drawing Visibility flag). Rendering,
Layout Manager, dan logika Drawing tetap dimiliki penuh oleh GUI_FRAMEWORK_
SPEC.md dan DRAW_ENGINE_SPEC.md masing-masing; Workspace hanya memanggil
mekanisme snapshot/restore resmi milik keduanya, tidak menduplikasi logika.


==============================================================================
7. WORKSPACE TYPES (ENUM_WORKSPACE_TYPE)
==============================================================================

Default Workspace

Scalping Workspace

Swing Workspace

Position Trading Workspace

ICT Workspace

SMC Workspace

Backtesting Workspace

Replay Workspace

Development Workspace

Custom Workspace


Pengguna dapat membuat Workspace sendiri (masuk kategori Custom Workspace).

Daftar di atas adalah taksonomi RESMI Workspace (berbasis gaya/kebutuhan
trading). Struktur folder Storage (Section 9) WAJIB mengikuti taksonomi
yang sama persis — tidak boleh memakai taksonomi lain (mis. berbasis Aset)
untuk menghindari ambiguitas.


==============================================================================
8. WORKSPACE PROFILE (SWorkspaceProfile)
==============================================================================

Satu Workspace memiliki.

Workspace ID

Workspace Name

Description

Author

Version

Created Time

Modified Time

Framework Version

Theme

Status

Icon

Color

Tags


Selaras DATA_CONTRACT_SPEC.md Section 20 — SWorkspaceProfile adalah
Struct metadata; SWorkspaceContent (Section 6) adalah Struct data
fungsional. Keduanya bersama membentuk isi lengkap satu Workspace Contract.


==============================================================================
9. WORKSPACE STORAGE
==============================================================================

Workspace disimpan secara terpisah, satu folder per Workspace Type
(Section 7) — BUKAN per Aset/Instrumen.

Workspace/

├── Default/

├── Scalping/

├── Swing/

├── PositionTrading/

├── ICT/

├── SMC/

├── Backtesting/

├── Replay/

├── Development/

└── Custom/


Setiap Workspace Instance (mis. beberapa Workspace bertipe Custom) memiliki
sub-folder sendiri di dalam folder Type-nya, diidentifikasi oleh Workspace ID
(Section 8).

Catatan Disambiguasi (selaras CONFIGURATION_SPEC.md): folder root
`Workspace/` ini adalah SATU-SATUNYA penyimpanan utama data Workspace
(SWorkspaceProfile + SWorkspaceContent). Folder `Configuration/Workspace/`
milik CONFIGURATION_SPEC.md adalah cache kategori konfigurasi pada
Configuration Merge Chain (CONFIGURATION_SPEC.md Section 4) — bukan
duplikat, dan bukan sumber kebenaran untuk data Workspace.


==============================================================================
10. AUTO SAVE
==============================================================================

Framework mendukung Auto Save.

Auto Save berdasarkan.

Time Interval

Manual Change

Workspace Change

Application Exit

Crash Recovery


Auto Save tidak boleh mengganggu performa.


==============================================================================
11. BACKUP
==============================================================================

Framework membuat Backup otomatis.

Backup Harian

Backup Mingguan

Backup Manual

Backup Sebelum Upgrade

Backup Sebelum Import


Backup dapat dipulihkan kapan saja.


==============================================================================
12. IMPORT / EXPORT
==============================================================================

Workspace dapat.

Export

↓

Workspace Package

↓

Import

↓

Workspace Baru


Import tidak boleh menimpa Workspace lama.


==============================================================================
13. WORKSPACE EVENTS
==============================================================================

EVT_WORKSPACE_CREATED

EVT_WORKSPACE_LOAD

EVT_WORKSPACE_SAVE

EVT_WORKSPACE_RENAMED

EVT_WORKSPACE_DELETED

EVT_WORKSPACE_CHANGED

EVT_WORKSPACE_BACKUP

EVT_WORKSPACE_RESTORED

EVT_WORKSPACE_IMPORTED

EVT_WORKSPACE_EXPORTED


Semua perubahan Workspace menghasilkan Event. Seluruh Event di atas
terdaftar resmi di EVENT_SYSTEM_SPEC.md Section 7 (grup Workspace Event).

Catatan Naming (memperbaiki W1 v1.0): EVT_WORKSPACE_LOAD dan
EVT_WORKSPACE_SAVE memakai bentuk dasar (bukan LOADED/SAVED) agar konsisten
dengan STATE_MACHINE_SPEC.md dan EVENT_SYSTEM_SPEC.md Section 7.


==============================================================================
14. WORKSPACE RULES
==============================================================================

Rule 1

Workspace ID harus unik.

--------------------------------------------------

Rule 2

Workspace Name tidak boleh kosong.

--------------------------------------------------

Rule 3

Workspace wajib memiliki Version.

--------------------------------------------------

Rule 4

Workspace tidak boleh langsung dimodifikasi di Storage.

--------------------------------------------------

Rule 5

Workspace harus dapat dipulihkan.

--------------------------------------------------

Rule 6

Workspace aktif hanya satu.

--------------------------------------------------

Rule 7

Perubahan Workspace harus melalui CWorkspaceManager (Resolve(IWorkspace)).

--------------------------------------------------

Rule 8

Workspace wajib kompatibel dengan Framework Version.


==============================================================================
15. RECOVERY
==============================================================================

Framework harus mampu melakukan.

Crash Recovery

Auto Recovery

Backup Recovery

Version Recovery

Corrupted Workspace Detection

Recovery dilakukan sebelum Framework masuk State READY
(STATE_MACHINE_SPEC.md).


==============================================================================
16. SECURITY
==============================================================================

Workspace harus memiliki.

Checksum

Integrity Validation

Version Validation

Dependency Validation

Compatibility Validation

Object Reference Validation (selaras OBJECT_REGISTRY_SPEC.md, Section 5)


Workspace rusak tidak boleh langsung dimuat.


==============================================================================
17. DEBUGGING
==============================================================================

Developer Mode harus menampilkan.

Current Workspace

Workspace Version

Modified Status

Auto Save Status

Backup Status

Storage Size

Load Time

Save Time

Recovery Status

Workspace History


==============================================================================
18. PERFORMANCE TARGET
==============================================================================

Workspace Load

< 500 ms

Workspace Save

< 500 ms

Workspace Lookup

O(1)

Workspace Switch

< 1 Second

Auto Save

Background Task

Framework tidak boleh Freeze saat Save.


==============================================================================
19. FUTURE EXTENSION
==============================================================================

Cloud Workspace

Workspace Synchronization

Workspace Sharing

Workspace Marketplace

Workspace Encryption

Workspace Compression

Workspace Snapshot

Workspace History

Workspace Template

Workspace Merge


Seluruh Extension tetap menggunakan CWorkspaceManager.


==============================================================================
20. DOCUMENT STATUS
==============================================================================

Version

1.1

Status

ARCHITECTURE LOCK

Direview dan direconciled penuh pada Sesi 10 (lihat PROGRESS_LEDGER.md
Section 2, entry SESI 10, temuan W1-W9).

CWorkspaceManager merupakan satu-satunya mekanisme resmi
untuk mengelola seluruh Workspace pada TradeAssistant Framework,
diakses HANYA melalui interface IWorkspace via Service Container.

Seluruh Module, GUI Framework, Dashboard, Plugin,
dan Application Layer wajib menggunakan IWorkspace, tidak pernah
mengakses CWorkspaceManager/CWorkspace secara langsung.
