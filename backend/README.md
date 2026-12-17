# Backend C++ SmartRetail POS

Backend menggunakan C++17, Crow, dan MariaDB Connector/C (kompatibel dengan server MySQL).

## Dependensi

- CMake 3.20+
- Compiler C++17 (GCC, Clang, atau MSVC yang sesuai)
- Crow C++ web framework beserta konfigurasi CMake
- MariaDB Connector/C development package
- MySQL 8.0+

Pada Ubuntu/Debian, paket Connector/C biasanya tersedia sebagai `libmariadb-dev` dan `pkg-config`.

## Konfigurasi

Salin `.env.example` di root repository menjadi `.env`, lalu atur variabel lingkungan di terminal sebelum menjalankan server. Program saat ini membaca environment variables secara langsung; file `.env` tidak dibaca otomatis.

Variabel yang digunakan:

- `DB_HOST`
- `DB_PORT`
- `DB_NAME`
- `DB_USER`
- `DB_PASSWORD`
- `APP_PORT`

Jangan commit file `.env` atau password ke GitHub.

## Build

Jalankan dari direktori root repository:

```bash
cmake -S backend -B backend/build
cmake --build backend/build
```

## Menjalankan

Atur environment variables database, lalu jalankan:

```bash
./backend/build/smartretail_server
```

Server membaca file frontend menggunakan path relatif dari root repository, jadi jalankan perintah dari root proyek.

## Endpoint awal

- `GET /api/health` — status aplikasi dan koneksi database.
- `GET /api/products` — daftar produk aktif.
- `POST /api/products` — tambah produk dengan JSON: `sku`, `nama`, `satuan`, `harga_jual` (string desimal), dan opsional `stok_minimum`.

Endpoint produk saat ini adalah fondasi pengembangan. Autentikasi, otorisasi role, transaksi penjualan, pembelian, dan laporan belum diimplementasikan pada tahap ini.
