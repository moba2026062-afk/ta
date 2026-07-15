# ==============================================================================
# TradeAssistant Framework Specification
# ==============================================================================
#
# Document : GUI_FRAMEWORK_SPEC.md
# Project  : TradeAssistant Framework
# Version  : 1.3 (RECONCILED, ARCHITECTURE LOCK)
# Status   : ARCHITECTURE LOCK
#
# Depends On :
#     FRAMEWORK_SPEC.md
#     EVENT_SYSTEM_SPEC.md
#     SERVICE_CONTAINER_SPEC.md
#     STATE_MACHINE_SPEC.md
#     OBJECT_REGISTRY_SPEC.md
#     DATA_CONTRACT_SPEC.md
#     PROJECT_STRUCTURE_SPEC.md
#     THEME_SYSTEM_SPEC.md
#     ERROR_HANDLING_SPEC.md
#     CODING_STANDARD.md
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.0 -> v1.1) — Sesi 5
# ------------------------------------------------------------------------------
# Audit penuh terhadap seluruh dokumen ARCHITECTURE LOCK. Temuan T17-T26,
# semua diperbaiki (lihat PROGRESS_LEDGER.md Section 2, Sesi 5):
#
#   T17 - Depends On sebelumnya hanya 4 dokumen. Ditambahkan 6 dokumen LOCK
#         yang isinya sudah diasumsikan (OBJECT_REGISTRY_SPEC, DATA_
#         CONTRACT_SPEC, PROJECT_STRUCTURE_SPEC, THEME_SYSTEM_SPEC, ERROR_
#         HANDLING_SPEC, CODING_STANDARD).
#
#   T18 - Section BASE CONTROL sebelumnya mendefinisikan ulang field yang
#         sudah menjadi Contract resmi (DATA_CONTRACT_SPEC.md Section 18
#         GUI CONTRACT / SWidgetInfo), termasuk field manajemen (Visible,
#         Selected) yang seharusnya dibaca dari Object Registry. Diperbaiki
#         dengan full bind ke SWidgetInfo (pola sama dengan OBJECT_
#         REGISTRY_SPEC.md Section 7 terhadap SObjectInfo). DATA_CONTRACT_
#         SPEC.md v1.1->v1.2 menambah 5 field (Name, Children, Style,
#         Tooltip, Z Order) agar Contract lengkap menampung seluruh field
#         struktural Widget.
#
#   T19 - Section GUI EVENTS sebelumnya mendefinisikan 12 Event sendiri,
#         sebagian tidak cocok penamaan dengan kategori resmi "GUI Event"
#         EVENT_SYSTEM_SPEC.md (LOCK), sebagian lagi tidak terdaftar sama
#         sekali. Diperbaiki: EVENT_SYSTEM_SPEC.md v1.2->v1.3 menambah 6
#         Event ke kategori "GUI Event" (EVT_WINDOW_OPENED/CLOSED, EVT_
#         TEXT_CHANGED, EVT_MENU_SELECTED, EVT_FOCUS_CHANGED, EVT_SHORTCUT_
#         TRIGGERED) dan kategori baru "Theme Event" (dipindahkan dari
#         THEME_SYSTEM_SPEC.md Section 20, yang sebelumnya juga
#         mendefinisikan Event sendiri).
#
#   T20 - GUI Manager dan turunannya tidak pernah punya Service Identity;
#         ambiguitas kepemilikan Notification dan Theme terhadap Optional/
#         Core Service resmi. Diputuskan (rekomendasi Architect, Sesi 5):
#         Theme = Core Service (IThemeService/CThemeService, THEME_SYSTEM_
#         SPEC.md), GUI Theme Manager HANYA consumer/applier. Notification
#         = GUI Manager memegang RENDERING (Toast/Dialog/Popup, WAJIB ada
#         karena Error/Warning Dialog harus tetap tampil walau Optional
#         Notification Service nonaktif); Optional Notification Service
#         (jika aktif) adalah lapisan ORKESTRASI (queue, histori, multi-
#         channel routing) yang memanggil GUI via Event, bukan sebaliknya.
#         Ditambahkan Section 5 (SERVICE IDENTITY & LAYER POSITION) yang
#         menjelaskan seluruhnya.
#
#   T21 - Section GUI COMPONENTS dan STANDARD CONTROLS tidak sinkron dengan
#         folder resmi PROJECT_STRUCTURE_SPEC.md Section 9. Diperbaiki:
#         PROJECT_STRUCTURE_SPEC.md v1.1->v1.2 menambah folder Focus/,
#         Tooltip/, dan melengkapi Widget/ dari 11 menjadi 30 subfolder.
#         Section 4 (GUI COMPONENTS) menambahkan Dock Manager dan Inspector
#         Manager (sebelumnya tidak ada, padahal folder Docking/ dan
#         Inspector/ sudah ada di Structure). Section 8 (STANDARD CONTROLS)
#         sekarang menyertakan tabel pemetaan Control -> folder resmi.
#
#   T22 - Section THEME SYSTEM tumpang tindih penuh dengan THEME_SYSTEM_
#         SPEC.md tanpa disambiguasi. Diperbaiki: Section 12 ditulis ulang
#         total menjadi THEME INTEGRATION (bukan lagi THEME SYSTEM) —
#         hanya menjelaskan sisi consumer GUI, Source of Truth tetap
#         THEME_SYSTEM_SPEC.md. THEME_SYSTEM_SPEC.md v1.0->v1.1: Depends On
#         yang sebelumnya salah arah (mengarah ke GUI_FRAMEWORK_SPEC.md dan
#         DRAW_ENGINE_SPEC.md) diperbaiki, arah dependency dibalik.
#
#   T23 - Tidak ada Section Error Handling walau ERROR_HANDLING_SPEC.md
#         sudah mereservasi kategori "GUI Error" dan kode "GUI-NNN".
#         Ditambahkan Section 20 (ERROR HANDLING).
#
#   T24 - Section PERFORMANCE TARGET tidak menyebut struktur index
#         pendukung klaim O(1). Diklarifikasi di Section 21.
#
#   T25 - Tidak ada naming convention Class/Interface resmi. Ditambahkan
#         di Section 5 (SERVICE IDENTITY & LAYER POSITION) dan Section 8
#         (tabel pemetaan Control).
#
#   T26 - Tidak ada cross-reference ke API_GUIDELINE.md soal cakupan "GUI
#         API". Dicatat di Section 5.
#
# Status dinaikkan dari DRAFT menjadi ARCHITECTURE LOCK.
# Keputusan User, Sesi 5.
# ==============================================================================
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.1 -> v1.2) — Sesi 23, menutup O17 poin h (audit isi
# GUI_LAYOUT_BLUEPRINT.md, Sesi 22)
# ------------------------------------------------------------------------------
# T27 - Section 8 (STANDARD CONTROLS) tidak punya kategori Control untuk
#       container scrollable (dipakai GUI_LAYOUT_BLUEPRINT.md Section 3 Tab 2
#       sebagai `CScrollArea`, mis. Active Positions List & Pending Orders
#       List) -- hanya ada "Scroll Bar" (widget bar-nya saja, bukan
#       container-nya). Ditambahkan kategori baru "Scroll Area" -> folder
#       04_GUI/Widget/ScrollArea/ (PROJECT_STRUCTURE_SPEC.md v1.7->v1.8,
#       lihat RECONCILIATION NOTE dokumen tsb).
#
#       Sekaligus diklarifikasi (tanpa menambah Section baru, murni catatan
#       vocabulary agar tidak ambigu untuk sesi/dokumen berikutnya):
#       - `CListView` (tabel multi-kolom, mis. Simbol/Arah/Lot/Entry/SL/TP)
#         adalah nama Class konkret untuk kategori "Table" (04_GUI/Widget/
#         Table/), BUKAN kategori "List Box" (single-column) -- disamakan
#         pola dengan Class lain yang nama historisnya tidak identik 1:1
#         dengan nama kategori resmi (mis. Section 8 sendiri sudah
#         mencontohkan Property Grid sebagai komposit, bukan Control baru).
#       - `CGridView` dan `CHBoxLayout` (GUI_LAYOUT_BLUEPRINT.md Section 3)
#         adalah Class konkret pertama yang mengimplementasikan 2 dari 7
#         tipe Layout Section 11 (LAYOUT MANAGER): `CGridView` = tipe
#         "Grid", `CHBoxLayout` = tipe "Stack" berorientasi horizontal.
#         Tidak perlu menambah tipe Layout baru -- 7 tipe existing sudah
#         cukup, ini murni pemetaan nama Class -> tipe yang sudah ada.
#
# (Keputusan User, Sesi 23 -- menutup O17 poin h, PROGRESS_LEDGER.md)
# ==============================================================================
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.2 -> v1.3) — Sesi 24, menutup O16 (GUI Phase 03
# Task/Manager Reconciliation, dibuka Sesi 21)
# ------------------------------------------------------------------------------
# T28 - Audit silang Section 4 (13 Manager) vs MASTER_DEVELOPMENT_BLUEPRINT.md
#       PHASE 03 (15 Task) menemukan 3 gap konkret pada dokumen ini,
#       memakai penomoran poin global PROGRESS_LEDGER.md O16 (poin a-d;
#       poin d adalah drift IMPLEMENTATION_ROADMAP.md, diperbaiki di
#       dokumen tsb, bukan di sini; poin e adalah Task 306 "Theme Engine",
#       dihapus di MASTER_DEVELOPMENT_BLUEPRINT.md):
#
#       a. Tooltip Manager SUDAH ADA di Section 4 (dan folder 04_GUI/
#          Tooltip/ sejak T21, Sesi 5) tapi TIDAK PERNAH punya nomor Task
#          resmi di Blueprint PHASE 03 -- satu-satunya Manager Section 4
#          tanpa Task pemilik. Blueprint PHASE 03 diperbaiki menambah Task
#          307 Tooltip Manager (lihat MASTER_DEVELOPMENT_BLUEPRINT.md
#          RECONCILIATION NOTE v1.0->v1.1).
#
#       b. Panel Manager ADA sebagai Task 304 di Blueprint (folder resmi
#          04_GUI/Panel/ sudah terdaftar PROJECT_STRUCTURE_SPEC.md Section 9
#          sejak awal) tapi TIDAK ADA di daftar 13 Manager Section 4 --
#          berbeda pola dari Dock Manager/Window Manager yang eksplisit.
#          Ditambahkan sebagai Manager ke-14: IPanelManager/CPanelManager.
#          Ownership dicatat di Section 10 (PANEL SYSTEM).
#
#       c. Widget Base (Blueprint 302) dan Widget Library (Blueprint 315)
#          sebelumnya tampak seperti 2 entitas berbeda vs 1 "Widget Manager"
#          di Section 4 -- diklarifikasi: SATU Interface/Implementation
#          (IWidgetManager/CWidgetManager) dibangun bertahap lintas 2 Task:
#          302 = base layer (UIControl, binding SWidgetInfo, lifecycle
#          registrasi Object Registry), 315 = concrete layer (33 Standard
#          Control Section 8). Bukan 2 Manager, satu Manager dua Task.
#
# (Keputusan User, Sesi 24 -- menutup O16, PROGRESS_LEDGER.md D21)
# ==============================================================================

# 1. PURPOSE

GUI Framework merupakan sistem User Interface resmi TradeAssistant Framework.

Seluruh tampilan, dashboard, panel, popup, dialog, toolbar,
widget, dan kontrol harus menggunakan GUI Framework.

Tidak diperbolehkan membuat GUI secara langsung pada module.

GUI Framework merupakan satu-satunya mekanisme untuk membuat
tampilan aplikasi.


==============================================================================
2. OBJECTIVES
==============================================================================

GUI Framework harus memenuhi syarat berikut.

• Professional Look

• High Performance

• Modular

• Dockable

• Themeable

• Responsive

• Reusable

• Extensible

• Event Driven

• Resolution Independent


==============================================================================
3. HIGH LEVEL ARCHITECTURE
==============================================================================

GUI Manager

↓

Window Manager

↓

Layout Manager

↓

Widget Manager

↓

Render Manager

↓

Drawing Engine

↓

MT5 Chart


Seluruh GUI harus mengikuti alur ini.

CATATAN: Diagram di atas menggambarkan ALUR INTERAKSI RUNTIME (siapa
memanggil siapa saat render), BUKAN arah Dependency dokumen/Layer. Arah
Dependency resmi tetap tunduk pada PROJECT_STRUCTURE_SPEC.md Section 27
(Foundation → Core → Services → Application → GUI → Drawing → ...). GUI
Framework berada di Layer GUI, DI ATAS Services (Object Registry, Theme
Service, Event Bus). GUI boleh MEMANGGIL Service tersebut (Service
Resolution via Service Container), tapi tidak pernah sebaliknya.


==============================================================================
4. GUI COMPONENTS
==============================================================================

Framework terdiri dari.

GUI Manager

Window Manager

Panel Manager

Layout Manager

Widget Manager

Dock Manager

Input Manager

Focus Manager

Animation Manager

Tooltip Manager

Popup Manager

Notification Manager

Shortcut Manager

Inspector Manager


Dock Manager dan Inspector Manager ditambahkan Sesi 5 (T21) agar sinkron
dengan folder resmi PROJECT_STRUCTURE_SPEC.md Section 9 (Docking/,
Inspector/, PropertyGrid/) yang sebelumnya tidak punya Manager pemilik.

Panel Manager ditambahkan Sesi 24 (T28, menutup O16 poin b) agar sinkron
dengan Task 304 MASTER_DEVELOPMENT_BLUEPRINT.md PHASE 03 dan folder resmi
04_GUI/Panel/ (PROJECT_STRUCTURE_SPEC.md Section 9) yang sebelumnya tidak
punya Manager pemilik eksplisit — lihat Section 10 (PANEL SYSTEM).

Widget Manager (IWidgetManager/CWidgetManager) dibangun bertahap lintas 2
Task Blueprint: Task 302 (Widget Base — UIControl, binding SWidgetInfo,
lifecycle registrasi Object Registry) dan Task 315 (Widget Library — 33
Standard Control resmi, Section 8). Satu Manager, dua Task berurutan,
bukan dua Manager terpisah (klarifikasi T28, Sesi 24, menutup O16 poin c).

Theme TIDAK memiliki Manager tersendiri di sini — lihat Section 5 dan
Section 12 (THEME INTEGRATION): Theme adalah Core Service (THEME_SYSTEM_
SPEC.md), GUI hanya mengonsumsinya melalui hook rendering di Widget
Manager/Render Manager. Blueprint tidak lagi mencantumkan Task GUI
tersendiri untuk Theme sejak Sesi 24 (T28 — lihat MASTER_DEVELOPMENT_
BLUEPRINT.md RECONCILIATION NOTE v1.0->v1.1, dan PROJECT_STRUCTURE_SPEC.md
Section 9 catatan folder Theme/ yang sudah dihapus sejak T22, Sesi 6).


==============================================================================
5. SERVICE IDENTITY & LAYER POSITION
==============================================================================

GUI Framework BUKAN Service Container Singleton seperti Object Registry
atau Theme Service. GUI Framework adalah root Module dari Layer GUI
(FRAMEWORK_SPEC.md 13-Layer Model; PROJECT_STRUCTURE_SPEC.md Section 9,
folder 04_GUI/) yang terdiri dari banyak Class/Widget, bukan satu instance
Singleton yang diregistrasikan ke Service Container.

--------------------------------------------------

Naming (CODING_STANDARD.md Section 8)

--------------------------------------------------

Root Manager: Interface IGUIManager, Implementation CGUIManager

Manager lain (Section 4): pola sama, contoh IWindowManager/CWindowManager,
IDockManager/CDockManager, dst.

Control: prefix C untuk Class konkret setiap Standard Control (Section 8),
contoh CButton, CCheckbox, CTreeView — TIDAK memakai prefix CGUI karena
Namespace sudah menaungi (Namespace Prefix TA_, CODING_STANDARD.md
Section 8).

--------------------------------------------------

Lokasi Folder

--------------------------------------------------

04_GUI/ (PROJECT_STRUCTURE_SPEC.md Section 9, LOCK) — lihat tabel lengkap
di Section 8.

--------------------------------------------------

Ketergantungan pada Service (via Service Container, BUKAN instance
langsung — SERVICE_CONTAINER_SPEC.md Section 10)

--------------------------------------------------

- IObjectRegistry — seluruh Widget yang WAJIB persist/dapat dicari wajib
  register sebagai GUI Object (lihat Section 7).
- IThemeService — seluruh Style/Warna/Font Widget wajib diambil dari sini
  (lihat Section 12). GUI tidak pernah menyimpan Palette sendiri.
- IEventBus — seluruh Input dan interaksi Widget dipublish sebagai Event
  (lihat Section 13, 18).

--------------------------------------------------

Ownership: Notification

--------------------------------------------------

GUI Framework (Notification Manager, Section 4/16) memiliki tanggung
jawab RENDERING notifikasi (Toast, Dialog, Popup) — komponen ini WAJIB
selalu ada karena Error/Warning Dialog (ERROR_HANDLING_SPEC.md) harus
tetap bisa tampil terlepas dari status Optional Service manapun.

Optional "Notification Service" (SERVICE_CONTAINER_SPEC.md Section 7)
adalah lapisan ORKESTRASI terpisah (queue, histori, routing ke channel
lain seperti sound/system tray/push) yang — bila aktif — memanggil GUI
Notification Manager melalui Event (bukan pemanggilan langsung, selaras
Rule 5 Section 19), bukan pemilik rendering.

--------------------------------------------------

Cakupan GUI API (API_GUIDELINE.md Section "GUI API")

--------------------------------------------------

Operasi publik GUI Framework yang boleh dipanggil Module lain (Create
Window/Panel/Widget, dsb.) termasuk kategori resmi "GUI API"
(API_GUIDELINE.md, LOCK). GUI API adalah Internal API — TIDAK dapat
dipanggil oleh Plugin, Dashboard, maupun External Module secara langsung
(API_GUIDELINE.md), selaras Rule 6/7 Section 19.


==============================================================================
6. GUI HIERARCHY
==============================================================================

GUI

↓

Window

↓

Container

↓

Panel

↓

Control

↓

Widget


Semua komponen GUI berasal dari struktur di atas.


==============================================================================
7. BASE CONTROL
==============================================================================

Seluruh Control harus diturunkan dari UIControl.

Struktur data UIControl BUKAN didefinisikan ulang di dokumen ini.
UIControl memakai SWidgetInfo, struct resmi yang didefinisikan di DATA_
CONTRACT_SPEC.md (LOCK) Section 18 (GUI CONTRACT): Widget ID, Name, Type,
Parent, Children, Enabled, Focused, Hovered, Theme, Dock, Bounds, Style,
Tooltip, Z Order, State.

Field manajemen (Visible, Selected, Locked) TIDAK dimiliki UIControl —
dibaca dari Object Registry (SObjectInfo, OBJECT_REGISTRY_SPEC.md Section
7) melalui Widget ID, sama seperti Drawing Contract.

Setiap UIControl yang dibuat WAJIB diregistrasikan ke Object Registry
sebagai Object Type "GUI Object" (OBJECT_REGISTRY_SPEC.md Section 8) —
tidak ada pengecualian "bila diregistrasikan" (DATA_CONTRACT_SPEC.md
Section 18 sudah diperjelas: WAJIB, bukan opsional), agar Visible/
Selected/Locked selalu konsisten dan dapat dicari lintas Framework
(Developer Mode, Debugging — OBJECT_REGISTRY_SPEC.md Section 19).


==============================================================================
8. STANDARD CONTROLS
==============================================================================

Framework menyediakan Control berikut. Setiap Control berkorespondensi
satu-satu dengan folder resmi PROJECT_STRUCTURE_SPEC.md Section 9,
Widget/ (T21).

Window                 → 04_GUI/Window/
Panel                   → 04_GUI/Panel/
Button                  → 04_GUI/Widget/Button/
Toggle Button           → 04_GUI/Widget/ToggleButton/
Check Box               → 04_GUI/Widget/Checkbox/
Radio Button            → 04_GUI/Widget/RadioButton/
Label                   → 04_GUI/Widget/Label/
Text Box                → 04_GUI/Widget/Textbox/
Password Box            → 04_GUI/Widget/PasswordBox/
Number Box              → 04_GUI/Widget/NumberBox/
Combo Box               → 04_GUI/Widget/ComboBox/
Drop Down               → 04_GUI/Widget/DropDown/
List Box                → 04_GUI/Widget/ListBox/
Tree View               → 04_GUI/Widget/Tree/
Table                   → 04_GUI/Widget/Table/
Tab Control             → 04_GUI/Widget/Tab/
Menu                    → 04_GUI/Widget/Menu/
Context Menu            → 04_GUI/Widget/ContextMenu/
Toolbar                 → 04_GUI/Widget/Toolbar/
Status Bar              → 04_GUI/Widget/StatusBar/
Scroll Bar              → 04_GUI/Widget/ScrollBar/
Scroll Area             → 04_GUI/Widget/ScrollArea/ (container scrollable, BEDA dari Scroll Bar -- T27 Sesi 23)
Progress Bar            → 04_GUI/Widget/ProgressBar/
Slider                  → 04_GUI/Widget/Slider/
Gauge                   → 04_GUI/Widget/Gauge/
Color Picker            → 04_GUI/Widget/ColorPicker/
Date Picker             → 04_GUI/Widget/DatePicker/
Time Picker             → 04_GUI/Widget/TimePicker/
Canvas                  → 04_GUI/Canvas/
Chart Widget            → 04_GUI/Widget/Chart/
Image                   → 04_GUI/Widget/Image/
Icon                    → 04_GUI/Widget/Icon/
Separator               → 04_GUI/Widget/Separator/
Group Box               → 04_GUI/Widget/GroupBox/


Seluruh module wajib menggunakan Control resmi.

Property Grid (Inspector Manager, Section 4) menggunakan folder
04_GUI/PropertyGrid/ — merupakan komposit dari beberapa Standard Control
di atas (Label, TextBox, ComboBox, dst.), bukan Control baru.


==============================================================================
9. WINDOW SYSTEM
==============================================================================

Framework mendukung.

Main Window

Child Window

Floating Window

Dock Window

Popup Window

Modal Window

Overlay Window

Tooltip Window


Window tidak boleh dibuat langsung oleh module.

Dock Window dikelola oleh Dock Manager (Section 4, folder 04_GUI/Docking/).

Tooltip Window dikelola oleh Tooltip Manager (Section 4, folder
04_GUI/Tooltip/).


==============================================================================
10. PANEL SYSTEM
==============================================================================

Panel dikelola oleh Panel Manager (Section 4, folder 04_GUI/Panel/).

Framework mendukung.

Left Panel

Right Panel

Top Panel

Bottom Panel

Center Panel

Floating Panel

Auto Hide Panel

Collapsible Panel


Panel dapat dipindahkan oleh pengguna.


==============================================================================
11. LAYOUT MANAGER
==============================================================================

Framework mendukung Layout.

Absolute

Dock

Anchor

Grid

Stack

Flow

Responsive


Seluruh Panel menggunakan Layout Manager.

Tidak diperbolehkan menghitung posisi secara manual.


==============================================================================
12. THEME INTEGRATION
==============================================================================

GUI TIDAK memiliki Theme System sendiri. Source of Truth penuh (Built-in
Theme, Color Palette, Typography, Icon System, Spacing, Border, Shadow,
Widget Style, Animation Style, Custom Theme, Live Theme Switch) adalah
THEME_SYSTEM_SPEC.md (LOCK) — GUI Framework hanya CONSUMER.

Peran GUI di sisi consumer:

- Widget Manager/Render Manager resolve IThemeService via Service
  Container (SERVICE_CONTAINER_SPEC.md Section 10) untuk membaca Style
  Token aktif — tidak pernah menyimpan Palette/warna sendiri.
- GUI subscribe ke EVT_THEME_CHANGED/EVT_THEME_APPLIED (EVENT_SYSTEM_
  SPEC.md Section 7, kategori Theme Event) untuk re-apply Style Token ke
  seluruh Widget Alive saat Theme berpindah.
- Field `Theme` dan `Style` pada SWidgetInfo (DATA_CONTRACT_SPEC.md
  Section 18) adalah foreign-key ke Style Token resmi, bukan nilai warna
  literal.

Pergantian Theme tidak memerlukan perubahan kode Widget.

Hardcoded Style/Color/Font pada Control dilarang (selaras CODING_
STANDARD.md Section 21, PROHIBITED PRACTICES).


==============================================================================
13. INPUT SYSTEM
==============================================================================

GUI harus menangani.

Mouse Move

Mouse Down

Mouse Up

Double Click

Right Click

Mouse Wheel

Drag

Drop

Resize

Keyboard

Shortcut

Focus

Hover


Seluruh Input diteruskan melalui Event Bus (EVENT_SYSTEM_SPEC.md Section
3 — Module hanya Publish/Subscribe, tidak pernah memanggil Module lain
secara langsung).


==============================================================================
14. FOCUS SYSTEM
==============================================================================

Framework mengatur Focus (Focus Manager, Section 4, folder 04_GUI/Focus/).

Focused Control

Hovered Control

Active Window

Selected Widget

Capture Mouse

Release Mouse


Hanya satu Control yang boleh memiliki Focus.

Perubahan Focus mempublish EVT_FOCUS_CHANGED (EVENT_SYSTEM_SPEC.md
Section 7, kategori GUI Event).


==============================================================================
15. ANIMATION SYSTEM
==============================================================================

GUI mendukung.

Fade

Slide

Scale

Move

Blink

Pulse

Expand

Collapse

Smooth Resize

Opacity

Highlight


Animation dikelola oleh Animation Manager. Kurva/durasi Animation
mengikuti Style Token dari Theme Service (Section 12) — Animation Style
tidak dihardcode di Control.


==============================================================================
16. NOTIFICATION SYSTEM
==============================================================================

Framework mendukung.

Toast Notification

Status Message

Popup Notification

Warning Dialog

Error Dialog

Confirmation Dialog

Progress Dialog


Notification tidak boleh dibuat langsung oleh module.

Notification Manager adalah komponen RENDERING wajib (Section 5) — selalu
tersedia terlepas dari status Optional "Notification Service"
(SERVICE_CONTAINER_SPEC.md Section 7). Module memicu Notification Manager
melalui Event (contoh: EVT_ERROR, EVT_WARNING — EVENT_SYSTEM_SPEC.md
Section 7, kategori Diagnostic Event), bukan pemanggilan langsung.


==============================================================================
17. SHORTCUT SYSTEM
==============================================================================

Framework mendukung Shortcut (Shortcut Manager, Section 4, folder
04_GUI/Shortcut/).

CTRL

ALT

SHIFT

Function Key

Mouse Combination


Shortcut harus dapat diubah melalui Configuration (CONFIGURATION_SPEC.md).

Shortcut yang terpicu mempublish EVT_SHORTCUT_TRIGGERED (EVENT_SYSTEM_
SPEC.md Section 7, kategori GUI Event).


==============================================================================
18. GUI EVENTS
==============================================================================

GUI Framework memakai kategori "GUI Event" resmi di EVENT_SYSTEM_SPEC.md
(LOCK) Section 7, BUKAN mendefinisikan Event sendiri.

EVT_BUTTON_CLICK

EVT_CHECKBOX_CHANGED

EVT_SLIDER_CHANGED

EVT_TAB_CHANGED

EVT_PANEL_MOVED

EVT_PANEL_RESIZED

EVT_WINDOW_OPENED

EVT_WINDOW_CLOSED

EVT_TEXT_CHANGED

EVT_MENU_SELECTED

EVT_FOCUS_CHANGED

EVT_SHORTCUT_TRIGGERED


GUI juga subscribe ke kategori "Theme Event" (Section 12) dan "Object
Event" (OBJECT_REGISTRY_SPEC.md Section 16, untuk Widget yang
diregistrasikan sebagai GUI Object).

