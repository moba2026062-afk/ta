# ==============================================================================
# TradeAssistant Framework Specification
# ==============================================================================
#
# Document : THEME_SYSTEM_SPEC.md
# Project  : TradeAssistant Framework
# Version  : 1.3 (RECONCILED, ARCHITECTURE LOCK)
# Status   : ARCHITECTURE LOCK
#
# Depends On :
#     FRAMEWORK_SPEC.md
#     SERVICE_CONTAINER_SPEC.md
#     STATE_MACHINE_SPEC.md
#     CONFIGURATION_SPEC.md
#     CODING_STANDARD.md
#     ERROR_HANDLING_SPEC.md
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.0 -> v1.1) — Sesi 5, audit GUI_FRAMEWORK_SPEC.md
# ------------------------------------------------------------------------------
# T22 (PROGRESS_LEDGER.md Sesi 5): Depends On sebelumnya mengarah ke
# GUI_FRAMEWORK_SPEC.md dan DRAW_ENGINE_SPEC.md — melanggar PROJECT_
# STRUCTURE_SPEC.md Section 27 (LOCK, "Dependency hanya boleh mengarah ke
# bawah"). Theme Service berada di Layer Services (Core Service resmi,
# SERVICE_CONTAINER_SPEC.md Section 6), DI BAWAH GUI dan Drawing. Kedua
# entry dihapus; arah yang benar adalah GUI_FRAMEWORK_SPEC.md dan DRAW_
# ENGINE_SPEC.md yang depends on dokumen ini (rekurensi pola T9, sama
# seperti OBJECT_REGISTRY_SPEC.md Sesi 4). UI_UX_GUIDELINE.md dihapus dari
# Depends On dengan alasan sama — UI/UX Guideline adalah dokumen guideline
# lintas-layer yang mengacu ke Theme System, bukan sebaliknya.
#
# SERVICE_CONTAINER_SPEC.md, STATE_MACHINE_SPEC.md, CODING_STANDARD.md,
# ERROR_HANDLING_SPEC.md ditambahkan — Theme Service adalah Core Service
# Singleton (Startup Order posisi ke-8, OBJECT_REGISTRY_SPEC.md Section 5)
# dan dokumen ini sebelumnya tidak pernah mengikat diri ke identitas
# Service-nya sendiri secara formal.
#
# Keputusan User (rekomendasi Architect), Sesi 5.
# ==============================================================================
# RECONCILIATION NOTE (v1.1 -> v1.2) -- Sesi 11, audit CONFIGURATION_SPEC.md (C8)
# ==============================================================================
# Dokumen ini mencantumkan CONFIGURATION_SPEC.md sebagai dependency sejak
# awal tapi tidak pernah benar-benar merujuknya di badan dokumen manapun --
# padahal CONFIGURATION_SPEC.md menyebut "Theme" sebagai kategori config di
# 4 tempat berbeda tanpa disambiguasi kepemilikan. Diperbaiki: ditambahkan
# catatan disambiguasi di Section 19 (THEME FILE STRUCTURE) -- Resources/
# Theme/ menyimpan definisi Theme (milik dokumen ini), CONFIGURATION_SPEC.md
# hanya menyimpan REFERENSI Theme mana yang aktif, dibaca Theme Service via
# Resolve(IConfiguration).
#
# Keputusan User, Sesi 11.
# ==============================================================================
# RECONCILIATION NOTE (v1.2 -> v1.3) -- Sesi 17, menutup Temuan 1 (audit
# lintas-dokumen naming IWorkspace/ITheme)
# ------------------------------------------------------------------------------
# SERVICE_CONTAINER_SPEC.md Section 16 sebelumnya masih menulis ITheme/
# CTheme, tidak sinkron dengan IThemeService/CThemeService dokumen ini.
# Termasuk inkonsistensi internal dokumen ini sendiri (Section 3 vs catatan
# baris 658, sebelumnya sempat berbeda penulisan). Diperbaiki: seluruh
# rujukan Interface/Implementation di dokumen ini disamakan penuh ke
# IThemeService/CThemeService; domino ke SERVICE_CONTAINER_SPEC.md Section
# 16 (v1.3->v1.4, lihat RECONCILIATION NOTE dokumen tersebut).
#
# CATATAN RETROAKTIF (ditambahkan Sesi 18): entri changelog ini ditulis
# ulang Sesi 18 karena Sesi 17 menaikkan header ke v1.3 TANPA menambahkan
# blok RECONCILIATION NOTE ini -- gap ditemukan pada audit full-sweep Sesi
# 18 (Temuan 6, PROGRESS_LEDGER.md).
#
# Keputusan User, Sesi 17 (dicatat ulang Sesi 18).
# ==============================================================================

# 1. PURPOSE

Theme System merupakan sistem resmi untuk mengendalikan
seluruh tampilan visual TradeAssistant Framework.

