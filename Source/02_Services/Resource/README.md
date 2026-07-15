# Resource Manager Service

## Deskripsi
Resource Manager Service (`IResourceManager` / `CResourceManager`) menyediakan mekanisme abstraksi dan pelokalan jalur berkas sumber daya fisik (seperti berkas Ikon bmp, gambar, suara wav) yang dikonsumsi oleh Widget GUI dan Plugin pada TradeAssistant Framework.

## Fitur Utama
- **Unified Resource Mapping**: Memetakan ID sumber daya abstrak (misal: `ICON_BUY`, `ICON_SELL`, `ICON_WARNING`) ke jalur direktori fisik yang sesungguhnya di MetaTrader 5 secara terpusat.
- **Dynamic Extensibility**: Memungkinkan pendaftaran dinamis (`RegisterResource`) oleh plugin pihak ketiga sehingga tidak mengotori konfigurasi statis core.
- **Dll-Free Execution**: Dirancang murni menggunakan API lokal dan konvensi path internal MQL5 tanpa memerlukan aktivasi DLL eksternal.
