# Memory Manager Service

## Deskripsi
Memory Manager Service (`IMemoryManager` / `CMemoryManager`) adalah sistem audit alokasi memori dinamis terpusat untuk mendeteksi dan melaporkan kebocoran pointer objek (Memory Leaks) pada TradeAssistant Framework sesuai dengan standar `CODING_STANDARD.md`.

## Fitur Utama
- **Pointer Allocation Tracking**: Melacak alokasi pointer aktif (`Track`) dan mencatat metadata file alokasi, nomor baris, nama kelas, dan timestamp alokasi.
- **Leak Detection**: Menyediakan laporan komprehensif (`ReportLeaks`) saat de-inisialisasi sistem jika terdapat pointer yang belum dibebaskan dari memori, sangat berguna selama fase pengembangan.
- **Low-Overhead registry**: Implementasi pencarian terisolasi yang dioptimalkan untuk hot alokasi tanpa mengorbankan performa eksekusi hot path.
