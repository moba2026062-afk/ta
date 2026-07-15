# ==============================================================================
# TradeAssistant Framework Specification
# ==============================================================================
#
# Document : SERVICE_CONTAINER_SPEC.md
# Project  : TradeAssistant Framework
# Version  : 1.7 (RECONCILED, ARCHITECTURE LOCK)
# Status   : ARCHITECTURE LOCK
#
# Depends On :
#     FRAMEWORK_SPEC.md
#     EVENT_SYSTEM_SPEC.md
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.0 -> v1.5) -- Sesi 1 s.d 26
# ------------------------------------------------------------------------------
# Rekonsiliasi awal, sinkronisasi penamaan, penanganan lifecycle service,
# dan peleburan Time/Clock Service ke dalam Scheduler.
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.5 -> v1.6) -- Sesi 28
# ------------------------------------------------------------------------------
# Implementasi Temuan CONCERN-002:
# 1. ISwingProvider ditambahkan sebagai Core Service (Section 6).
# 2. ISwingProvider menjadi sumber tunggal (SSOT) data titik swing harga bagi
#    seluruh engine Domain.
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.6 -> v1.7) -- Sesi 29 (Menutup VALID-003)
# ------------------------------------------------------------------------------
# Penguncian posisi ISwingProvider dalam Startup Order (posisi ke-6) untuk
# menjamin ketersediaan data swing sebelum Object Registry dan Workspace dimuat.
# Penegasan aturan SSOT bagi seluruh Module Domain.
#
# Keputusan User, Sesi 29.
# ==============================================================================

# 1. PURPOSE

Service Container merupakan pusat registrasi seluruh Service yang digunakan
oleh Framework guna menghilangkan ketergantungan langsung antar module
(Tight Coupling).

Module tidak boleh membuat instance Service secara manual menggunakan 'new'.
Seluruh Service harus diperoleh melalui mekanisme Resolve pada Service Container.


==============================================================================
2. OBJECTIVES
==============================================================================

Service Container harus memenuhi:
• Centralized Service Management: Pengelolaan satu pintu untuk semua layanan.
• Loose Coupling: Module hanya bergantung pada Interface, bukan implementasi.
• Dependency Injection: Memudahkan pengujian dan penggantian komponen.
• Single Instance Management: Menjamin objek Singleton hanya dibuat satu kali.
• High Performance: Resolusi service dengan kompleksitas O(1).
• Easy Mocking: Memungkinkan penggunaan objek tiruan untuk pengujian.


==============================================================================
3. HIGH LEVEL ARCHITECTURE
==============================================================================

Application
↓
Service Container
↓
Service Registry
↓
Service Instance
↓
Consumer Module

Module hanya mengetahui Interface. Module tidak mengetahui implementasi.


==============================================================================
4. RESPONSIBILITIES
==============================================================================

Service Container bertanggung jawab terhadap:
• Register Service: Mendaftarkan implementasi ke dalam registry.
• Remove Service: Menghapus service saat shutdown.
• Resolve Service: Mencari dan mengembalikan instance berdasarkan Interface.
• Validate Dependency: Memastikan dependensi antar service terpenuhi.
• Lifetime Management: Mengatur durasi hidup objek (Singleton/Transient).


==============================================================================
5. SERVICE CATEGORIES
==============================================================================

Framework membagi Service menjadi:
- Core Service: Layanan fundamental (Logger, Event Bus, Config).
- Application Service: Layanan level bisnis (Workspace, Theme).
- Infrastructure Service: Layanan teknis (Scheduler, Diagnostics).
- Domain Service: Layanan logika trading (Swing Provider).
- Platform Service: Abstraksi akses MetaTrader 5 API.


==============================================================================
6. CORE SERVICES
==============================================================================

Core Service adalah layanan wajib yang harus aktif sebelum Framework READY:

1.  Logger Service: Pencatatan aktivitas dan error.
2.  Configuration Service: Pengelolaan parameter dan setting.
3.  Event Bus Service: Komunikasi asinkron antar module.
4.  Scheduler Service: Penjadwalan task dan Timer callback.
5.  Diagnostics Service: Monitoring performa dan kesehatan sistem.
6.  Swing Provider Service: Sumber tunggal data Swing High/Low (SSOT).
7.  Object Registry Service: Manajemen lifecycle dan identitas objek.
8.  Workspace Service: Penyimpanan dan pemuatan kondisi kerja user.
9.  Theme Service: Pengaturan visual dan gaya antarmuka.
10. Plugin Manager: Manajemen ekstensi pihak ketiga.


