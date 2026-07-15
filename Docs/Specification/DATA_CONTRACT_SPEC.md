# ==============================================================================
# TradeAssistant Framework Specification
# ==============================================================================
#
# Document : DATA_CONTRACT_SPEC.md
# Project  : TradeAssistant Framework
# Version  : 1.8 (RECONCILED, ARCHITECTURE LOCK)
# Status   : ARCHITECTURE LOCK
#
# Depends On :
#     FRAMEWORK_SPEC.md
#     EVENT_SYSTEM_SPEC.md
#     SERVICE_CONTAINER_SPEC.md
#     CODING_STANDARD.md
#     PROJECT_STRUCTURE_SPEC.md
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.7 -> v1.8) — Sesi 29 (Major Reconciliation)
# ------------------------------------------------------------------------------
# Implementasi temuan VALID-001, VALID-002, dan VALID-005:
# 1. Penambahan SStructureFact (Section 29) untuk mendukung pemisahan Fact Layer
#    (Structure) dari Interpretation Layer (Trend).
# 2. Penambahan SZoneContext (Section 30) sebagai kontrak universal zona SMC
#    (OB, FVG, LIQ, SR) agar pipeline Drawing Engine bersifat generik.
# 3. Penambahan SConfluenceResult (Section 31) sebagai output tunggal dari
#    gabungan seluruh engine analisis sebelum diproses Signal Engine.
# 4. Penajaman enkapsulasi I/O antar engine Domain melalui kontrak eksplisit.
#
# Keputusan User, Sesi 29.
# ==============================================================================

# 1. PURPOSE

Dokumen ini mendefinisikan standar resmi pertukaran data (Data Contract)
antar seluruh Module pada TradeAssistant Framework.

Tidak ada Module yang diperbolehkan saling bertukar data secara bebas.
Seluruh komunikasi wajib menggunakan Data Contract yang telah ditetapkan.

Data Contract merupakan "bahasa resmi" tunggal seluruh Framework.


==============================================================================
2. OBJECTIVES
==============================================================================

Data Contract harus memenuhi syarat:
• Strong Typed: Tipe data didefinisikan secara kaku.
• Immutable: Data tidak boleh diubah setelah dibuat (gunakan Copy).
• Versioned: Memiliki jejak perubahan skema.
• Serializable: Dapat dikonversi ke format biner/JSON.
• Easy Validation: Memudahkan pengecekan integritas data.
• High Performance: Struktur data ringan untuk memori terminal.


==============================================================================
3. DATA FLOW
==============================================================================

GUI
↓
Application
↓
Service
↓
Domain (Fact -> Interpretation -> Confluence)
↓
Trade Engine
↓
Drawing
↓
Dashboard

Seluruh komunikasi lintas-layer wajib menggunakan Data Contract.


==============================================================================
4. DATA CONTRACT CATEGORY
==============================================================================

Framework memiliki kategori Data:
- Core Data (System & Platform)
- Configuration Data (Settings)
- Workspace Data (Environment)
- Market Data (Price & Volume)
- Domain Fact Data (SMC raw detection)
- Domain Context Data (Bias & Confluence)
- Drawing Data (Visual objects)
- GUI Data (Widget states)
- Trade Data (Orders & Positions)
- Risk Data (Calculations)
- Diagnostic Data (Performance metrics)
- Event Data (Messaging payload)


==============================================================================
5. BASE CONTRACT
==============================================================================

Seluruh Contract memiliki field minimum (Header):
- ID: Identitas unik record.
- Version: Versi skema kontrak.
- Timestamp: Waktu pembuatan data.
- Source: Module pengirim.
- Target: Module penerima (optional).
- State: Status data saat ini.
- Checksum: Validasi integritas data.


==============================================================================
6. CORE DATA
==============================================================================

Mencakup informasi operasional framework:
- Application State (BOOT, RUNNING, dsb)
- Framework Version
- Build Information
- Platform Information (Terminal MT5 info)
- Memory & CPU Usage Status
- Service Lifecycle Status


==============================================================================
7. MARKET CONTRACT
==============================================================================

