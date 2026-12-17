# 04. Struktur Folder Proyek

## 1. Tujuan

Struktur folder dibuat agar kode frontend, backend C++, database, dokumentasi, dan pengujian terpisah. Pemisahan ini memudahkan pengembangan dan pemeliharaan.

## 2. Struktur Direktori

```text
SmartRetail-POS/
|
|-- backend/
|   |-- CMakeLists.txt
|   |-- include/
|   |   |-- config/
|   |   |   `-- app_config.hpp
|   |   |-- database/
|   |   |   `-- db_connection.hpp
|   |   |-- models/
|   |   |   |-- user.hpp
|   |   |   |-- product.hpp
|   |   |   |-- transaction.hpp
|   |   |   `-- batch.hpp
|   |   |-- repositories/
|   |   |   |-- user_repository.hpp
|   |   |   |-- product_repository.hpp
|   |   |   `-- transaction_repository.hpp
|   |   |-- services/
|   |   |   |-- auth_service.hpp
|   |   |   |-- product_service.hpp
|   |   |   |-- transaction_service.hpp
|   |   |   `-- inventory_service.hpp
|   |   `-- routes/
|   |       |-- auth_routes.hpp
|   |       |-- product_routes.hpp
|   |       |-- transaction_routes.hpp
|   |       `-- report_routes.hpp
|   |
|   |-- src/
|   |   |-- main.cpp
|   |   |-- database/
|   |   |   `-- db_connection.cpp
|   |   |-- repositories/
|   |   |-- services/
|   |   `-- routes/
|   |
|   `-- tests/
|       |-- auth_test.cpp
|       |-- product_test.cpp
|       `-- transaction_test.cpp
|
|-- frontend/
|   |-- index.html
|   |-- pages/
|   |   |-- dashboard.html
|   |   |-- products.html
|   |   |-- transactions.html
|   |   |-- inventory.html
|   |   |-- suppliers.html
|   |   `-- reports.html
|   |-- assets/
|   |   |-- css/
|   |   |   |-- style.css
|   |   |   `-- components.css
|   |   `-- images/
|   `-- README.md
|
|-- database/
|   |-- schema.sql
|   `-- seed.sql
|
|-- docs/
|   |-- 01-analisis-kebutuhan.md
|   |-- 02-arsitektur-sistem.md
|   |-- 03-rancangan-database-erd.md
|   |-- 04-struktur-folder.md
|   `-- 05-database-mysql.md
|
|-- .gitignore
`-- README.md
```

## 3. Penjelasan Folder Backend

| Folder | Tanggung jawab |
|---|---|
| include/config | Konfigurasi aplikasi dan pembacaan environment |
| include/database | Deklarasi koneksi database |
| include/models | Struktur data atau model |
| include/repositories | Query dan akses data MySQL |
| include/services | Aturan bisnis, validasi, dan perhitungan |
| include/routes | Deklarasi endpoint HTTP |
| src | Implementasi fungsi C++ |
| tests | Pengujian fungsi dan alur aplikasi |

### Alur pemrosesan backend

```text
HTTP Request
    |
    v
Route (Crow)
    |
    v
Service (aturan bisnis)
    |
    v
Repository (query SQL)
    |
    v
MySQL
```

Route menerima request dan mengirim response. Service menjalankan aturan seperti validasi pembayaran dan FEFO. Repository bertanggung jawab menjalankan query database.

## 4. Penjelasan Folder Frontend

- `index.html`: halaman awal atau login.
- `pages/`: halaman dashboard dan fitur aplikasi.
- `assets/css/`: file desain dan komponen tampilan.
- `assets/images/`: logo dan aset gambar.

Frontend mengirim request ke API backend C++ dan menampilkan response. JavaScript belum ditetapkan sebagai teknologi proyek; interaksi awal dapat menggunakan form HTML dan mekanisme HTTP yang disediakan backend.

## 5. Penjelasan Folder Database

- `schema.sql`: membuat database dan struktur tabel.
- `seed.sql`: data awal non-rahasia untuk pengembangan, misalnya kategori contoh.

Jangan menyimpan password asli, kredensial database, atau file konfigurasi rahasia ke GitHub.

## 6. Catatan

Struktur ini adalah rancangan direktori target. Folder dan file implementasi akan dibuat secara bertahap pada tahap backend dan frontend. Tidak semua file harus dibuat sekaligus.
