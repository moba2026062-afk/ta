# Scheduler & Time Service

## Deskripsi
Scheduler & Time Service (`IScheduler` / `CScheduler`) mengintegrasikan manajemen penjadwalan berkala (Timer Job Queue) dengan mesin waktu Wall-clock (Local & GMT) sesuai dengan keputusan `D13` pada progress ledger.

## Fitur Utama
- **Unified Clock Engine**: Mengatur konversi waktu Local-to-GMT dan GMT-to-Local secara cepat dengan caching GMT offset awal.
- **Priority Job Queuing**: Mendukung pendaftaran `CSchedulerJob` berbasis pewarisan orientasi objek, mengeksekusi method `Execute()` secara terjadwal berdasarkan interval waktu detik.
- **Low-Overhead Execution**: Dirancang khusus untuk hot path dalam event loop terminal (`OnTimer`) MetaTrader 5 tanpa memicu dynamic allocation terus menerus.