Market Data terdiri dari:
- Symbol & Timeframe
- Bid, Ask, Spread
- OHLC (Open, High, Low, Close)
- Volume (Tick & Real)
- Bar Index
- Market Session Status (Open/Closed/Pre-market)


==============================================================================
8. TREND CONTRACT (STrendState)
==============================================================================

Interpretasi arah pasar (Interpretation Layer):
- Trend Bias: Enum (BULLISH, BEARISH, NEUTRAL).
- Trend Strength: Nilai persentase (0-100%).
- Trend Confidence: Tingkat keyakinan algoritma.
- Market Phase: Enum (ACCUMULATION, TRENDING, DISTRIBUTION).
- Source: Fact provider yang digunakan.


==============================================================================
9. STRUCTURE CONTRACT
==============================================================================

Data struktur pasar teknis:
- BOS (Break of Structure) details.
- CHOCH (Change of Character) details.
- Internal vs External Structure labels.
- Swing Points (Identified by ISwingProvider).
- Break Price & Confirmed Time.


==============================================================================
10. LIQUIDITY CONTRACT
==============================================================================

- Liquidity Type: Enum (EQH, EQL, Trendline, Range).
- Price Levels & Zones.
- Status: Enum (UNTOUCHED, SWEPT, VOID).
- Sweep Velocity & Distance.


==============================================================================
11. FVG CONTRACT
==============================================================================

- Upper & Lower Gap Prices.
- Mid Price (Equilibrium).
- Gap Direction.
- Fill Percentage (0-100%).
- Status: Enum (FRESH, PARTIAL_FILL, FILLED).


==============================================================================
12. ORDER BLOCK CONTRACT
==============================================================================

- OB Type: Enum (BULLISH, BEARISH, BREAKER, MITIGATION).
- Boundary Prices (High, Low, Open, Close).
- Relative Volume & Strength.
- Mitigation Status.


==============================================================================
13. SIGNAL CONTRACT
==============================================================================

- Signal ID & Timestamp.
- Direction: Enum (BUY, SELL).
- Entry, Stop Loss, Take Profit targets.
- Risk Reward Ratio.
- Confidence Score.
- Validation State.


==============================================================================
14. TRADE CONTRACT
==============================================================================

- Ticket ID (MT5 native reference).
- Order & Position Types.
- Execution Price & Volume.
- Swap & Commission.
- Trade Status: Enum (OPEN, CLOSED, PENDING, CANCELLED).


==============================================================================
15. RISK CONTRACT
==============================================================================

- Risk Amount & Percentage per trade.
- Lot Size Calculation results.
- Drawdown & Exposure metrics.
- Margin requirement predictions.


==============================================================================
16. OBJECT REGISTRY CONTRACT (SObjectInfo)
==============================================================================

Satu-satunya sumber kebenaran untuk manajemen objek:
- Object ID & Name.
- Object Type (GUI, DRAWING, DOMAIN_ZONE).
- Owner Module: Module yang bertanggung jawab menghapus objek.
- Layer & Group.
- Visible, Enabled, Locked, Selected flags.
- Created & Modified Time.


==============================================================================
17. DRAWING CONTRACT
==============================================================================

Spesifik untuk perenderan:
- Object ID (Foreign Key ke Registry).
- Style, Color, Animation settings.
- Geometry (Coordinates, Points, Radii).
- Z-Index (Stacking order).


==============================================================================
18. GUI CONTRACT (SWidgetInfo)
==============================================================================

- Widget ID (Foreign Key ke Registry).
- Parent & Children hierarchy.
- Bounds (Position & Size).
- Interaction State (NORMAL, HOVER, PRESSED, DISABLED).


==============================================================================
19. EVENT CONTRACT
==============================================================================

- Event ID & Name.
- Payload: Data Contract objek yang dikirim.
- Priority: Enum (CRITICAL, HIGH, NORMAL, LOW).
- Timestamp.


==============================================================================
20. WORKSPACE CONTRACT
==============================================================================

- SWorkspaceProfile: Metadata (Name, Author, Version).
- SWorkspaceContent: Serialized state of GUI Layout, Charts, and Zones.


==============================================================================
21. CONFIGURATION CONTRACT (SConfigEntry)
==============================================================================

