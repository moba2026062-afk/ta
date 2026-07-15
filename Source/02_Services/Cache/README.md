# Cache Manager Service

## Deskripsi
Cache Manager Service (`ICacheManager` / `CCacheManager`) adalah sistem penyimpanan sementara Key-Value lokal yang mendukung waktu hidup objek (TTL - Time to Live), eviksi kedaluwarsa proaktif dan pasif, serta pembungkus tipe data yang aman (Strong Typing Helpers).

## Fitur Utama
- **TTL & Expiration Management**: Menyimpan data dengan opsi batasan waktu kedaluwarsa (dalam detik). Data otomatis tidak valid begitu melewati masa hidupnya.
- **Passsive & Active Eviction**: Melakukan eviksi otomatis secara pasif saat pemanggilan pembacaan (`GetString` / `GetInt` / `GetDouble`) serta eviksi proaktif menyeluruh lewat `EvictExpired`.
- **Typed Accessors**: Menyediakan helper akses instan bertipe kuat untuk string, bilangan bulat (integer), dan bilangan desimal (double) tanpa mengharuskan konversi tipe manual di sisi caller.