Semua warna, font, icon, spacing, border,
shadow, animation, drawing, dashboard,
widget, panel, dan chart wajib berasal
dari Theme System.

Hardcoded Style dilarang.


==============================================================================
2. OBJECTIVES
==============================================================================

Theme System harus memenuhi.

• Modular

• Dynamic

• Live Preview

• High Performance

• Consistent

• Fully Customizable

• Dark Mode

• Light Mode

• High Contrast

• Enterprise Ready


==============================================================================
3. THEME PHILOSOPHY
==============================================================================

Application

↓

Workspace

↓

Theme

↓

Palette

↓

Style Token

↓

Widget Style

↓

Drawing Style

↓

Rendering


Tidak ada Widget yang menentukan
warnanya sendiri.

CATATAN SERVICE IDENTITY (ditambahkan Sesi 5): Theme BUKAN Module biasa.
Theme adalah Core Service resmi Framework (SERVICE_CONTAINER_SPEC.md
Section 6, Lifetime Singleton). Naming: Interface IThemeService,
Implementation CThemeService (CODING_STANDARD.md Section 8). Lokasi
folder: 02_Services/Theme/ (bukan 04_GUI/Theme/ — folder 04_GUI/Theme/
pada PROJECT_STRUCTURE_SPEC.md Section 9 menampung consumer/applier
Theme di sisi GUI, lihat GUI_FRAMEWORK_SPEC.md Section 12). Startup Order
posisi ke-8 dari 10 Core Service (OBJECT_REGISTRY_SPEC.md Section 5,
STATE_MACHINE_SPEC.md Section 5 State LOADING_SERVICES). Module TIDAK
BOLEH membuat instance CThemeService sendiri — wajib resolve IThemeService
melalui Service Container (SERVICE_CONTAINER_SPEC.md Section 10).


==============================================================================
4. THEME HIERARCHY
==============================================================================

Theme

↓

Palette

↓

Typography

↓

Icon

↓

Spacing

↓

Border

↓

Shadow

↓

Animation

↓

Widget Style

↓

Drawing Style


==============================================================================
5. BUILT-IN THEMES
==============================================================================

Framework menyediakan.

Professional Dark

Professional Light

TradingView Dark

TradingView Light

Bloomberg

Visual Studio Dark

Visual Studio Light

Midnight Blue

Classic MT5

High Contrast

Semua Theme dapat dimodifikasi.


==============================================================================
6. COLOR PALETTE
==============================================================================

Theme memiliki Color Token.

Primary

Secondary

Accent

Success

Warning

Danger

Information

Background

Surface

Panel

Window

Border

Selection

Hover

Pressed

Disabled

Highlight

Grid

Axis

Chart Background

Bull Candle

Bear Candle

Bull Volume

Bear Volume

Long Position

Short Position


Semua menggunakan Token.

Tidak menggunakan RGB langsung.


==============================================================================
7. TYPOGRAPHY
==============================================================================

Font Theme.

Primary Font

Secondary Font

Monospace

Title Font

Header Font

Body Font

Caption Font

Tooltip Font

Status Font

Console Font


Font diatur melalui Theme.


==============================================================================
8. ICON SYSTEM
==============================================================================

Icon Theme.

General

Trading

Drawing

Workspace

Panel

Menu

Toolbar

Status

Notification

Dashboard

AI

Plugin

Developer


Icon mendukung Dark & Light Theme.


==============================================================================
9. SPACING SYSTEM
==============================================================================

Spacing menggunakan Token.

XS

S

M

L

XL

XXL


Margin dan Padding
tidak boleh Hardcoded.


==============================================================================
10. BORDER SYSTEM
==============================================================================

Border terdiri dari.

Radius

Thickness

Color

Selected Style

Focused Style

Hover Style

Pressed Style

Disabled Style


==============================================================================
11. SHADOW SYSTEM
==============================================================================

Shadow terdiri dari.

Panel Shadow

Popup Shadow

Window Shadow

Tooltip Shadow

Dialog Shadow

Floating Window Shadow

Context Menu Shadow


Semua Shadow berasal dari Theme.


==============================================================================
12. WIDGET STYLE
==============================================================================

Setiap Widget memiliki Style.

Background

Foreground

Border

Icon

Font

Padding

Margin

Animation

Focus

Hover

Pressed

Disabled


==============================================================================
13. DRAWING STYLE
==============================================================================

Drawing Engine menggunakan.

Trend Color

Support Color

Resistance Color

Liquidity Color

Order Block Color

FVG Color

Mitigation Color

BOS Color

CHOCH Color

POI Color

Signal Color

Risk Color

Session Color


Semua berasal dari Theme.


==============================================================================
14. DASHBOARD STYLE
==============================================================================

Dashboard memiliki Theme.

Header

Sidebar

Toolbar

Panel

Grid

Table

Chart

Statistic

Notification

Status Bar


Semua sinkron dengan Theme.


==============================================================================
15. CHART STYLE
==============================================================================

Chart Theme.

