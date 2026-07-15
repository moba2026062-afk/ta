# Object Registry Service

## Deskripsi
Object Registry Service (`IObjectRegistry` / `CObjectRegistry`) bertindak sebagai single source of truth (SSOT) identitas dan siklus hidup seluruh objek (GUI, Drawing, Domain Zone, dan Plugin) di TradeAssistant Framework sesuai ketentuan `OBJECT_REGISTRY_SPEC.md`.

## Fitur Utama
- **Absolute Ownership (VALID-004)**: Menegakkan aturan keamanan kepemilikan yang sangat ketat. Hanya modul pengirim pertama (Owner) yang diizinkan memodifikasi atau menghapus objek bersangkutan.
- **Capacity Optimized Registry**: Didesain khusus untuk menampung pendaftaran aktif hingga 10.000+ objek visual MT5 secara aman tanpa kebocoran performa.
- **Centralized Event Notification**: Terintegrasi penuh dengan Event Bus untuk mengirimkan sinyal visualisasi (`EVT_OBJECT_REGISTERED`, `EVT_OBJECT_REMOVED`) ketika objek ditambah atau dihapus.
