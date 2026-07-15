# ==============================================================================
# TradeAssistant Framework Specification
# ==============================================================================
#
# Document : GUI_LAYOUT_BLUEPRINT.md
# Project  : TradeAssistant Framework
# Version  : 1.6 (RECONCILED, ARCHITECTURE LOCK)
# Status   : ARCHITECTURE LOCK ✅ (dokumen resmi ke-28 PROGRESS_LEDGER.md,
#            Sesi 23 -- lihat PROGRESS_LEDGER.md Section 1, 2 Sesi 23, D20)
#
# Depends On :
#     FRAMEWORK_SPEC.md           (ARCHITECTURE LOCK - authoritative for Layer)
#     SERVICE_CONTAINER_SPEC.md   (ARCHITECTURE LOCK - authoritative for Service Access Pattern)
#     STATE_MACHINE_SPEC.md       (ARCHITECTURE LOCK - authoritative for Global App State)
#     GUI_FRAMEWORK_SPEC.md       (ARCHITECTURE LOCK - authoritative for Layout Manager & Standard Controls)
#     EVENT_SYSTEM_SPEC.md        (ARCHITECTURE LOCK - authoritative for Event Catalog -- ditambahkan
#                                  Sesi 23, sebelumnya dipakai Section 4 tanpa dicantumkan, O17 poin i)
#     WORKSPACE_SPEC.md           (ARCHITECTURE LOCK - authoritative for Workspace Integration)
#     CONFIGURATION_SPEC.md       (ARCHITECTURE LOCK - authoritative for Config Parameters)
#     TESTING_SPEC.md             (ARCHITECTURE LOCK - authoritative for Test Coverage)
#     DATA_CONTRACT_SPEC.md       (ARCHITECTURE LOCK - authoritative for SWidgetInfo Schema)
#     PROJECT_STRUCTURE_SPEC.md   (ARCHITECTURE LOCK - authoritative for Directory)
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.0 -> v1.5) -- Sesi 15, Penutupan Item Terbuka O9 & O10
# ------------------------------------------------------------------------------
# Desain ini mengunci tata letak visual, spesifikasi layer interaktif, serta
# alokasi piksel vertikal dari panel trading utama secara utuh. Seluruh item
# otomatisasi di-freeze (LOCKED), membatasi seluruh aksi darurat murni untuk
# simbol aktif (local-chart symbol), serta mengintegrasikan pengaman Double-Click.
# Konten internal layer fungsional tetap bersifat fluid (bebas improvisasi).
#
# Keputusan User, Sesi 15.
# ==============================================================================
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.5 -> v1.6) -- Sesi 21-23, menutup O17 (registrasi +
# audit isi, PROGRESS_LEDGER.md)
# ------------------------------------------------------------------------------
# Sesi 21: ditemukan dokumen ini belum terdaftar di PROGRESS_LEDGER.md
# Section 1 walau header sudah mengklaim "ARCHITECTURE LOCK" -- klaim
# sepihak, belum diaudit sama sekali.
#
# Sesi 22 (audit isi terhadap 9 dokumen Depends On + EVENT_SYSTEM_SPEC.md):
# 4 hal LOLOS bersih (Event Section 4, Developer Mode, State RUNNING,
# konvensi nama Class), 5 temuan e-i BELUM ditutup saat itu.
#
# Sesi 23 (menutup temuan e-i):
#   e/f/g - Section 5 (MQL5 FILE & DIRECTORY STRUCTURE MAPPING) ditulis
#           ulang total. Sebelumnya hanya memetakan 6 dari 7 Tab dengan 1
#           label yang kontradiktif ("Performance/ Tab 4 Diagnostics",
#           padahal Tab 4 = Instant/Quick Action). Kini seluruh 7 Tab
#           punya folder/Class pemilik eksplisit: Core/=Tab1, Monitor/=
#           Tab2, Trade/=Tab3, Risk/=Tab4 (menggantikan label Performance/
#           yang salah), Market/=Tab5, Signal/=Tab6, Robot/=Tab7 (folder
#           Monitor/ dan Robot/ baru, ditambahkan PROJECT_STRUCTURE_SPEC.md
#           v1.7->v1.8 Section 15). Workspace/ tetap fitur lintas-Tab
#           (Workspace Explorer), bukan Tab tersendiri.
#   h     - Vocabulary Class Widget/Layout diklarifikasi tanpa mengubah
#           istilah di badan dokumen (CListView = Class konkret kategori
#           "Table", CGridView = Class konkret tipe Layout "Grid",
#           CHBoxLayout = Class konkret tipe Layout "Stack" horizontal,
#           CScrollArea = kategori Control baru "Scroll Area" berbeda dari
#           "Scroll Bar") -- lihat GUI_FRAMEWORK_SPEC.md v1.1->v1.2 (T27)
#           untuk definisi resminya.
#   i     - EVENT_SYSTEM_SPEC.md ditambahkan ke Depends On (lihat atas).
#
# Status dinaikkan dari "ARCHITECTURE LOCK" (klaim sepihak, belum terdaftar)
# menjadi "ARCHITECTURE LOCK ✅" resmi dokumen ke-28 PROGRESS_LEDGER.md --
# konsisten pola Stage-based SMC_RECONCILIATION_WORKPLAN.md (audit dulu,
# baru LOCK), walau di sini dijalankan langsung di Ledger utama, bukan
# workplan terpisah baru, karena skalanya 1 dokumen bukan 5.
#
# Keputusan User, Sesi 23 (D20, PROGRESS_LEDGER.md).
# ==============================================================================

# 1. PHYSICAL SCREEN DIMENSIONS & PIXEL BUDGET

Desain ini dikunci secara absolut pada batas tinggi vertikal 520px demi keramahan
pada monitor resolusi kompak. Pergeseran koordinat dikelola secara matematis oleh
CLayoutEngine untuk mencegah tabrakan visual.

* Lebar Standar Panel (Width) : 350px s.d 380px (Mengikuti proporsi chart MT5)
* Tinggi Maksimal Frame (Height): 520px
* Alokasi Tinggi Piksel Vertikal:
  - Header Panel (Title & Window Control)           : 30px
  - Tab Selector Bar (Horizontal Menu, 7 Tab)       : 35px
  - Active Content Canvas (Area Utama Accordion)    : 435px
  - Footer Status Bar                               : 20px
  - Total Tinggi                                    : 30 + 35 + 435 + 20 = 520px
* Spacing & Padding Antar Elemen                    : 1.5px s.d 3px (Anti-aliased)


# 2. HIGH-FIDELITY ASCII WIREFRAME (TAB 3 - MODE INSTAN AKTIF)

Semua layer visual dalam kondisi otomatis tertutup (off/collapsed) secara default
saat program dijalankan untuk menghemat ruang kerja grafis pada terminal MT5.

┌────────────────────────────────────────────────────────┐ [Y: 0px]
│ 🤖 TRADEASSISTANT: VISUAL & MANUAL CONSOLE    [▢] [X]  │ (Header - 30px)
├────────────────────────────────────────────────────────┤ [Y: 30px]
│ [Dash] [Mon] [★Trade] [Quick] [Market] [Sign] [Robot]  │ (Tabs Selector - 35px)
├────────────────────────────────────────────────────────┤ [Y: 65px]
│ ▼ ✍️ PARAMETER, LAYERING & AKSI (Instan - Expanded)     │
├────────────────────────────────────────────────────────┤
│ Mode   : [★ INSTAN ]   [ PENDING ORDER ]               │
│ Volume : Lot [ 0.46 ]  [-0.01][+0.01]  [Gunakan Usulan]│ (Rincian Layer 1 - 170px)
│                                                        │
│ ── LAYERING CONFIG ─────────────────────────────────── │
│ Layer  : [ NONAKTIF ] [★ AKTIF ]                       │
│ Jumlah : [  3  ] Layer   Jarak: [ 5.0 ] Pips           │
│                                                        │
│ ── PROTEKSI PARAMETER ──────────────────────────────── │
│ S/L    : [  15.0   ] [H][★P]  T/P : [ 1.08550 ] [★H][P]│
│                                                        │
│ ── ACTION BUTTONS ──────────────────────────────────── │
│      [ BUY / LONG (Green) ]    [ SELL / SHORT (Red) ]  │ <── Tombol eksekusi menyatu di Layer 1
├────────────────────────────────────────────────────────┤ [Y: 235px]
│ ▶ 🛡️ AUTOMATIC TRADE PROTECTION (BE/TS - Collapsed)     │ (Layer 2 - 25px)
├────────────────────────────────────────────────────────┤ [Y: 260px]
│ ▶ ✏️ BULK MODIFIKASI SL/TP KONTROL (Collapsed)         │ (Layer 3 - 25px)
├────────────────────────────────────────────────────────┤ [Y: 285px]
│                                                        │ (Sisa area kosong canvas - 215px)
├────────────────────────────────────────────────────────┤ [Y: 500px]
│ State: RUNNING │ Workspace: SMC Scalping │ CPU: 1.8%   │ (Footer - 20px)
└────────────────────────────────────────────────────────┘ [Y: 520px] (BATAS ABSOLUT LAYAR USER)


# 3. TAB-BY-TAB DETAILED SPECIFICATIONS (ACCORDION LAYERS)

Semua konten fungsional di dalam layer ini bersifat fluid (bebas disempurnakan/diimprovisasi
selama pengodean berjalan nanti) tanpa mengubah kerangka fisik accordion utama.

------------------------------------------------------------------------------
TAB 1: DASHBOARD (Account Summary & Portfolio Health)
------------------------------------------------------------------------------
Fungsi: Memantau ekologi keuangan dan kesehatan likuiditas akun Anda.

* Layer 1: Account Identity (Statis - Tinggi: ~45px)
  - Konten: Login ID, Nama Broker, Tipe Akun (DEMO/REAL), Leverage.
  - Widget: Baris horizontal tunggal (CHBoxLayout) berukuran rapat.

* Layer 2: Capital & Margin Diagnostics (Grid - Tinggi: ~75px)
  - Konten: Balance, Equity, Margin Terpakai, Free Margin, Margin Level (%).
  - Widget: CGridView 2x3 dengan visualisasi warna dinamis pada teks Margin Level.

* Layer 3: Daily & Weekly Performance Stats (Grid - Tinggi: ~75px)
  - Konten: Today's Realized P/L, Weekly P/L, Daily Win Rate (%), Komisi & Swap.
  - Widget: CGridView 2x2. Angka profit otomatis berwarna hijau jika positif, merah jika negatif.

* Layer 4: Market Telemetry & Volatilitas (Tinggi: ~70px)
  - Konten: Waktu Broker (GMT), Spread Aktual (Pips), Rata-rata Spread 24 jam, Tick Speed.
  - Widget: Baris grid dinamis. Indikator spread berkedip oranye jika melebar tidak wajar.

* Layer 5: Portfolio Asset Exposure (Risk Check - Tinggi: ~70px)
  - Konten: Akumulasi lot bersih per mata uang (EUR, USD, GBP, dll), Persentase eksposur risiko.
  - Widget: Baris teks mini terkompresi untuk mendeteksi risiko korelasi mata uang ganda.

------------------------------------------------------------------------------
TAB 2: MONITOR (Posisi & Active Orders Tracker)
------------------------------------------------------------------------------
Fungsi: Mengawasi detail transaksi yang sedang melayang atau pending di pasar.

* Layer 1: Open Positions Summary (Statis - Tinggi: ~50px)
  - Konten: Rasio BUY vs SELL aktif, total lot aktif, Net P/L aktual ($ dan Pips).
  - Widget: Baris horizontal tunggal (CHBoxLayout) yang selalu terbuka di atas tab.

* Layer 2: Active Positions Detailed List (Scrollable - Tinggi: ~200px)
  - Konten: Tabel dinamis MQL5 CListView. Kolom berisi: Simbol, Arah, Lot, Entry,
    dan harga S/L & T/P aktual ditulis eksplisit dalam teks.
  - Tombol Aksi: Tombol silang merah [X] untuk Close posisi individu.
  - Widget: Area gulir CScrollArea dengan scrollbar otomatis jika posisi lebih dari 4.

* Layer 3: Pending Orders List (Scrollable - Tinggi: ~130px)
  - Konten: Tabel dinamis pending order: Tiket, Simbol, Tipe, Lot, Harga Trigger.
  - Tombol Aksi: Tombol tong sampah [X] untuk pembatalan pending order instan.
  - Widget: Area gulir CScrollArea dengan scrollbar otomatis jika pending order lebih dari 3.

------------------------------------------------------------------------------
TAB 3: TRADE / EKSEKUSI (Konsol Transaksi Manual)
------------------------------------------------------------------------------
Fungsi: Konsol input parameter transaksi secara manual dengan kalkulator lot otomatis.

* Layer 1: Parameter & Mode Order + Action Buttons (Tinggi Dinamis: ~170px s.d 230px)
  - Konten: Mode Selector (INSTAN vs. PENDING), Input Lot (murni Lot per Layer).
  - Jika Pending: Kolom Tipe Pending, Stop (Trigger Price), Limit (Stop-Limit Price jika Stop-Limit dipilih).
  - Jika Layering Aktif: Parameter Jumlah Layer & Jarak Layer dalam Pips.
  - S/L & T/P dilengkapi tombol toggle Harga/Pips [H][P].
  - Tombol Eksekusi: Menyatu langsung di bagian bawah Layer 1 (BUY/SELL atau PLACE PENDING).

* Layer 2: Proteksi BE, BE Plus & Trailing Stop (Tinggi Saat Diperluas: ~55px)
  - Konten: Setting BE Trigger (Pips), BE Plus (Pips).
  - Setting Trailing Start (Pips), Trailing Distance (Pips).
  - Step disembunyikan di background (dikunci default 1.0 pips) untuk menghemat ruang visual.

* Layer 3: Bulk Modifikasi SL/TP Console (Tinggi Saat Diperluas: ~115px)
  - Konten: Penyaringan massal: Target (OPEN / PENDING / SEMUA) dan Arah (ALL / BUY / SELL).
  - Input: Parameter SL/TP baru (H/P) dan tombol [ APPLY BULK MODIFICATION ].

------------------------------------------------------------------------------
TAB 4: INSTANT / QUICK ACTION (Panic Emergency Console)
------------------------------------------------------------------------------
Fungsi: Tombol darurat sekali klik untuk penanganan transaksi massal secara instan.
*ATURAN KESELAMATAN*: Semua tombol di Tab 4 hanya berlaku untuk Simbol Aktif pada chart
yang sedang dibuka saja. Tombol di Layer 1 wajib menggunakan proteksi Double-Click.

* Layer 1: Global Panic Sweepers (Tinggi Saat Diperluas: ~95px)
  - Tombol: [ CLOSE ALL POSITIONS ], [ CLOSE ALL PROFIT ], [ CLOSE ALL LOSS ].

* Layer 2: Slicers, Hedging & Netting (Tinggi Saat Diperluas: ~95px)
  - Tombol: [ CLOSE HALF LOT ALL ], [ BULK BREAK EVEN ALL ].
  - Aksi Khusus: [ HEDGING ], [ LOCK PORTFOLIO ], [ FLIP ], [ NETTING ].

* Layer 3: Targeted Cleaners (Tinggi Saat Diperluas: ~125px)
  - Dynamic Symbol Grid: Membuat tombol [ CLOSE <Symbol> ONLY ] secara otomatis berdasarkan
    simbol aktif yang terdeteksi memiliki transaksi melayang pada akun.
  - Tombol: [ CLOSE ALL BUY ], [ CLOSE ALL SELL ], [ DELETE PENDING BUY ], [ DELETE PENDING SELL ].

* Layer 4: Protective Line Erasers (Tinggi Saat Diperluas: ~125px)
  - Posisi Aktif: [ DEL SL BUY ], [ DEL TP BUY ], [ DEL SL SELL ], [ DEL TP SELL ].
  - Pending Order: [ DEL SL P_BUY ], [ DEL TP P_BUY ], [ DEL SL P_SELL ], [ DEL TP P_SELL ].

------------------------------------------------------------------------------
TAB 5: MARKET ENGINE (SMC & Analytical Indicator Viewer)
------------------------------------------------------------------------------
Fungsi: Memantau bias tren dan struktur pasar yang dideteksi oleh core Domain Engine.
*ATURAN KONTROL CHART*: Dilengkapi dengan tombol mata [👁️ Chart] di sebelah kanan
setiap header layer untuk menampilkan/menyembunyikan gambar analisis di grafik secara instan.

* Layer 1: Trend & Market Structure (Tinggi Saat Diperluas: ~80px)
  - Konten: Trend Bias (BULLISH/BEARISH), Swing High/Low, BOS/CHOCH level.

* Layer 2: SNR & Liquidity Levels (Tinggi Saat Diperluas: ~80px)
  - Konten: nearest Support/Resistance, Last Liquidity Sweep, Target Liquidity.

* Layer 3: SMC Order Blocks (Tinggi Saat Diperluas: ~80px)
  - Konten: OB Bearish (lilin naik terakhir) & OB Bullish (lilin turun terakhir) range [Mitigated/Unmitigated].

* Layer 4: Fair Value Gaps Imbalances (Tinggi Saat Diperluas: ~80px)
  - Konten: Active FVG range, Gap Size (Pips), Fill State (%) [Filled/Partial/Open].

------------------------------------------------------------------------------
TAB 6: SIGNAL (Trade Recommendation Console)
------------------------------------------------------------------------------
Fungsi: Menyajikan peluang entri manual siap pakai dengan fitur penyalinan parameter otomatis.

* Layer 1: Active Trade Setups (Tinggi Saat Diperluas: ~110px)
  - Konten: Simbol, Tipe, Harga Entry, SL, TP, Risk Reward (RR), Confidence %, dan alasan setup.
  - Jembatan Taktis: Tombol [ 📥 LOAD SETUP TO TRADE PANEL ] untuk menyalin parameter order ke
    Tab 3 secara instan tanpa perlu ketik ulang angka SL/TP secara manual.

* Layer 2: Signal Statistics & Filter (Tinggi Saat Diperluas: ~75px)
  - Konten: Filter (CURRENT CHART ONLY vs ALL SYMBOLS), Jumlah sinyal aktif, model Win Rate (%).

* Layer 3: Signal Alert Log (Tinggi Saat Diperluas: ~95px)
  - Konten: Histori 3 sinyal terakhir beserta status akhirnya (TARGET HIT, SL HIT, atau EXPIRED).

------------------------------------------------------------------------------
TAB 7: ROBOT (Automated Preset Console - Visual Only)
------------------------------------------------------------------------------
Fungsi: Antarmuka visual robot otomatisasi masa depan. Seluruh kontrol terkunci aman (LOCKED).

* Layer 1: State & Preset Selectors (Tinggi Saat Diperluas: ~80px)
  - Konten: Sakelar toggle status [ Auto-Trading Status: LOCKED ] berwarna merah menyala dengan
    ikon gembok kecil di sebelahnya. ComboBox pemilihan preset strategi bot.

* Layer 2: Safety Limits (Tinggi Saat Diperluas: ~80px)
  - Konten: Batas maksimal transaksi aktif, batas lot maksimal, toggle sesi pasar (London, NY, Asia).

* Layer 3: Diagnostics Telemetry (Tinggi Saat Diperluas: ~95px)
  - Konten: Teks peringatan kuning menyala: "AUTOMATION CORE LOCKED - VISUAL MODE ONLY."


# 4. EVENT PROPAGATION CONTRACT (SISTEM ALIRAN KEJADIAN)

Aliran komunikasi antar-komponen diatur secara asinkron menggunakan Event Bus bawaan
untuk menjamin OnTick berjalan sangat ringan (latensi < 0.5 ms):

Aksi Pengguna (GUI) ──> OnChartEvent() ──> Event Bus (Publish) ──> Trade/Domain Engine (Action)
                                                                             │
GUI Redraw Panel  <── CWidgetManager  <── Event Bus (Broadcast) <────────────┘

* Event Utama yang Terikat pada GUI:
  1. EVT_TAB_CHANGED: Dipancarkan saat berpindah tab. Menginstruksikan CLayoutEngine untuk memanggil
     Hide() pada seluruh elemen tab lama dan Show() pada tab baru.
  2. EVT_SYMBOL_CHANGED: Dipancarkan saat mengubah simbol di Header ComboBox. Mengupdate data chart,
     parameter lot pada Trade Panel, dan menyaring posisi pada Monitor Panel.
  3. EVT_DRAW_UPDATE: Dipancarkan saat menyeret garis S/L interaktif pada chart. Mengirim koordinat
     harga baru ke CRiskPanel untuk memperbarui usulan lot secara instan.
  4. EVT_WORKSPACE_SAVE: Dipancarkan secara otomatis saat MT5 dimatikan. Menyimpan status lipat terakhir
     setiap layer dan indeks tab aktif ke file biner (.bin / .json) workspace Anda.


# 5. MQL5 FILE & DIRECTORY STRUCTURE MAPPING

Seluruh implementasi fisik blueprint ini wajib dipetakan secara ketat pada folder fisik
resmi untuk menghindari terjadinya utang penataan kode (directory debt):

Include/TradeAssistant/
│
├── 04_GUI/                                ── Layer GUI Antarmuka
│   ├── Core/                              ── CGUIManager (Root Manager)
│   ├── Window/                            ── Kelas Window Utama
│   ├── Layout/                            ── CLayoutEngine (Pengatur Piksel Koordinat)
│   └── Widget/                            ── Elemen Standard Controls
│       ├── Button/                        ── CButton (Tombol standar & toggle)
│       ├── Checkbox/                      ── CCheckBox
│       └── Menu/                          ── CMainMenu
│
└── 10_Dashboard/                          ── Layer Panel Bisnis (7 Tab, Sesi 23 -- pemetaan
                                               penuh, sebelumnya hanya 6 dari 7 Tab terpetakan)
    ├── Core/                              ── CDashboardCore (Tab 1: Dashboard)
    ├── Monitor/                           ── CMonitorPanel (Tab 2: Monitor)
    ├── Trade/                             ── CTradePanel (Tab 3: Trade/Eksekusi)
    ├── Risk/                              ── CQuickActionPanel (Tab 4: Instant/Quick Action,
    │                                          Panic Emergency Console -- menggantikan label
    │                                          "Performance/ Tab 4 Diagnostics" v1.5 yang
    │                                          kontradiktif dengan definisi Tab 4 Section 3)
    ├── Market/                            ── CMarketPanel (Tab 5: Market Engine)
    ├── Signal/                            ── CSignalPanel (Tab 6: Signal)
    ├── Robot/                             ── CRobotPanel (Tab 7: Robot, folder baru Sesi 23)
    └── Workspace/                         ── CWorkspaceExplorer (fitur lintas-Tab, bukan
                                               Tab tersendiri -- Explorer/save-state)

Folder `10_Dashboard/` lain yang resmi terdaftar (Status/, Notification/,
Performance/, Debug/, Settings/) TIDAK dipakai dokumen 7-Tab ini --
dicadangkan untuk cakupan PHASE 09 Dashboard yang lebih luas (lihat
PROJECT_STRUCTURE_SPEC.md v1.7->v1.8 Section 15).


# 6. DEVELOPER MODE & SAFETY POLICIES

1. Kebijakan Developer Mode (DM): Diatur lewat CONFIG_FRAMEWORK_DEV_MODE (SConfigEntry).
   DM = true meloloskan log TRACE/DEBUG, mengaktifkan high-frequency diagnostics sampling,
   dan memvisualisasikan elemen debug pada layar. DM = false menonaktifkan log debug di
   batas terluar demi performa pada akun riil.
2. Kebijakan Asisten Manual: Seluruh fungsi eksekusi transaksi (Tab 3 & Tab 4) wajib dipicu
   secara fisik oleh klik pengguna, tanpa adanya eksekusi otonom dari program tanpa izin.