Background

Grid

Axis

Price Line

Crosshair

Current Candle

Historical Candle

Volume

Session

Watermark

Selection

Drawing Preview


==============================================================================
16. ANIMATION STYLE
==============================================================================

Theme mengatur.

Animation Speed

Fade

Slide

Scale

Hover

Selection

Open

Close

Notification

Transition

Duration

Easing


Semua Animation dapat dimatikan.


==============================================================================
17. LIVE THEME SWITCH
==============================================================================

Framework mendukung.

Realtime Theme Change

No Restart

No Reload Workspace

No Reload Chart

No Data Loss

No Flicker

Instant Refresh


==============================================================================
18. CUSTOM THEME
==============================================================================

User dapat membuat Theme.

Color

Font

Spacing

Border

Shadow

Animation

Widget

Drawing

Dashboard

Chart


Theme dapat diekspor.


==============================================================================
19. THEME FILE STRUCTURE
==============================================================================

Resources/

Theme/

├── ProfessionalDark/

├── ProfessionalLight/

├── TradingViewDark/

├── Bloomberg/

├── Classic/

├── User/

└── Shared/


Catatan Disambiguasi (ditambahkan Sesi 11, audit CONFIGURATION_SPEC.md C8):
Resources/Theme/ menyimpan DEFINISI Theme (palet warna, token style --
Section 6). Theme mana yang AKTIF (per Framework/Workspace/User) adalah
nilai referensi yang dikelola CONFIGURATION_SPEC.md (kategori "Theme
Configuration", Section 5, dan field "Theme" di Section 10/11/14) --
Theme Service (IThemeService/CThemeService) membaca referensi ini via
Resolve(IConfiguration) saat Initialize, bukan menyimpan salinan
konfigurasi sendiri. CONFIGURATION_SPEC.md tidak memiliki hak mengubah
isi/definisi Theme itu sendiri, hanya menyimpan PILIHAN Theme mana yang
aktif.


==============================================================================
20. THEME EVENTS
==============================================================================

Theme Service memakai kategori "Theme Event" resmi di EVENT_SYSTEM_SPEC.md
(LOCK) Section 7, BUKAN mendefinisikan Event sendiri.

EVT_THEME_LOADED

EVT_THEME_CHANGED

EVT_THEME_APPLIED

EVT_THEME_IMPORTED

EVT_THEME_EXPORTED

EVT_THEME_RESET

EVT_THEME_UPDATED


Semua perubahan menghasilkan Event. Seluruh Event bersifat frekuensi
rendah (user/state-driven) — tidak ada pengecualian seperti Update/Move
pada Object Registry.


==============================================================================
21. PERFORMANCE TARGET
==============================================================================

Theme Load

<100 ms

Theme Apply

<150 ms

Theme Switch

<250 ms

Widget Refresh

Incremental

Chart Refresh

Incremental

No Full Repaint


==============================================================================
22. THEME RULES
==============================================================================

Rule 1

Tidak boleh Hardcoded Color.

--------------------------------------------------

Rule 2

Tidak boleh Hardcoded Font.

--------------------------------------------------

Rule 3

Tidak boleh Hardcoded Border.

--------------------------------------------------

Rule 4

Semua Widget wajib Theme Aware.

--------------------------------------------------

Rule 5

Semua Drawing wajib Theme Aware.

--------------------------------------------------

Rule 6

Semua Dashboard wajib Theme Aware.

--------------------------------------------------

Rule 7

Theme wajib dapat di Export.

--------------------------------------------------

Rule 8

Theme wajib mendukung Live Switching.


==============================================================================
23. REVIEW CHECKLIST
==============================================================================

Reviewer memastikan.

□ Semua Widget mengikuti Theme.

□ Semua Panel mengikuti Theme.

□ Semua Drawing mengikuti Theme.

□ Tidak ada Hardcoded RGB.

□ Tidak ada Hardcoded Font.

□ Tidak ada Hardcoded Shadow.

□ Dark Mode benar.

□ Light Mode benar.

□ High Contrast benar.

□ Performance sesuai target.


==============================================================================
24. FUTURE EXTENSION
==============================================================================

Theme Marketplace

Online Theme Library

AI Theme Generator

Theme Synchronization

Multi Workspace Theme

Per Monitor Theme

Dynamic Day/Night Theme

Trading Session Theme

Custom Icon Pack

Animated Theme


Semua Extension tetap mengikuti Theme Framework.


==============================================================================
25. DOCUMENT STATUS
==============================================================================

Version

1.0

Status

ARCHITECTURE LOCK


Theme System Specification merupakan standar resmi
pengaturan tampilan TradeAssistant Framework.

Seluruh GUI, Dashboard, Widget,
Drawing Engine, Chart, Panel,
Workspace, Plugin UI, dan AI Interface
wajib menggunakan Theme System ini.

Tidak diperbolehkan membuat sistem styling
di luar Theme Framework tanpa Architecture Review.