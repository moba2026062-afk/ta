# ==============================================================================
# TradeAssistant Framework Specification
# ==============================================================================
#
# Document : CODING_STANDARD.md
# Project  : TradeAssistant Framework
# Version  : 1.2 (RECONCILED WITH PROJECT_STRUCTURE_SPEC.md v1.1, LOGGING_SPEC.md,
#            FRAMEWORK_SPEC.md v1.1, EVENT_SYSTEM_SPEC.md v1.1, SERVICE_CONTAINER_SPEC.md v1.1)
# Status   : ARCHITECTURE LOCK
#
# Depends On :
#     FRAMEWORK_SPEC.md
#     EVENT_SYSTEM_SPEC.md
#     SERVICE_CONTAINER_SPEC.md
#     STATE_MACHINE_SPEC.md
#     GUI_FRAMEWORK_SPEC.md
#     DRAW_ENGINE_SPEC.md
#     OBJECT_REGISTRY_SPEC.md
#     WORKSPACE_SPEC.md
#     PLUGIN_SDK_SPEC.md
#     PERFORMANCE_SPEC.md
#     PROJECT_STRUCTURE_SPEC.md   (ARCHITECTURE LOCK - authoritative for Directory & Dependency)
#     LOGGING_SPEC.md             (ARCHITECTURE LOCK - authoritative for Log Level)
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.0 -> v1.1)
# ------------------------------------------------------------------------------
# Audit menemukan 3 konflik antara CODING_STANDARD.md v1.0 dengan dokumen
# ARCHITECTURE LOCK lain. Karena PROJECT_STRUCTURE_SPEC.md dan LOGGING_SPEC.md
# berstatus LOCK sementara CODING_STANDARD.md v1.0 masih DRAFT, isi dokumen
# ini direvisi mengikuti keduanya (dokumen LOCK menang atas dokumen DRAFT).
#
#   C1. Section 4 DIRECTORY STRUCTURE - diganti total mengikuti
#       PROJECT_STRUCTURE_SPEC.md Section 4 (Source Structure), termasuk
#       folder yang sebelumnya hilang: 07_Market, 10_Dashboard, 11_AI.
#
#   C2. Section 12 ERROR HANDLING - Log Level ditambah NOTICE dan CRITICAL
#       mengikuti LOGGING_SPEC.md Section 5 (8 level, sebelumnya hanya 6).
#
#   C3. Section 14 DEPENDENCY RULES - diganti total mengikuti
#       PROJECT_STRUCTURE_SPEC.md Section 22 (12 layer, selaras urutan build
#       Blueprint), menggantikan model 6-layer lama yang secara arsitektural
#       terbalik (Infrastructure/Platform diletakkan di bawah Domain).
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.1 -> v1.2)
# ------------------------------------------------------------------------------
# Item "menunggu keputusan" pada catatan v1.1 telah diputuskan dan ditutup:
#
#   C4. Celah dokumentasi PROJECT_STRUCTURE_SPEC.md (folder 03_Application,
#       06_Chart, 07_Market tanpa rincian subfolder) SUDAH diperbaiki di
#       PROJECT_STRUCTURE_SPEC.md v1.1 (Section 8 APPLICATION, Section 11
#       CHART, Section 12 MARKET). Audit lanjutan turut menambahkan Section 18
#       TOOLS dan Section 19 TEST SUPPORT untuk folder 13_Tools/14_TestSupport
#       yang juga belum terdokumentasi.
#
#   C5. Section 14 (DEPENDENCY RULES) dokumen ini tidak mencantumkan folder
#       Chart dalam rantai dependency, padahal Chart ada di Source Structure.
#       Ditambahkan di antara Drawing dan Market, selaras dengan
#       PROJECT_STRUCTURE_SPEC.md v1.1 Section 27. Model dependency sekarang
#       13-layer (sebelumnya disebut "12-layer" pada catatan C3), dan seluruh
#       referensi ke "PROJECT_STRUCTURE_SPEC.md Section 22" pada dokumen ini
#       diperbarui menjadi "Section 27" mengikuti penomoran ulang di sana.
#
#   C6. FRAMEWORK_SPEC.md, EVENT_SYSTEM_SPEC.md, dan SERVICE_CONTAINER_SPEC.md
#       - ketiganya menjadi Depends On dokumen ini - sebelumnya berstatus
#       DRAFT walau dokumen ini sendiri sudah ARCHITECTURE LOCK. Ketiganya
#       telah direview dan dinaikkan ke ARCHITECTURE LOCK (lihat Reconciliation
#       Note di masing-masing dokumen).
# ==============================================================================