Seluruh Event dikirim melalui Event Bus.


==============================================================================
19. GUI RULES
==============================================================================

Rule 1

Module tidak boleh membuat Object Chart.

--------------------------------------------------

Rule 2

Module tidak boleh menggambar GUI sendiri.

--------------------------------------------------

Rule 3

Semua GUI harus menggunakan Widget Framework.

--------------------------------------------------

Rule 4

GUI tidak boleh mengandung Business Logic.

--------------------------------------------------

Rule 5

GUI hanya mengirim Event.

--------------------------------------------------

Rule 6

GUI tidak boleh mengakses Trade Engine secara langsung.

--------------------------------------------------

Rule 7

GUI tidak boleh mengakses Domain Engine secara langsung.

--------------------------------------------------

Rule 8

GUI wajib menggunakan Theme (Theme Service, Section 12) — dilarang
Hardcoded Style/Color/Font.

--------------------------------------------------

Rule 9

Setiap UIControl wajib diregistrasikan ke Object Registry sebagai GUI
Object (Section 7).

--------------------------------------------------

Pelanggaran Rule 1-9 wajib dilaporkan sebagai Error, lihat Section 20
(ERROR HANDLING).


==============================================================================
20. ERROR HANDLING
==============================================================================

Pelanggaran GUI Rules (Section 19) dan kegagalan operasi GUI dilaporkan
memakai ERROR_HANDLING_SPEC.md (LOCK) kategori "GUI Error".

