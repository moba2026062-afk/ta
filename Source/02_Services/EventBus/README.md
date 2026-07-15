# Event Bus Service

## Deskripsi
Event Bus Service (`IEventBus` / `CEventBus`) adalah tulang punggung komunikasi (Loose Coupling) antar modul di TradeAssistant Framework sesuai dengan ketentuan `EVENT_SYSTEM_SPEC.md`.

## Fitur Utama
- **Prioritized Queueing**: Mengantrekan event berdasarkan 5 kategori prioritas (`CRITICAL`, `HIGH`, `NORMAL`, `LOW`, `BACKGROUND`) dengan pemrosesan FIFO untuk tingkat prioritas yang sama.
- **Sync & Async Publishing**: Mendukung penyebaran event secara instan (`Publish`) atau ditunda (`QueueEvent`) untuk didelegasikan kemudian melalui loop (`DispatchEvents`).
- **Loop Protection**: Proteksi otomatis untuk mencegah loop tak terbatas (Infinite Loop) pada pengiriman event sinkron, dengan memantau tumpukan aktif dan menetapkan batas kedalaman rekursi (maksimal 10 tingkat).
- **Diagnostics**: Pencatatan statistik jumlah event yang dipublish, dikumpulkan, dan didelegasikan secara berkala.