# 1. PURPOSE

Dokumen ini mendefinisikan standar penulisan kode resmi untuk seluruh
TradeAssistant Framework.

Seluruh source code wajib mengikuti standar ini agar project tetap
konsisten, mudah dipelihara, mudah dikembangkan, mudah diuji,
dan memiliki kualitas profesional.

Standar ini berlaku untuk seluruh Developer, AI Assistant,
Plugin Developer, maupun Contributor.


==============================================================================
2. OBJECTIVES
==============================================================================

Coding Standard bertujuan untuk.

• Consistency

• Readability

• Maintainability

• Scalability

• Testability

• Reusability

• Performance

• Debuggability

• Professional Code Quality


==============================================================================
3. GENERAL PRINCIPLES
==============================================================================

Seluruh kode harus mengikuti prinsip.

Single Responsibility Principle

Open Closed Principle

Liskov Substitution Principle

Interface Segregation Principle

Dependency Inversion Principle

DRY (Don't Repeat Yourself)

KISS (Keep It Simple)

YAGNI (You Aren't Gonna Need It)

Composition Over Inheritance

Performance First


==============================================================================
4. DIRECTORY STRUCTURE
==============================================================================

Struktur direktori resmi mengikuti PROJECT_STRUCTURE_SPEC.md (ARCHITECTURE
LOCK) tanpa modifikasi. Dokumen ini tidak mendefinisikan struktur sendiri
agar tidak terjadi duplikasi sumber kebenaran.

Root Directory (di luar Source/).

Source/, Docs/, Resources/, Workspace/, Configuration/, Plugins/, Tests/,
Examples/, Build/, Distribution/, Tools/, Scripts/, Logs/, Archive/

Source Structure (di dalam Source/).

00_Foundation

01_Core

02_Services

03_Application

04_GUI

05_Drawing

06_Chart

07_Market

08_Domain

09_Trading

10_Dashboard

11_AI

12_Plugins

13_Tools

14_TestSupport


Catatan Rekonsiliasi (C1).

Versi 1.0 dokumen ini kehilangan folder 07_Market, 10_Dashboard, dan 11_AI,
serta salah menomori/menamai beberapa folder lain (mis. '08_Trade' vs
'09_Trading', 'Docs' ditaruh di dalam Source/ padahal seharusnya di root).
Seluruh Task Phase 06 (Market Engine), Phase 09 (Dashboard), dan Phase 10
(AI Assistant) pada IMPLEMENTATION_ROADMAP.md wajib ditempatkan pada folder
07_Market/, 10_Dashboard/, dan 11_AI/ sesuai daftar di atas.

Tidak diperbolehkan membuat struktur baru tanpa persetujuan Architecture
Review, sesuai PROJECT_STRUCTURE_SPEC.md Section 29 (PROJECT RULES).


==============================================================================
5. FILE ORGANIZATION
==============================================================================

Setiap Module minimal memiliki.

Interface

Implementation

Configuration

Types

Events

Constants

Tests

README


Satu file hanya memiliki satu tanggung jawab.


==============================================================================
6. FILE SIZE
==============================================================================

Target ukuran file.

Header (.mqh)

< 500 Baris

Implementation (.mq5/.mqh)

< 700 Baris

Apabila melebihi batas.

Wajib dipecah menjadi Module baru.


==============================================================================
7. CLASS RULES
==============================================================================

Satu Class.

↓

Satu Tanggung Jawab


Class tidak boleh mengetahui implementasi Class lain.

Class hanya boleh bergantung pada Interface.


==============================================================================
8. NAMING CONVENTION
==============================================================================

Class

CTrendEngine

CSignalEngine

CDrawingManager

--------------------------------------------------

Interface

ITrendEngine

ILogger

IEventBus

--------------------------------------------------

Structure

STrendSignal

SOrderBlock

SFVG

--------------------------------------------------

Enumeration

ENUM_TREND_STATE

ENUM_GUI_THEME

--------------------------------------------------

Constant

TA_MAX_SIGNAL

TA_DEFAULT_THEME

--------------------------------------------------

Macro

TA_ASSERT

TA_LOG

--------------------------------------------------

Namespace Prefix

TA_


==============================================================================
9. FUNCTION RULES
==============================================================================

Function harus.

Pendek

Jelas

Mudah Dibaca

Mudah Diuji

Tidak memiliki Side Effect yang tidak perlu.

Target.

< 50 Baris

Jika lebih besar.

Pertimbangkan Refactoring.


==============================================================================
10. VARIABLE RULES
==============================================================================

Nama Variable harus deskriptif.

Benar.

CurrentTrend

SignalCount

OrderBlockList

MarketState

Salah.

a

b

x1

temp123


Magic Number tidak diperbolehkan.

Gunakan Constant.


==============================================================================
11. COMMENT RULES
==============================================================================

Komentar menjelaskan.

Mengapa

bukan

Bagaimana.

Kode harus cukup jelas sehingga tidak membutuhkan komentar berlebihan.

Gunakan komentar untuk.

Architecture

Complex Algorithm

Warning

Assumption

Limitation


==============================================================================
12. ERROR HANDLING
==============================================================================

Seluruh Error wajib.

Ditangani.

Dicatat ke Logger.

Tidak boleh diabaikan.

Gunakan Log Level resmi sesuai LOGGING_SPEC.md Section 5 (8 level, urutan
prioritas naik).

TRACE

DEBUG

INFO

NOTICE

WARNING

ERROR

CRITICAL

FATAL


Catatan Rekonsiliasi (C2).

Versi 1.0 dokumen ini hanya mencantumkan 6 level (tanpa NOTICE dan
CRITICAL), tidak sinkron dengan LOGGING_SPEC.md dan ERROR_HANDLING_SPEC.md
yang keduanya sudah memakai 8 level di atas. CRITICAL wajib dipakai untuk
Error yang menghentikan sebagian fungsi Framework tapi tidak fatal;
FATAL wajib dipakai hanya untuk Error yang memaksa Framework berhenti total.

Tidak diperbolehkan Silent Failure.


==============================================================================
13. MEMORY MANAGEMENT
==============================================================================

Seluruh Module wajib.

Menghindari Memory Leak.

Membersihkan Resource.

Memvalidasi Pointer.

Menggunakan Cache bila aman.

Menghindari Allocation berulang.


==============================================================================
14. DEPENDENCY RULES
==============================================================================

Dependency Rules resmi mengikuti PROJECT_STRUCTURE_SPEC.md Section 27
(ARCHITECTURE LOCK) tanpa modifikasi.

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


Setiap Module hanya boleh bergantung pada Module yang berada di atasnya
(lebih awal) pada urutan ini. Foundation tidak memiliki dependency ke
Module lain.

Catatan Rekonsiliasi (C3).

Versi 1.0 dokumen ini memakai model 6-layer terpisah ('Presentation ->
Application -> Services -> Domain -> Infrastructure -> Platform') yang
secara arsitektural terbalik - Infrastructure dan Platform, yang justru
dibutuhkan seluruh layer di atasnya, ditempatkan paling bawah seolah
bergantung ke Domain. Model tersebut juga tidak selaras dengan urutan build
13-Phase pada MASTER_DEVELOPMENT_BLUEPRINT.md. Model 13-layer di atas
menggantikannya sepenuhnya.

Circular Dependency dilarang.


==============================================================================
15. EVENT RULES
==============================================================================

Module tidak boleh saling memanggil.

Gunakan.

Event Bus

atau

Service Interface

Event harus Immutable.

Event Name harus unik.


==============================================================================
16. DRAWING RULES
==============================================================================

Module tidak boleh memanggil.

ObjectCreate()

ObjectDelete()

ObjectMove()

ObjectSet*

Seluruh Drawing dilakukan melalui Drawing Engine.


==============================================================================
17. TRADE RULES
==============================================================================

Module tidak boleh memanggil.

OrderSend()

OrderModify()

PositionModify()

PositionClose()

Trade dilakukan hanya melalui Trade Engine.


==============================================================================
18. CONFIGURATION RULES
==============================================================================

Hardcoded Configuration dilarang.

Seluruh nilai konfigurasi harus berasal dari.

Configuration Service

Workspace

User Setting

Constant


==============================================================================
19. TESTING RULES
==============================================================================

Setiap Module wajib memiliki.

Unit Test

Integration Test

Validation Test

Regression Test

Smoke Test (Minimal)


Tidak ada Module yang boleh masuk Production tanpa Test.


==============================================================================
20. CODE REVIEW CHECKLIST
==============================================================================

Sebelum Merge.

Pastikan.

✓ Tidak ada Warning.

✓ Tidak ada TODO kritis.

✓ Tidak ada Magic Number.

✓ Tidak ada Duplicate Code.

✓ Tidak ada Circular Dependency.

✓ Tidak ada Memory Leak.

✓ Tidak ada Hardcoded Path.

✓ Tidak ada Hardcoded Symbol.

✓ Tidak ada Hardcoded Timeframe.

✓ Logging sudah benar.

✓ Error Handling sudah lengkap.

✓ Naming sesuai standar.

✓ Performance memenuhi target.

✓ Dokumentasi diperbarui.


==============================================================================
21. PROHIBITED PRACTICES
==============================================================================

Dilarang.

Global Variable liar.

God Class.

God Function.

Spaghetti Code.

Copy Paste Programming.

Duplicate Logic.

Circular Dependency.

Hidden Side Effect.

Hardcoded Configuration.

Hardcoded Resource.

Hardcoded Color.

Hardcoded Font.

Hardcoded Timeframe.

Hardcoded Symbol.

Business Logic di GUI.

Trading Logic di Drawing Engine.

Drawing Logic di Domain Engine.

Silent Exception.

Unused Code.

Dead Code.


==============================================================================
22. DOCUMENTATION REQUIREMENT
==============================================================================

Setiap Module wajib memiliki.

Purpose

Responsibilities

Dependencies

Public Interface

Usage Example

Known Limitation

Version History

README


==============================================================================
23. VERSION CONTROL
==============================================================================

Seluruh perubahan harus.

Memiliki Version.

Memiliki Changelog.

Memiliki Review.

Memiliki Approval.

Perubahan Architecture wajib melalui Design Review.


==============================================================================
24. FUTURE EXTENSION
==============================================================================

Static Code Analyzer

Automatic Formatting

Automatic Documentation

Coding Metrics

Complexity Analyzer

Architecture Validator

AI Code Reviewer

Automatic Refactoring Assistant


Seluruh Extension tetap mengikuti Coding Standard ini.


==============================================================================
25. DOCUMENT STATUS
==============================================================================

Version

1.2 (RECONCILED)

Status

ARCHITECTURE LOCK

Reconciled Against

PROJECT_STRUCTURE_SPEC.md v1.1 (Section 4, Section 27)

LOGGING_SPEC.md (Section 5)

FRAMEWORK_SPEC.md v1.1, EVENT_SYSTEM_SPEC.md v1.1, SERVICE_CONTAINER_SPEC.md v1.1

Coding Standard merupakan standar resmi penulisan source code
TradeAssistant Framework.

Seluruh Developer, AI Assistant, Plugin Developer,
dan Contributor wajib mengikuti spesifikasi ini.

Kode yang tidak memenuhi Coding Standard
tidak boleh digabungkan ke Framework.

Perubahan pada Section 4, Section 12, dan Section 14 bersifat final
mengikuti dokumen ARCHITECTURE LOCK terkait dan tidak boleh diubah
kembali ke versi 1.0 tanpa Architecture Review baru.