- Configuration ID & Category.
- Value (Strong typed).
- Priority & Checksum.


==============================================================================
22. PLUGIN CONTRACT
==============================================================================

- SPluginManifest: Static metadata (ID, Author, Version).
- SPluginRuntime: Dynamic state (Running, Paused, Error count).


==============================================================================
23. SERIALIZATION
==============================================================================

Seluruh Contract wajib mendukung:
- Binary (Fast persistence).
- JSON (Interoperability).
- Text (Logging).


==============================================================================
24. VALIDATION
==============================================================================

Setiap Contract wajib melalui Validation Test:
- Validate Type: Memastikan tipe data benar.
- Validate Range: Memastikan angka berada dalam batas logis.
- Validate Required: Memastikan field wajib tidak kosong.


==============================================================================
25. VERSIONING
==============================================================================

Format: Major.Minor.Patch.
Setiap perubahan yang merusak kompatibilitas (Breaking Change) wajib menaikkan
Major Version.


==============================================================================
26. CONTRACT RULES
==============================================================================

Rule 1: Contract bersifat Read-Only bagi Subscriber.
Rule 2: Dilarang mengirim Raw Pointer dalam Contract.
Rule 3: Hanya Data Contract yang boleh dikirim melalui Event Bus.
Rule 4: Seluruh perubahan data menghasilkan Contract baru (Clone & Modify).


==============================================================================
27. FUTURE EXTENSION
==============================================================================

- Binary Compression for Cloud Sync.
- AI Context Contract.
- Shared Memory Mapping for high-speed local IPC.


==============================================================================
28. DOCUMENT STATUS
==============================================================================

Version: 1.8
Status : ARCHITECTURE LOCK


==============================================================================
29. DOMAIN FACT CONTRACT (SStructureFact)
==============================================================================

Kontrak data mentah untuk Fact Layer (VALID-001):
- FactID: Unique identifier.
- FactType: Enum (SWING_HIGH, SWING_LOW, BOS, CHOCH, GAP, POOL).
- Price: Harga eksekusi/terjadinya fakta.
- PriceExtreme: Harga tertinggi/terendah pada wick.
- Time: Waktu kejadian.
- BarIndex: Indeks bar saat kejadian.
- Volume: Volume terkait (Tick/Real).
- Strength: Skor kekuatan deteksi (0-100).
- IsConfirmed: Flag konfirmasi penutupan bar.

Tujuan: Menyediakan data atomik bagi Interpretation Layer (Trend & Confluence).


==============================================================================
30. ZONE ABSTRACTION CONTRACT (SZoneContext)
==============================================================================

Kontrak Universal untuk Rendering Zona (VALID-002):
- ZoneID: Unique identifier (Foreign Key ke Registry).
- SourceType: Enum (ORDER_BLOCK, FVG, LIQUIDITY, SR).
- TopPrice: Batas harga atas.
- BottomPrice: Batas harga bawah.
- StartTime: Waktu awal pembentukan zona.
- EndTime: Waktu akhir (saat ini atau waktu mitigasi).
- BaseColor: Warna dasar sesuai Theme.
- Opacity: Tingkat transparansi (0-255).
- Label: Teks informasi zona.
- IsMitigated: Status mitigasi.
- MitigationPrice: Harga saat penetrasi terjadi.
- Metadata: Key-Value pairs untuk data tambahan spesifik engine.

Tujuan: Memastikan Drawing Engine dapat merender zona secara generik
tanpa ketergantungan pada tipe engine Domain.


==============================================================================
31. CONFLUENCE CONTRACT (SConfluenceResult)
==============================================================================

Kontrak hasil integrasi seluruh analisis (VALID-005):
- ConfluenceID: Unique identifier.
- PrimaryTrend: Bias arah dari STrendState.
- ActiveZones: Daftar ZoneID yang relevan dengan harga saat ini.
- LiquidityContext: Status kedekatan harga dengan Pool aktif.
- ConfluenceScore: Skor gabungan final (0-100).
- Decision: Enum (MONITOR, PREPARE, EXECUTE, IGNORE).
- StrategyType: Strategi yang mendasari keputusan.

Tujuan: Memberikan paket instruksi lengkap bagi Signal Engine.