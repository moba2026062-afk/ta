# State Machine Service

## Deskripsi
State Machine Service (`IStateMachine` / `CStateMachine`) adalah pengendali siklus hidup terpusat untuk mendefinisikan status aplikasi (Framework States) TradeAssistant secara aman dan deterministik sesuai dengan `STATE_MACHINE_SPEC.md`.

## Fitur Utama
- **Happy Path Validation**: Memvalidasi seluruh transisi state aplikasi untuk memastikan tidak ada lompatan state ilegal, menjaga ketepatan jalannya aplikasi (Happy Path).
- **Failure Path Handling**: Mengarahkan transisi aman ke state `ERROR` bila terjadi malfungsi sistem/kegagalan service kritis, disusul penutupan layanan (`SHUTDOWN` -> `TERMINATED`).
- **State Change Events**: Memancarkan event spesifik (seperti `EVT_APP_READY`, `EVT_APP_START`, `EVT_APP_PAUSE`, `EVT_APP_RESUME`, `EVT_APP_STOP`) secara otomatis ke Event Bus untuk menyinkronkan reaksi modul-modul lain di sistem.
