# SmartRetail POS

Modern Retail Point of Sale System built with **C++ (Crow HTTP API)**, **HTML**, **CSS**, and **MySQL**.

## Project status

- [x] Tahap 1 — Analisis kebutuhan sistem
- [x] Tahap 2 — Rancangan arsitektur aplikasi
- [x] Tahap 3 — Rancangan database dan ERD
- [x] Tahap 4 — Struktur folder proyek
- [x] Tahap 5 — Script database MySQL disiapkan
- [x] Tahap 6 — Fondasi backend C++ dan API produk
- [x] Tahap 7 — Frontend HTML dan CSS awal
- [x] Tahap 8 — Integrasi dasar frontend, backend, dan MySQL
- [ ] Tahap 9 — Pengujian
- [ ] Tahap 10 — Dokumentasi akhir

> Catatan: Tahap 5–8 sudah memiliki file rancangan/source code di repository. Database belum dikonfirmasi berjalan, dan build serta uji runtime backend belum dilakukan di lingkungan pengembang. Tahap 9 diperlukan untuk verifikasi.

## Teknologi

- HTML — struktur halaman.
- CSS — desain antarmuka responsif.
- JavaScript — penghubung browser untuk request HTTP JSON.
- C++17 — logika backend.
- Crow — framework HTTP API C++.
- MySQL — penyimpanan data; koneksi menggunakan MariaDB Connector/C.

> Backend dan logika bisnis menggunakan C++. JavaScript hanya digunakan sebagai penghubung interaktif pada browser. PHP, Python, Laravel, dan Node.js tidak digunakan.

## Dokumentasi

- [Analisis Kebutuhan Sistem](docs/01-analisis-kebutuhan.md)
- [Rancangan Arsitektur Aplikasi](docs/02-arsitektur-sistem.md)
- [Rancangan Database dan ERD](docs/03-rancangan-database-erd.md)
- [Struktur Folder Proyek](docs/04-struktur-folder.md)
- [Panduan Database MySQL](docs/05-database-mysql.md)
- [SQL Schema Database](database/schema.sql)
- [Backend C++](docs/06-backend-cpp.md)
- [Frontend](docs/07-frontend-html-css.md)
- [Integrasi Frontend dan Backend](docs/08-integrasi-frontend-backend.md)
- [Petunjuk menjalankan backend](backend/README.md)

## Fitur yang direncanakan

- Autentikasi admin dan kasir berbasis role.
- Dashboard statistik toko.
- Manajemen produk dan kategori.
- Transaksi penjualan dan struk.
- Manajemen stok dan riwayat pergerakan stok.
- Pemantauan tanggal kedaluwarsa per batch.
- FEFO (First Expired, First Out).
- Data supplier dan pembelian.
- Laporan penjualan dan analitik.

## Fitur yang sudah menjadi fondasi awal

- Pemeriksaan status server dan koneksi database.
- Mengambil daftar produk melalui API.
- Menambahkan produk melalui API dengan prepared statement.
- Menampilkan data produk pada halaman web.

## Catatan pengembangan

Fitur login/role, transaksi kasir, FEFO, pembelian, laporan, dan pengujian formal masih harus dikerjakan. Gunakan aplikasi hanya pada lingkungan pengembangan lokal sampai autentikasi dan kontrol akses selesai.
