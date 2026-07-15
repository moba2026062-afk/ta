# Service Container Service

## Deskripsi
Service Container Service (`CServiceContainer`) adalah pusat manajemen registrasi dan resolusi dependensi (Dependency Injection / Service Locator) di TradeAssistant Framework sesuai dengan ketentuan `SERVICE_CONTAINER_SPEC.md`.

## Fitur Utama
- **Type-Safe Registration & Resolution**: Menggunakan template dinamis MQL5 untuk meregistrasikan interface `Register<T>` dan menyelesaikan resolusi pointer interface `Resolve<T>` secara aman dan efisien.
- **Lifetime Management**: Mengelola referensi instans layanan (Singleton) secara seragam dan terpusat.
- **Dynamic Type Detection**: Memanfaatkan penamaan tipe dinamis `typename(T)` sehingga meminimalkan konfigurasi manual string key dan mencegah drift arsitektural.
