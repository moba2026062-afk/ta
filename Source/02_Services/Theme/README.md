# Theme Manager Service

## Deskripsi
Theme Manager Service (`IThemeManager` / `CThemeManager`) menangani pemetaan token gaya visual terpusat (Style Token Registry), pelacakan tema aktif, dan pengalihan palet warna (Dark & Light) secara dinamis sesuai dengan `THEME_SYSTEM_SPEC.md`.

## Fitur Utama
- **Centralized Style Token Registry**: Memetakan token gaya abstrak (seperti `COLOR_BG`, `COLOR_TEXT_PRIMARY`, `COLOR_BORDER`) ke nilai warna fisik yang sesungguhnya sesuai skema tema aktif.
- **Dynamic Palette Switching**: Mendukung pengalihan instan tema visual antara mode gelap (`Dark`) dan mode terang (`Light`).
- **Theme Changed Events**: Terintegrasi erat dengan Event Bus, memancarkan event `EVT_THEME_CHANGED` secara otomatis ke seluruh widget GUI terdaftar untuk melakukan re-apply style secara instan.
