# ==============================================================================
# TradeAssistant Framework Specification
# ==============================================================================
#
# Document : LOGGING_SPEC.md
# Project  : TradeAssistant Framework
# Version  : 1.2 (RECONCILED, ARCHITECTURE LOCK)
# Status   : ARCHITECTURE LOCK
#
# Depends On :
#     FRAMEWORK_SPEC.md
#     ERROR_HANDLING_SPEC.md
#     DATA_CONTRACT_SPEC.md
#     CODING_STANDARD.md
#     PERFORMANCE_SPEC.md
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.1 -> v1.2) -- Sesi 17, menutup Temuan 5 (audit
# lintas-dokumen Logging vs OnTick)
# ------------------------------------------------------------------------------
# Section 18 ("Log System tidak boleh menghambat OnTick") berupa anjuran
# umum tanpa larangan keras eksplisit dan tanpa cross-reference balik ke
# PERFORMANCE_SPEC.md. Diperbaiki: diperkuat jadi larangan eksplisit
# ("Synchronous File I/O dari OnTick/OnTimer DILARANG tanpa pengecualian,
# WAJIB melalui Async Queue") + cross-reference dua arah ke
# PERFORMANCE_SPEC.md Section 5. PERFORMANCE_SPEC.md ditambahkan ke
# Depends On (sebelumnya tidak pernah dicantumkan walau isinya saling
# merujuk).
#
# CATATAN RETROAKTIF (ditambahkan Sesi 18): dokumen ini SEBELUMNYA (sejak
# inisiasi hingga akhir Sesi 16) tidak pernah punya satupun blok
# RECONCILIATION NOTE meski sudah melewati 16 sesi -- pelanggaran terhadap
# konvensi audit-trail yang dijaga ketat di 20 dokumen spec lain lainnya.
# Sesi 17 mengedit isi dokumen ini (Finding 5) TANPA menaikkan nomor versi
# sama sekali (tetap tertulis "1.1" walau isi sudah berubah) dan tanpa
# menambahkan changelog -- gap ganda ini ditemukan pada audit full-sweep
# Sesi 18 (Temuan 6, PROGRESS_LEDGER.md). Versi dinaikkan ke 1.2 sekarang
# untuk mencerminkan perubahan isi yang sudah nyata terjadi sejak Sesi 17.
#
# Keputusan User, Sesi 17 (versi & jejak changelog dicatat ulang Sesi 18).
# ==============================================================================

# 1. PURPOSE

Dokumen ini mendefinisikan standar resmi Logging System
untuk seluruh TradeAssistant Framework.

Seluruh aktivitas Framework wajib dapat ditelusuri melalui
mekanisme Logging yang konsisten, terstruktur, dan berperforma tinggi.

Logging bukan sekadar mencatat Error, tetapi menjadi sistem
Audit, Diagnostics, Performance Monitoring, dan Debugging.


==============================================================================
2. OBJECTIVES
==============================================================================

Logging System harus memenuhi.

• Centralized

• Structured

• Lightweight

• High Performance

• Searchable

• Filterable

• Timestamped

• Versioned

• Audit Ready

• Production Ready


==============================================================================
3. LOGGING PHILOSOPHY
==============================================================================

Framework mengikuti prinsip.

Everything Important Is Logged

↓

Categorized

↓

Timestamped

↓

Stored

↓

Indexed

↓

Searchable

↓

Auditable

↓

Recoverable


Log tidak boleh mengganggu performa aplikasi.


==============================================================================
4. LOG CATEGORY
==============================================================================

Framework memiliki kategori Log.

Application

Framework

Service

Workspace

Configuration

GUI

Drawing

Chart

Market

Domain

Trading

Dashboard

Plugin

AI

Performance

Security

Testing

Audit

System


==============================================================================
5. LOG LEVEL
==============================================================================

Framework menggunakan Level berikut.

TRACE

↓

DEBUG

↓

INFO

↓

NOTICE

↓

WARNING

↓

ERROR

↓

CRITICAL

↓

FATAL


Level menentukan prioritas penyimpanan dan tampilan.


==============================================================================
6. LOG MESSAGE FORMAT
==============================================================================

Setiap Log wajib memiliki.

Log ID

Timestamp

Level

Category

Module

Function

Message

Context

Thread

Execution Time

Memory Usage

CPU Usage

Version

Session ID


Format wajib konsisten di seluruh Framework.


==============================================================================
7. LOG TYPES
==============================================================================

Framework mencatat.

System Log

Application Log

Event Log

Trade Log

Signal Log

Workspace Log

Plugin Log

Performance Log

Diagnostic Log

Audit Log

Security Log

Developer Log


==============================================================================
8. APPLICATION LOG
==============================================================================

Mencatat.

Startup

Shutdown

Initialization

Configuration Load

Workspace Load

Workspace Save

State Change

Update

Crash

Recovery


==============================================================================
9. EVENT LOG
==============================================================================

Mencatat.

Event Publish

Event Subscribe

Event Dispatch

Event Queue

Event Failure

Event Timeout

Event Retry


==============================================================================
10. TRADE LOG
==============================================================================

Mencatat.

Order Request

Order Send

Order Modify

Order Close

Position Open

Position Close

Risk Validation

Money Management

Trade Result


Trade Log harus dapat digunakan untuk Audit.


==============================================================================
11. SIGNAL LOG
==============================================================================

Mencatat.

Signal Created

Signal Validated

Signal Rejected

Signal Triggered

Signal Expired

Signal Cancelled

Signal Confidence


==============================================================================
12. PERFORMANCE LOG
==============================================================================

Mencatat.

Tick Time

Render Time

GUI FPS

Memory Usage

CPU Usage

Event Dispatch

Drawing Time

Trade Execution

Plugin Execution

Cache Hit

Cache Miss


==============================================================================
13. AUDIT LOG
==============================================================================

Audit Log mencatat.

Configuration Change

Workspace Change

Plugin Install

Plugin Remove

Trade Action

User Action

Theme Change

Permission Change

Framework Update


Audit Log tidak boleh dihapus otomatis.


==============================================================================
14. LOG STORAGE
==============================================================================

Log disimpan terpisah.

Logs/

Application/

Framework/

Trading/

Performance/

Workspace/

Plugin/

Audit/

Crash/

Archive/


Folder wajib dibuat otomatis.


==============================================================================
15. LOG ROTATION
==============================================================================

Framework mendukung.

Daily Rotation

Weekly Rotation

Monthly Rotation

Maximum File Size

Archive

Compression

Retention Policy


Log lama dipindahkan ke Archive.


==============================================================================
16. LOG FILTER
==============================================================================

Framework mendukung Filter berdasarkan.

Level

Category

Module

Date

Session

Workspace

Plugin

Trade

Signal

Keyword


Filter tersedia di Developer Console.


==============================================================================
17. LIVE LOG MONITOR
==============================================================================

Developer Mode menampilkan.

Realtime Log

Filter

Search

Pause

Resume

Bookmark

Highlight

Export

Statistics


Log diperbarui secara realtime.


==============================================================================
18. LOG PERFORMANCE
==============================================================================

Target.

Log Write

< 1 ms

Batch Write

Supported

Async Queue

Supported

Buffered Write

Supported

Lazy Flush

Supported

Log System tidak boleh menghambat OnTick.


Penegasan (ditambahkan Sesi berjalan, audit konsistensi Performance):

Larangan di atas BUKAN anjuran umum, melainkan larangan keras. Log Write

yang dipanggil dari dalam OnTick atau OnTimer frekuensi tinggi WAJIB

melalui Async Queue (di atas) -- Synchronous File I/O dari OnTick/OnTimer

DILARANG tanpa pengecualian, walau untuk Log Level CRITICAL sekalipun.

Batas Log Write < 1 ms (Target di atas) mengacu pada durasi enqueue ke

Async Queue, bukan durasi Flush ke disk. Lihat PERFORMANCE_SPEC.md

Section 5 (OnTick Performance) untuk anggaran waktu OnTick secara

keseluruhan, tempat Log Write harus berada di dalamnya.


==============================================================================
19. LOG EXPORT
==============================================================================

Framework mendukung Export.

TXT

CSV

JSON

XML

HTML

Diagnostic Package


Export dapat difilter.


==============================================================================
20. LOG RETENTION
==============================================================================

Default.

Application

30 Hari

Performance

14 Hari

Trade

365 Hari

Audit

Unlimited

Crash

Unlimited

Retention dapat dikonfigurasi.


==============================================================================
21. LOG RULES
==============================================================================

Rule 1

Semua Error wajib dicatat.

--------------------------------------------------

Rule 2

Semua Trade wajib dicatat.

--------------------------------------------------

Rule 3

Semua Workspace Change wajib dicatat.

--------------------------------------------------

Rule 4

Tidak boleh mencatat Password atau Data Sensitif.

--------------------------------------------------

Rule 5

Log harus memiliki Timestamp.

--------------------------------------------------

Rule 6

Log harus memiliki Module.

--------------------------------------------------

Rule 7

Tidak boleh ada Duplicate Log.

--------------------------------------------------

Rule 8

Logging tidak boleh mempengaruhi performa Framework.


==============================================================================
22. LOG TESTING
==============================================================================

Logging wajib diuji.

Startup

Shutdown

Trade

Signal

Workspace

Plugin

Crash

Recovery

Performance

Rotation

Export

Filtering


Seluruh skenario wajib LULUS.


==============================================================================
23. FUTURE EXTENSION
==============================================================================

Cloud Logging

Remote Monitoring

Telemetry

AI Log Analyzer

Automatic Root Cause Analysis

Dashboard Analytics

Live Collaboration

Distributed Logging

Central Log Server

Predictive Diagnostics


Semua Extension tetap menggunakan Logging Framework.


==============================================================================
24. DOCUMENT STATUS
==============================================================================

Version

1.0

Status

ARCHITECTURE LOCK


Logging Specification merupakan standar resmi sistem Logging
TradeAssistant Framework.

Seluruh Module, Service, GUI, Drawing Engine,
Trade Engine, Dashboard, Plugin, dan AI wajib
menggunakan Logging Framework ini.

Tidak diperbolehkan membuat mekanisme Logging
di luar spesifikasi ini tanpa Architecture Review.