==============================================================================
7. OPTIONAL SERVICES
==============================================================================

Service yang dapat diaktifkan sesuai kebutuhan sesi:
- AI Service: Layanan asisten berbasis kecerdasan buatan.
- Notification Service: Distribusi pesan ke saluran eksternal (Push/Email).
- Replay Service: Simulasi pergerakan harga historis.
- Backtest Service: Layanan pengujian strategi.


==============================================================================
8. SERVICE LIFECYCLE
==============================================================================

Create -> Register -> Initialize -> Ready -> Running -> Shutdown -> Destroy


==============================================================================
9. SERVICE REGISTRATION
==============================================================================

Seluruh implementasi wajib didaftarkan melalui:
`ServiceContainer::Register<TInterface>(CImplementationInstance);`


==============================================================================
10. SERVICE RESOLUTION
==============================================================================

Module mengakses layanan menggunakan:
`IInterface* service = ServiceContainer::Resolve<IInterface>();`


==============================================================================
11. SERVICE DEPENDENCY
==============================================================================

Module hanya boleh memegang referensi ke Interface. Dilarang keras memegang
pointer ke Class konkret (Implementation) milik module lain.


==============================================================================
12. LIFETIME MANAGEMENT
==============================================================================

1. Singleton: Instance yang sama digunakan selama aplikasi hidup.
2. Scoped: Instance unik untuk satu konteks tertentu (misal: satu chart).
3. Transient: Instance baru dibuat setiap kali Resolve dipanggil.


==============================================================================
13. STARTUP ORDER
==============================================================================

Urutan inisialisasi wajib (Dependency Chain):
1.  Configuration (Akses setting awal)
2.  Logger (Siap mencatat proses berikutnya)
3.  Diagnostics (Mulai memantau waktu boot)
4.  Event Bus (Siap menangani pesan registrasi)
5.  Scheduler (Aktifkan timer dasar)
6.  Swing Provider (Menyiapkan SSOT harga untuk Domain)
7.  Object Registry (Siap menampung pendaftaran objek)
8.  Workspace (Memuat layout yang membutuhkan Registry)
9.  Theme (Menerapkan visual pada layout)
10. Plugin Manager (Memuat ekstensi di atas core yang sudah siap)
11. Application Ready


==============================================================================
14. SHUTDOWN ORDER
==============================================================================

Urutan pemutusan adalah kebalikan tepat dari urutan Startup untuk mencegah
Null Pointer Access pada service yang masih dibutuhkan oleh layer di atasnya.


==============================================================================
15. ACCESS RULES
==============================================================================

Rule 1: Module dilarang melakukan instansiasi 'new' pada Service.
Rule 2: Module wajib memeriksa validitas pointer hasil Resolve sebelum digunakan.
Rule 3: Service dilarang memanggil Service lain yang berada lebih tinggi dalam
        Startup Order saat fase inisialisasi.


==============================================================================
16. SERVICE NAMING
==============================================================================

Penamaan resmi Interface dan Implementation:
- ILogger / CLogger
- IConfiguration / CConfiguration
- IEventBus / CEventBus
- IScheduler / CScheduler
- IDiagnostics / CDiagnostics
- ISwingProvider / CSwingProvider
- IObjectRegistry / CObjectRegistry
- IWorkspace / CWorkspaceManager
- IThemeService / CThemeService
- IPluginManager / CPluginManager


==============================================================================
17. ERROR HANDLING
==============================================================================

Container harus melempar error CRITICAL jika:
- Duplicate Registration detected.
- Missing Dependency saat Startup.
- Resolve gagal untuk Core Service.


==============================================================================
18. PERFORMANCE TARGET
==============================================================================

- Resolve: O(1) menggunakan Hash Map internal.
- Memory Overhead: Minimal (< 1MB untuk seluruh registry).


==============================================================================
20. DOCUMENT STATUS
==============================================================================

Version: 1.7
Status : ARCHITECTURE LOCK