Format Error Code (ERROR_HANDLING_SPEC.md Section 8): GUI-NNN

Contoh.

GUI-001 — Widget dibuat tanpa registrasi ke Object Registry (Rule 9)

GUI-002 — Business Logic terdeteksi di Widget/Control (Rule 4)

GUI-003 — Akses langsung ke Trade Engine/Domain Engine dari GUI (Rule 6/7)

GUI-004 — Hardcoded Style/Color/Font terdeteksi (Rule 8)

GUI-005 — Window/Widget dibuat tanpa melalui GUI Manager resmi (Rule 1/2/3)

GUI-006 — Focus diberikan ke lebih dari satu Control bersamaan (Section 14)

Severity mengikuti 8-level LOGGING_SPEC.md; pelanggaran Rule pada
operasi tunggal umumnya ERROR (operasi ditolak), bukan CRITICAL/FATAL.


==============================================================================
21. PERFORMANCE TARGET
==============================================================================

GUI Refresh

Dirty Region Only

FPS Target

60 FPS

Widget Lookup

O(1) — index Hash Map by Widget ID (Object Registry index tunggal, lihat
OBJECT_REGISTRY_SPEC.md Section 20)

Layout Update

Incremental

Animation

Time Based

No Full Redraw


==============================================================================
22. FUTURE EXTENSION
==============================================================================

Multi Monitor

Touch Screen

High DPI

Custom Widget SDK

Widget Marketplace

Vector Icon

SVG Support

Accessibility

Voice Control

AI UI Assistant


Seluruh Extension harus tetap menggunakan GUI Framework.


==============================================================================
23. DOCUMENT STATUS
==============================================================================

Version

1.3 (RECONCILED, ARCHITECTURE LOCK)

Status

ARCHITECTURE LOCK

GUI Framework merupakan satu-satunya sistem antarmuka resmi
TradeAssistant Framework.

Seluruh Dashboard, Panel, Dialog, Widget, dan Control wajib
dibangun menggunakan spesifikasi ini.