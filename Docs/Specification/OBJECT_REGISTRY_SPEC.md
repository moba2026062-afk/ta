# ==============================================================================
# TradeAssistant Framework Specification
# ==============================================================================
#
# Document : OBJECT_REGISTRY_SPEC.md
# Project  : TradeAssistant Framework
# Version  : 1.3 (RECONCILED, ARCHITECTURE LOCK)
# Status   : ARCHITECTURE LOCK
#
# Depends On :
#     FRAMEWORK_SPEC.md
#     EVENT_SYSTEM_SPEC.md
#     SERVICE_CONTAINER_SPEC.md
#     STATE_MACHINE_SPEC.md
#     DATA_CONTRACT_SPEC.md
#     ERROR_HANDLING_SPEC.md
#     CODING_STANDARD.md
#     PROJECT_STRUCTURE_SPEC.md
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.0 -> v1.2) — Sesi 1 s.d 18
# ------------------------------------------------------------------------------
# Penentuan target 10.000+ object, optimasi lookup O(1), dan sinkronisasi
# SObjectInfo sebagai Single Source of Truth.
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.2 -> v1.3) — Sesi 29 (Menutup VALID-004)
# ------------------------------------------------------------------------------
# Penajaman aturan Ownership dan Lifecycle Objek Zona (SMC):
# 1. Penegasan Ownership: Domain Engine pembuat zona adalah 'Owner' mutlak
#    dari data zona. Registry bertanggung jawab atas tracking lifecycle state.
# 2. Aturan Penghapusan: Registry dilarang menghapus objek secara otomatis
#    tanpa instruksi dari Owner Module, kecuali saat shutdown aplikasi.
# 3. Sinkronisasi State: Penambahan mekanisme sinkronisasi flag 'IsMitigated'
#    dari Domain Fact ke state 'Enabled' di Registry.
# 4. Validasi Objek: Registry wajib melakukan validasi ketersediaan Owner
#    sebelum mengizinkan registrasi objek baru.
#
# Keputusan User, Sesi 29.
# ==============================================================================

# 1. PURPOSE

Object Registry merupakan pusat pencatatan seluruh object yang dimiliki
Framework. Object Registry menjadi satu-satunya sumber kebenaran (SSOT) mengenai
identitas, status, dan lokasi seluruh objek yang sedang hidup di memori.

Semua objek yang dibuat oleh Drawing Engine, GUI Framework, Domain Engine,
maupun Plugin WAJIB didaftarkan ke Object Registry agar sistem dapat
mengelola lifecycle dan pembersihan memori secara aman.


==============================================================================
2. OBJECTIVES
==============================================================================

• Single Source Of Truth: Tidak ada duplikasi data identitas objek.
• High Performance: Registrasi dan pencarian objek dengan kecepatan O(1).
• Object Ownership: Mengetahui modul mana yang bertanggung jawab atas suatu objek.
• Lifecycle Management: Melacak status objek dari penciptaan hingga penghapusan.
• Centralized Disposal: Menjamin tidak ada objek 'zombie' yang tertinggal di memori.


==============================================================================
3. HIGH LEVEL ARCHITECTURE
==============================================================================

Module (Owner)
↓
Object Registry (Inventory)
↓
Registry Database (Hash Map)
↓
Renderer / Garbage Collector

Setiap objek diidentifikasi dengan ID unik (UUID/Sequence) yang dihasilkan
oleh Registry saat registrasi sukses.


==============================================================================
4. RESPONSIBILITIES
==============================================================================

Object Registry bertanggung jawab terhadap:
• Register Object: Mencatat objek baru dan memberikan ID unik.
• Remove Object: Menandai objek untuk dihapus dan memicu disposal.
• Find Object: Mencari objek berdasarkan kriteria ID, Type, atau Owner.
• Update State: Mengelola status Visible, Selected, Locked, dan Enabled.
• Lifecycle Monitoring: Mendeteksi objek yang kehilangan owner-nya.


==============================================================================
5. SERVICE IDENTITY
==============================================================================

Object Registry adalah Core Service resmi Framework.
- Interface: IObjectRegistry
- Implementation: CObjectRegistry
- Lifetime: Singleton
- Startup Order: Posisi ke-7 (setelah Swing Provider, sebelum Workspace).


==============================================================================
6. OBJECT LIFECYCLE
==============================================================================

NEW (Created)
↓
REGISTERED (Active in Registry)
↓
ALIVE (Being processed)
↓
DIRTY (Modified, waiting for draw)
↓
MITIGATED / INACTIVE (Logic expired)
↓
DESTROYED (Removed from memory)


==============================================================================
7. OBJECT INFORMATION (SObjectInfo)
==============================================================================

Struktur data mutlak sesuai DATA_CONTRACT_SPEC.md:
Object ID | Object Name | Object Type | Owner Module | Layer | Group
Visible | Enabled | Locked | Selected | Dirty | Created Time | Modified Time


==============================================================================
8. OBJECT TYPES
==============================================================================

Registry mengelola kategori objek berikut:
1. GUI Object: Widget, Window, Panel.
2. Drawing Object: Primitive visual MT5 (Line, Rectangle).
3. Domain Zone Object: Abstraksi zona SMC (menggunakan SZoneContext).
4. Plugin Object: Objek kustom milik pihak ketiga.


==============================================================================
9. OBJECT OWNERSHIP (VALID-004)
==============================================================================

1. Pemilik Mutlak (Owner): Modul yang mendaftarkan objek pertama kali.
2. Hak Akses: Hanya Owner yang berhak memerintahkan penghapusan (Delete) objek.
3. Objek Zona: OB Engine memiliki zona OB, FVG Engine memiliki zona FVG.
4. Zombie Prevention: Jika Owner Module di-disable atau dimatikan, Registry
   secara otomatis menghapus seluruh objek yang dimiliki modul tersebut.


==============================================================================
10. LOOKUP SYSTEM
==============================================================================

Mendukung pencarian instan berdasarkan:
- Object ID (Target O(1))
- Owner ID (Target O(n) filtered)
- Type / Group (Target O(n) filtered)


==============================================================================
14. REGISTRY OPERATIONS
==============================================================================

- `Register(SObjectInfo)`
- `Unregister(ObjectID)`
- `UpdateState(ObjectID, NewState)`
- `GetByOwner(OwnerID)`
- `ClearAll()`


==============================================================================
15. REGISTRY RULES
==============================================================================

Rule 1: Setiap ID wajib unik dalam satu sesi.
Rule 2: Registrasi tanpa Owner Module yang valid akan ditolak.
Rule 3: Objek yang sudah 'Mitigated' (Domain) tetap ada di Registry sampai
        Owner memerintahkan penghapusan atau durasi retensi habis.
Rule 4: Registry tidak bertanggung jawab atas visual (Drawing); Registry
        hanya mengelola status data.


==============================================================================
17. ERROR HANDLING
==============================================================================

- REGISTRY-001: Duplicate ID.
- REGISTRY-002: Orphan Object (Owner tidak ditemukan).
- REGISTRY-003: Memory Limit Exceeded (Objek > 10.000).


==============================================================================
20. PERFORMANCE TARGET
==============================================================================

- Register: < 0.1ms.
- Lookup: O(1).
- Target Kapasitas: 10.000+ Objek aktif tanpa degradasi performa lookup.


==============================================================================
22. DOCUMENT STATUS
==============================================================================

Version: 1.3
Status : ARCHITECTURE LOCK