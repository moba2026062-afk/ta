# Changelog - Logger Module (02_Services/Logger)

## v1.0 - Sesi 35 (Task 107)

- Implementasi awal Async Queue Logger sesuai `LOGGING_SPEC.md` v1.2.
- File dibuat: `ILogger.mqh`, `CLogger.mqh`, `LoggerTypes.mqh`,
  `LoggerConstants.mqh`, `LoggerConfiguration.mqh`, `LoggerEvents.mqh`,
  `README.md`, `CHANGELOG.md`, `Tests/`.
- Rotation: Daily saja (Weekly/Monthly dicatat sebagai Spec Debt).
- Dev Mode gate (CONFIGURATION_SPEC Section 11) diimplementasikan di
  `CLogger::ShouldDiscard()` sebagai satu-satunya titik kontrol TRACE/DEBUG.
- `LogError()` disediakan sebagai jembatan ke `SError` (Task 106).
- `LogEntry()` disediakan sebagai jalur raw untuk Bootstrap Log Buffer
  (Task 112 lanjutan) -- belum ada pemanggil aktual pada Task 107.
- `LoggerEvents.mqh` menyiapkan nama Event `EVT_LOG_*` -- BELUM dipancarkan
  karena Event Bus (Task 2xx) belum diimplementasikan.
- Wiring ke `CConfiguration` (Task 108) BELUM ada -- `SLoggerConfig` diisi
  manual oleh pemanggil `Init()`.
