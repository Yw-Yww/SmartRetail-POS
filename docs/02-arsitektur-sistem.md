# 02. Rancangan Arsitektur Aplikasi

## 1. Tujuan

Dokumen ini menjelaskan rancangan arsitektur SmartRetail POS, hubungan antara frontend, backend C++, dan database MySQL, serta pembagian modul aplikasi.

## 2. Teknologi yang Digunakan

| Bagian | Teknologi | Tanggung jawab |
|---|---|---|
| Frontend | HTML | Struktur halaman aplikasi |
| Tampilan | CSS | Tata letak dan desain antarmuka |
| Backend | C++ dengan framework Crow | Logika bisnis dan API |
| Database | MySQL | Penyimpanan data aplikasi |
| Komunikasi | HTTP dan JSON | Pertukaran data frontend dan backend |

**Catatan:** C++ digunakan sebagai backend utama. Proyek ini tidak menggunakan PHP, Python, Laravel, atau Node.js.

## 3. Pola Arsitektur

SmartRetail POS menggunakan pola **client–server** dengan tiga bagian utama:

1. **Frontend (client):** halaman HTML dan CSS yang digunakan admin dan kasir.
2. **Backend (server):** aplikasi C++ yang menerima permintaan melalui API, memvalidasi data, menjalankan aturan bisnis, dan mengakses database.
3. **Database:** MySQL untuk menyimpan akun, produk, stok, batch, transaksi, pembelian, dan data laporan.

Frontend tidak mengakses database secara langsung. Semua proses data dilakukan melalui backend C++.

## 4. Gambaran Arsitektur

```text
+-----------------------------+
|       Pengguna              |
|      Admin / Kasir          |
+--------------+--------------+
               |
               v
+-----------------------------+
|         Frontend            |
|         HTML + CSS          |
+--------------+--------------+
               |
         HTTP Request
          JSON Response
               |
               v
+-----------------------------+
|       Backend C++           |
|       Framework Crow        |
|                             |
| Auth | Produk | Transaksi   |
| Stok | Pembelian | Laporan  |
+--------------+--------------+
               |
          SQL Query
               |
               v
+-----------------------------+
|         MySQL               |
|      Database POS           |
+-----------------------------+
```

## 5. Pembagian Modul Backend

| Modul | Fungsi |
|---|---|
| Auth | Login, logout, dan pemeriksaan hak akses |
| Dashboard | Menampilkan ringkasan penjualan dan stok |
| Produk | Mengelola data produk dan kategori |
| Transaksi | Keranjang, diskon, pembayaran, kembalian, dan struk |
| Inventory | Mengelola stok dan pergerakan stok |
| Batch dan FEFO | Memantau tanggal kedaluwarsa dan memprioritaskan batch yang lebih dahulu kedaluwarsa |
| Supplier | Mengelola data pemasok |
| Pembelian | Mencatat pembelian dan penambahan stok |
| Laporan | Menampilkan laporan penjualan, pendapatan, dan laba kotor |

## 6. Alur Transaksi Penjualan

1. Kasir memilih produk dan memasukkannya ke keranjang.
2. Frontend mengirim data transaksi ke API backend C++ dalam format JSON.
3. Backend memeriksa data produk, ketersediaan stok, diskon, dan pembayaran.
4. Backend menghitung total belanja dan kembalian.
5. Backend menyimpan transaksi beserta detailnya ke MySQL.
6. Stok diperbarui berdasarkan batch yang digunakan dengan aturan FEFO.
7. Jika seluruh proses berhasil, backend mengirim respons ke frontend.
8. Frontend menampilkan hasil transaksi dan struk.

Penyimpanan transaksi dan pembaruan stok harus menggunakan transaksi database agar perubahan dapat dibatalkan (rollback) jika salah satu proses gagal.

## 7. Rancangan Endpoint API

Endpoint berikut merupakan rancangan awal dan dapat disesuaikan ketika backend mulai dibuat.

| Method | Endpoint | Kegunaan |
|---|---|---|
| POST | `/api/login` | Login pengguna |
| GET | `/api/dashboard` | Mengambil ringkasan dashboard |
| GET | `/api/products` | Mengambil daftar produk |
| POST | `/api/products` | Menambahkan produk |
| PUT | `/api/products/{id}` | Memperbarui produk |
| DELETE | `/api/products/{id}` | Menghapus produk |
| POST | `/api/transactions` | Membuat transaksi |
| GET | `/api/transactions` | Mengambil riwayat transaksi |
| GET | `/api/batches/expiry` | Melihat batch yang mendekati kedaluwarsa |
| GET | `/api/reports/daily` | Mengambil laporan harian |

## 8. Keamanan dan Integritas Data

- Password disimpan dalam bentuk hash, bukan teks biasa.
- Hak akses admin dan kasir diperiksa di backend.
- Backend memvalidasi setiap data yang diterima dari frontend.
- Query database menggunakan prepared statements atau parameter binding.
- Stok tidak boleh menjadi negatif.
- Pembayaran harus mencukupi total transaksi.
- Proses transaksi menggunakan commit dan rollback untuk menjaga konsistensi data.
- Endpoint yang memerlukan autentikasi harus memeriksa sesi atau token pengguna.

## 9. Keputusan Arsitektur

- Aplikasi dirancang untuk satu toko terlebih dahulu.
- Frontend berkomunikasi dengan backend melalui API HTTP.
- Backend utama menggunakan C++ dengan Crow.
- Database menggunakan MySQL.
- Pembayaran tahap awal berfokus pada pembayaran tunai.
- Integrasi payment gateway dan dukungan banyak cabang belum termasuk ruang lingkup awal.

## 10. Status

Rancangan arsitektur awal selesai. Detail endpoint, struktur modul, dan implementasi teknis dapat disempurnakan pada tahap backend.

**Tahap berikutnya:** perancangan database dan ERD.
