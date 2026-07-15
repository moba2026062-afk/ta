# ==============================================================================
# TradeAssistant Framework Specification
# ==============================================================================
#
# Document : DRAW_ENGINE_SPEC.md
# Project  : TradeAssistant Framework
# Version  : 1.6 (RECONCILED, ARCHITECTURE LOCK)
# Status   : ARCHITECTURE LOCK
#
# Depends On :
#     FRAMEWORK_SPEC.md
#     DATA_CONTRACT_SPEC.md
#     OBJECT_REGISTRY_SPEC.md
#     THEME_SYSTEM_SPEC.md
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.0 -> v1.4) -- Sesi 1 s.d 27
# ------------------------------------------------------------------------------
# Penentuan target 10.000+ object, implementasi Hit Test, dan integrasi
# Style System dengan Theme Service.
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.4 -> v1.5) -- Sesi 28
# ------------------------------------------------------------------------------
# Implementasi Temuan MAJOR-002:
# 1. Integrasi SZoneContext sebagai input utama untuk penggambaran area (Zone).
# 2. Renderer kini bersifat generik terhadap tipe zona (OB/FVG/Liq/SR).
#
# ------------------------------------------------------------------------------
# RECONCILIATION NOTE (v1.5 -> v1.6) -- Sesi 29 (Menutup VALID-002)
# ------------------------------------------------------------------------------
# Pembersihan pipeline rendering: Penghapusan Switch-Case spesifik engine
# (OB/FVG/Liq) di dalam Renderer. Seluruh elemen area kini dirender
# berdasarkan abstraksi SZoneContext.
# Penegasan bahwa Drawing Engine tidak memiliki hak untuk memodifikasi
# metadata zona, hanya merender kondisi State yang dikirim oleh Domain.
#
# Keputusan User, Sesi 29.
# ==============================================================================

# 1. PURPOSE

Drawing Engine merupakan satu-satunya sistem rendering resmi TradeAssistant
Framework. Seluruh object visual yang muncul pada Chart MT5 wajib dibuat,
diperbarui, dan dihapus melalui engine ini.

Drawing Engine berfungsi sebagai abstraction layer yang memisahkan logika
bisnis trading dari API grafis MetaTrader 5 yang primitif.


==============================================================================
2. OBJECTIVES
==============================================================================

Drawing Engine harus memenuhi syarat:
• High Performance: Mampu menangani 10.000+ objek tanpa menurunkan FPS.
• Layer Based: Mendukung stacking order objek visual.
• Dirty Update: Hanya menggambar ulang objek yang berubah statusnya.
• Theme Aware: Sinkronisasi warna otomatis saat Theme berganti.
• Animation Ready: Mendukung transisi visual yang halus (Fade/Slide).
• Event Driven: Bereaksi terhadap perintah eksternal melalui Event Bus.


==============================================================================
3. HIGH LEVEL ARCHITECTURE
==============================================================================

Domain Engine / GUI
↓
SZoneContext (Abstraksi Zona) / SObjectInfo
↓
Drawing API
↓
Drawing Manager
↓
Layer Manager
↓
Renderer
↓
MT5 Chart Objects

Drawing Engine tidak mengenal "Order Block" atau "Fair Value Gap" secara
spesifik; engine ini hanya mengenal "Generic Zone" dari SZoneContext.


==============================================================================
4. DRAWING COMPONENTS
==============================================================================

Framework terdiri dari:
- Drawing Manager: Koordinator utama seluruh operasi render.
- Renderer: Pelaksana teknis pemanggilan fungsi MT5 (ObjectCreate, dsb).
- Layer Manager: Pengelola urutan visual (Z-Index).
- Primitive Factory: Pembuat objek dasar (Line, Rectangle, Text).
- Hit Test Manager: Pendeteksi interaksi mouse terhadap objek.
- Viewport Manager: Culling objek yang berada di luar layar aktif.


==============================================================================
5. SERVICE IDENTITY
==============================================================================

Drawing Engine bertindak sebagai fasilitator visual yang mengonsumsi:
- IObjectRegistry: Untuk pendaftaran status dan ownership objek.
- IThemeService: Untuk pengambilan nilai warna dan font token.
- IEventBus: Sebagai jalur penerimaan instruksi render dari module lain.
- SZoneContext: Kontrak data universal untuk seluruh objek area Domain.


==============================================================================
6. DRAWING PIPELINE
==============================================================================

1. Request: Module mengirim data (SZoneContext/SObjectInfo) via API.
2. Validation: Validasi koordinat harga dan waktu.
3. Translation: Konversi data domain ke koordinat piksel dan tipe objek MT5.
4. Queue: Perintah dimasukkan ke dalam Drawing Queue.
5. Execution: Renderer memproses queue pada siklus OnChartEvent/OnTimer.
6. Registry Update: Sinkronisasi status 'Dirty' ke Object Registry.


==============================================================================
7. DRAWING OBJECT TYPES
==============================================================================

1. Primitive Objects:
   Point, Line, Ray, Rectangle, Circle, Triangle, Text, Label, Bitmap.

2. Smart Objects (SZoneContext Based):
   Seluruh zona SMC (OB, FVG, Liq, SR) direpresentasikan sebagai
   abstraksi "Zone" yang memiliki atribut Top, Bottom, Start, End, dan Opacity.


==============================================================================
8. SMART OBJECT RENDERING
==============================================================================

Renderer menggunakan satu fungsi generik `RenderZone(SZoneContext)` untuk
menggambar seluruh area SMC. Pembedaan visual (warna/label) dilakukan
berdasarkan atribut `SourceType` yang ada di dalam kontrak data, bukan
berdasarkan logika percabangan engine di dalam Renderer.


==============================================================================
9. DRAWING LAYERS
==============================================================================

Urutan Stacking (Bawah ke Atas):
Layer 00: Background
Layer 20: Price Overlay
Layer 50: Domain Zones (OB, FVG, Liq, SR)
Layer 80: Signal Markers
Layer 100: Dashboard & GUI
Layer 140: Debug Info


==============================================================================
10. DRAW COMMANDS
==============================================================================

Setiap interaksi visual dikendalikan oleh perintah:
Create | Update | Move | Resize | Show | Hide | Lock | Select | Delete | Reset


==============================================================================
11. OBJECT IDENTIFICATION
==============================================================================

Drawing Engine mengidentifikasi objek menggunakan:
- Object ID (SSOT dari Registry).
- Nama MT5 dihasilkan secara otomatis: "TA_OBJ_[ID]".
Dilarang memanipulasi objek MT5 secara langsung berdasarkan nama string tanpa
melalui Drawing Manager.


==============================================================================
12. STYLE INTEGRATION
==============================================================================

Drawing Engine dilarang menyimpan warna literal (misal: clrRed).
Engine wajib meminta warna dari IThemeService berdasarkan token gaya
yang diterima dari SZoneContext (misal: `BaseColorToken`).


==============================================================================
21. PERFORMANCE TARGET
==============================================================================

- Object Lookup: O(1).
- Draw Queue Processing: < 1ms per frame.
- Frame Rate: Stabil 60 FPS (atau mengikuti terminal).


==============================================================================
24. DOCUMENT STATUS
==============================================================================

Version: 1.6
Status : ARCHITECTURE LOCK