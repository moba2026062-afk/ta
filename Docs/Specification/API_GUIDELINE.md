# ==============================================================================
# TradeAssistant Framework Specification
# ==============================================================================
#
# Document : API_GUIDELINE.md
# Project  : TradeAssistant Framework
# Version  : 1.2 (RECONCILED, ARCHITECTURE LOCK)
# Status   : ARCHITECTURE LOCK
#
# Depends On :
#     FRAMEWORK_SPEC.md
#     DATA_CONTRACT_SPEC.md
#     EVENT_SYSTEM_SPEC.md
#     SERVICE_CONTAINER_SPEC.md
#     CODING_STANDARD.md
#     CONFIGURATION_SPEC.md
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.1 -> v1.2) -- Sesi 17, menutup Temuan 2 (audit
# lintas-dokumen Public API vs Responsibilities)
# ------------------------------------------------------------------------------
# Beberapa Core Service Spec (WORKSPACE_SPEC.md, CONFIGURATION_SPEC.md,
# OBJECT_REGISTRY_SPEC.md, PLUGIN_SDK_SPEC.md, SERVICE_CONTAINER_SPEC.md)
# mencantumkan daftar "Responsibilities" bergaya verb bebas (Load/Save/
# Cache/Statistics/dsb) yang berpotensi disalahartikan sebagai daftar
# nama method Public API literal Section 14 (10 method resmi). Diperbaiki:
# Section 14 ditambah sub-bagian "Disambiguasi Responsibilities vs Public
# API" yang menyatakan daftar tersebut adalah Conceptual Responsibility
# (deskripsi area fungsional Class, gaya CRC-card), BUKAN daftar method
# Public API literal -- Public API riil lintas-Module tetap terkunci pada
# 10 method di atas. Cross-reference ditambahkan additive ke 5 dokumen
# Core Service Spec tersebut (Keputusan User, Sesi 17, D15).
#
# CATATAN RETROAKTIF (ditambahkan Sesi 18): dokumen ini SEBELUMNYA (sejak
# inisiasi hingga akhir Sesi 16) tidak pernah punya satupun blok
# RECONCILIATION NOTE meski sudah melewati 16 sesi -- pelanggaran terhadap
# konvensi audit-trail yang dijaga ketat di 20 dokumen spec lain lainnya.
# Sesi 17 mengedit isi dokumen ini (Finding 2 / D15) TANPA menaikkan nomor
# versi sama sekali (tetap tertulis "1.1" walau isi sudah berubah) dan
# tanpa menambahkan changelog -- gap ganda ini ditemukan pada audit
# full-sweep Sesi 18 (Temuan 6, PROGRESS_LEDGER.md). Versi dinaikkan ke
# 1.2 sekarang untuk mencerminkan perubahan isi yang sudah nyata terjadi
# sejak Sesi 17.
#
# Keputusan User, Sesi 17 (versi & jejak changelog dicatat ulang Sesi 18).
# ==============================================================================

# 1. PURPOSE

Dokumen ini mendefinisikan standar resmi API (Application Programming Interface)
untuk seluruh TradeAssistant Framework.

Seluruh Module hanya boleh berkomunikasi menggunakan API resmi.

Tidak diperbolehkan Module mengakses implementasi internal Module lain.

API merupakan kontrak publik Framework.


==============================================================================
2. OBJECTIVES
==============================================================================

API harus memenuhi.

• Stable

• Predictable

• Modular

• Versioned

• Strong Typed

• Backward Compatible

• Easy To Use

• Secure

• High Performance

• Well Documented


==============================================================================
3. API PHILOSOPHY
==============================================================================

Framework mengikuti prinsip.

Interface

↓

Contract

↓

Validation

↓

Execution

↓

Result

↓

Event

↓

Logging


Seluruh komunikasi dilakukan melalui API.

Tidak ada akses langsung ke Internal Object.


==============================================================================
4. API CATEGORY
==============================================================================

Framework menyediakan API berikut.

Core API

Configuration API

Workspace API

GUI API

Drawing API

Chart API

Market API

Domain API

Trade API

Dashboard API

Plugin API

AI API

Diagnostic API

Developer API


==============================================================================
5. API DESIGN RULE
==============================================================================

Seluruh API harus.

Strong Typed

Immutable Input

Immutable Output

Self Documented

Validated

Versioned

Thread Safe

Exception Safe

Dependency Free


==============================================================================
6. API STRUCTURE
==============================================================================

Setiap API terdiri dari.

Interface

↓

Request

↓

Validation

↓

Execution

↓

Response

↓

Event

↓

Logging


Seluruh API mengikuti pola yang sama.


==============================================================================
7. REQUEST CONTRACT
==============================================================================

Semua Request memiliki.

Request ID

API Version

Caller

Module

Timestamp

Payload

Priority

Context

Validation State


Request menggunakan Data Contract.


==============================================================================
8. RESPONSE CONTRACT
==============================================================================

Semua Response memiliki.

Response ID

Request ID

Status

Error Code

Message

Payload

Execution Time

Timestamp

Version


Response selalu dikembalikan.

Tidak boleh menggunakan NULL.


==============================================================================
9. API RESULT
==============================================================================

Status.

SUCCESS

WARNING

FAILED

INVALID

TIMEOUT

NOT_SUPPORTED

PERMISSION_DENIED

BUSY


Seluruh API menggunakan Status ini.


==============================================================================
10. API VERSION
==============================================================================

Seluruh API memiliki.

Major

Minor

Patch

Revision

Deprecated Flag

Compatibility Version


Backward Compatibility wajib dijaga.


==============================================================================
11. API VALIDATION
==============================================================================

Semua API melakukan validasi.

Input

Permission

Configuration

Workspace

Module State

Service State

Data Contract

Version


API tidak boleh dijalankan jika validasi gagal.


==============================================================================
12. API LIFECYCLE
==============================================================================

Request

↓

Validate

↓

Authorize

↓

Execute

↓

Generate Response

↓

Publish Event

↓

Logging

↓

Return


Lifecycle wajib konsisten.


==============================================================================
13. API ERROR HANDLING
==============================================================================

API wajib.

Mengembalikan Response.

Mengembalikan Error Code.

Menulis Log.

Menghasilkan Event.

Tidak menghasilkan Silent Failure.

Tidak melempar Error ke Caller.


==============================================================================
14. PUBLIC API
==============================================================================

Public API hanya boleh berisi.

Create()

Update()

Delete()

Get()

Find()

Execute()

Validate()

Export()

Import()

Reset()


Method Internal tidak boleh diekspos.


Disambiguasi Responsibilities vs Public API (ditambahkan Sesi berjalan,

audit konsistensi lintas dokumen):

Beberapa Core Service Spec (mis. WORKSPACE_SPEC.md Section 4,

CONFIGURATION_SPEC.md Section 6, OBJECT_REGISTRY_SPEC.md Section 4 & 18,

PLUGIN_SDK_SPEC.md Section 8, SERVICE_CONTAINER_SPEC.md Section 4)

mencantumkan daftar "bertanggung jawab terhadap" berisi istilah seperti

Load/Save/Rename/Duplicate/Backup/Restore/Cache/Merge/Statistics/

Diagnostics/Group Management/dsb. Daftar tersebut adalah deskripsi

CONSEPTUAL RESPONSIBILITY Class (area fungsional yang dikelola Class,

gaya CRC-card/design-intent) -- BUKAN daftar nama method Public API

literal. Bukti: item seperti "Statistics", "Memory Usage", "Group

Management", "Version Check" adalah area/kapabilitas, bukan operasi

diskrit bergaya request/response tunggal, sehingga tidak mungkin

dipetakan satu-satu ke salah satu dari 10 method di atas.

Public API riil yang diekspos lintas-Module WAJIB tetap hanya berisi 10

method pada daftar di atas (LOCK, tanpa pengecualian). Setiap item

Responsibility direalisasikan melalui satu atau lebih pemanggilan method

kanonik tersebut, dibedakan lewat Payload pada Request Contract (Section

7) -- bukan lewat penambahan nama method baru. Contoh pemetaan non-normatif

(ilustrasi, bukan daftar lengkap): Load -> Get(), Save/Rename -> Update(),

Duplicate -> Create(), Backup -> Export(), Restore -> Import().

Setiap Core Service Spec yang memiliki daftar Responsibilities WAJIB

mencantumkan cross-reference ke Section ini agar tidak dibaca sebagai

Public API literal.


==============================================================================
15. INTERNAL API
==============================================================================

Internal API hanya digunakan oleh Framework.

Tidak dapat dipanggil oleh.

Plugin

GUI

Dashboard

External Module


==============================================================================
16. API SECURITY
==============================================================================

API wajib memeriksa.

Permission

Version

Dependency

Module State

Configuration

Workspace

License (Jika diperlukan)


==============================================================================
17. API DOCUMENTATION
==============================================================================

Setiap API memiliki.

Purpose

Input

Output

Example

Error Code

Version

Dependency

Performance

Limitation


Dokumentasi wajib tersedia.


==============================================================================
18. API PERFORMANCE
==============================================================================

Target.

Lookup

O(1)

Validation

< 0.1 ms

Average Call

< 0.5 ms

Heavy Process

Scheduler

Batch Operation

Supported


API tidak boleh menghambat OnTick.


==============================================================================
19. API EVENTS
==============================================================================

API menghasilkan Event.

API_REQUEST

API_RESPONSE

API_SUCCESS

API_FAILED

API_TIMEOUT

API_VALIDATION_FAILED

API_PERMISSION_DENIED

API_DEPRECATED


==============================================================================
20. API LOGGING
==============================================================================

Seluruh API mencatat.

Request

Response

Execution Time

Module

Caller

Status

Error

Performance

Memory Usage


==============================================================================
21. API REVIEW CHECKLIST
==============================================================================

Reviewer memastikan.

□ Interface jelas.

□ Tidak mengekspos Internal Object.

□ Menggunakan Data Contract.

□ Menggunakan Logger.

□ Menggunakan Event.

□ Menggunakan Validation.

□ Mengikuti Coding Standard.

□ Dokumentasi lengkap.

□ Unit Test tersedia.

□ Integration Test tersedia.


==============================================================================
22. API RULES
==============================================================================

Rule 1

API hanya menggunakan Interface.

--------------------------------------------------

Rule 2

API tidak mengembalikan Raw Pointer.

--------------------------------------------------

Rule 3

API tidak mengembalikan Internal Object.

--------------------------------------------------

Rule 4

Seluruh Input tervalidasi.

--------------------------------------------------

Rule 5

Seluruh Output menggunakan Response Contract.

--------------------------------------------------

Rule 6

API wajib Versioned.

--------------------------------------------------

Rule 7

API wajib memiliki Documentation.

--------------------------------------------------

Rule 8

API wajib menghasilkan Log.


==============================================================================
23. FUTURE EXTENSION
==============================================================================

REST Adapter

WebSocket Adapter

Remote API

Cloud API

AI API Gateway

Script API

Automation API

Macro API

Visual API

External SDK


Seluruh Extension tetap mengikuti API Guideline.


==============================================================================
24. DOCUMENT STATUS
==============================================================================

Version

1.0

Status

ARCHITECTURE LOCK


API Guideline merupakan standar resmi seluruh API
TradeAssistant Framework.

Seluruh Module, Service, GUI, Drawing Engine,
Trade Engine, Dashboard, Plugin, AI, dan Framework Core
wajib mengikuti spesifikasi ini.

Tidak diperbolehkan membuat API di luar standar ini
tanpa Architecture Review.