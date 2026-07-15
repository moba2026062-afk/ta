# Plugin Manager Service

## Deskripsi
Plugin Manager Service (`IPluginManager` / `CPluginManager`) mengatur seluruh siklus hidup (Discovery, Validasi, Registrasi, Pemuatan, Memulai, Menghentikan, dan Unload) ekstensi pihak ketiga (Plugins) di TradeAssistant Framework sesuai dengan ketentuan `PLUGIN_SDK_SPEC.md`.

## Fitur Utama
- **Standardized IPlugin Interface**: Memaksakan kepatuhan kontrak `IPlugin` pada seluruh plugin pihak ketiga untuk memastikan interoperabilitas siklus hidup standar.
- **Unified Lifecycle Orchestration**: Mengatur alur pemuatan plugin secara asinkron dari registrasi (`RegisterPlugin`), inisialisasi (`LoadPlugins`), hingga eksekusi aktif (`StartPlugins`).
- **Plugin Lifecycle Events**: Memancarkan event-event terstruktur ke Event Bus (misal: `EVT_PLUGIN_REGISTERED`, `EVT_PLUGIN_INITIALIZED`, `EVT_PLUGIN_STARTED`, `EVT_PLUGIN_STOPPED`) untuk mempermudah monitoring status kesehatan plugin.
