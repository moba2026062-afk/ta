# Performance Monitor & Metrics Collector Service

## Deskripsi
Performance Monitor Service (`IPerformanceMonitor` / `CPerformanceMonitor`) bertindak sebagai antarmuka tingkat tinggi untuk memantau performa fungsi, timing eksekusi blok kode, dan melakukan agregasi metrik performa di bawah TradeAssistant Framework sesuai dengan target `PERFORMANCE_SPEC.md`.

## Fitur Utama
- **High-Level Timings**: Menyediakan pembungkus sederhana (`StartMetric` & `EndMetric`) untuk melacak durasi eksekusi fungsi/metrik performa spesifik.
- **Diagnostics Delegation**: Mendelegasikan pencatatan secara efisien ke Diagnostics Service (`IDiagnostics`) terpusat untuk menghindari duplikasi kode dan memusatkan audit data performa.
- **Zero-Alloc Footprint**: Menggunakan pelacakan berbasis referensi tipe data sederhana yang aman untuk hot path eksekusi.
