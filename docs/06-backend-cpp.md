# 06. Implementasi Awal Backend C++

## Tujuan

Membuat fondasi server HTTP menggunakan C++17 dan Crow, serta menghubungkannya dengan database MySQL melalui MariaDB Connector/C.

## File utama

- `backend/CMakeLists.txt`: konfigurasi build CMake.
- `backend/src/main.cpp`: server Crow, koneksi database, dan endpoint API.
- `backend/README.md`: petunjuk dependensi, build, dan menjalankan server.
- `.env.example`: contoh variabel konfigurasi; aplikasi membaca environment variables dari proses.

## Endpoint yang tersedia

| Method | Endpoint | Fungsi |
|---|---|---|
| GET | `/api/health` | Memeriksa server dan koneksi MySQL |
| GET | `/api/products` | Mengambil daftar produk aktif |
| POST | `/api/products` | Menambahkan produk |

## Konsep pemrosesan

1. Crow menerima HTTP request.
2. Route memvalidasi input.
3. Backend membuka koneksi MySQL menggunakan konfigurasi environment.
4. Query penambahan produk menggunakan prepared statement.
5. Backend mengembalikan JSON sebagai HTTP response.

## Menjalankan

Ikuti petunjuk lengkap pada [backend/README.md](../backend/README.md). Pastikan database sudah dibuat dari `database/schema.sql` dan server dijalankan dari root repository.

## Batasan tahap ini

Backend ini merupakan fondasi awal, bukan seluruh sistem kasir yang sudah selesai. Login dan pembagian role, transaksi penjualan, pengurangan stok berbasis FEFO, pembelian, laporan, dan otorisasi endpoint masih menjadi pekerjaan lanjutan.

## Status verifikasi

Source code dan konfigurasi build telah disiapkan. Build C++ dan koneksi ke server MySQL perlu dijalankan pada komputer pengembang yang memiliki dependensi tersebut; belum diklaim telah lulus pengujian.
