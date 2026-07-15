# Logger Module (02_Services/Logger)

Task 107 - Implementasi Async Queue Logger sesuai `LOGGING_SPEC.md` v1.2.

## Isi Module

| File                       | Peran                                                            |
|-----------------------------|-------------------------------------------------------------------|
| `ILogger.mqh`               | Interface resmi (SERVICE_CONTAINER_SPEC Section 16: ILogger/CLogger). |
| `CLogger.mqh`                | Implementasi Async Queue Logger (Ring Buffer + Flush ke file).      |
| `LoggerTypes.mqh`            | `ENUM_TA_LOG_CATEGORY`, `ENUM_TA_LOG_ROTATION_POLICY`, `SLogEntry`.  |
| `LoggerConstants.mqh`        | Konstanta khusus Logger (kapasitas queue, path, retensi default).  |
| `LoggerConfiguration.mqh`    | `SLoggerConfig` -- parameter untuk `CLogger::Init()`.               |
| `LoggerEvents.mqh`           | Nama Event `EVT_LOG_*` (disiapkan, belum dipancarkan -- Event Bus belum ada). |
| `Tests/`                     | Placeholder untuk Unit Test Task 1101 dst.                          |

## Cara Pakai (sampai Service Container/Task 108 tersedia)

```mql5
#include "Source/02_Services/Logger/CLogger.mqh"

CLogger g_logger;

int OnInit()
{
   SLoggerConfig cfg;
   cfg.Reset();
   cfg.framework_version = TA_FRAMEWORK_VERSION;
   cfg.dev_mode          = true;   // sementara manual, lih. Catatan Cakupan LoggerConfiguration.mqh
   cfg.min_level         = TA_LOG_LEVEL_DEBUG;

   if(!g_logger.Init(cfg))
      return INIT_FAILED;

   g_logger.Info(TA_LOG_CATEGORY_APPLICATION, "MyEA", __FUNCTION__, "EA started");
   return INIT_SUCCEEDED;
}

void OnTimer()
{
   g_logger.Flush();   // WAJIB dari OnTimer/Scheduler, JANGAN dari OnTick.
}

void OnDeinit(const int reason)
{
   g_logger.Shutdown();
}
```

## Batasan yang Diketahui (Spec Debt, lihat header setiap file untuk detail)

1. Rotation hanya mendukung **Daily** (Weekly/Monthly belum diimplementasikan).
2. Pemetaan `ENUM_TA_LOG_CATEGORY` -> Storage Folder adalah interpretasi (Section 14
   hanya merinci 9 folder untuk 19 Category) -- lihat `LoggerConstants.mqh`.
3. Field `memory_usage_kb` dan `cpu_usage_percent` pada `SLogEntry` belum diisi
   otomatis (didelegasikan ke Diagnostics Service, Task 109).
4. `LoggerEvents.mqh` berisi nama Event yang **belum dipancarkan** (Event Bus,
   Task 2xx, belum diimplementasikan).
5. Wiring ke `CConfiguration` (Task 108) belum ada -- `SLoggerConfig` diisi manual.

Lihat `PROGRESS_LEDGER.md` Sesi 35 untuk rincian audit dan keputusan lengkap.
