# 05. Pembuatan Database MySQL

## 1. Tujuan

Tahap ini menyiapkan database MySQL untuk SmartRetail POS berdasarkan rancangan pada dokumen Stage 3.

## 2. Persyaratan

- MySQL 8.0 atau versi lebih baru.
- MySQL Workbench, phpMyAdmin, atau MySQL command-line client untuk menjalankan SQL.
- Hak akses untuk membuat database dan tabel.

Backend tetap menggunakan C++ dengan Crow. phpMyAdmin hanya boleh digunakan sebagai alat administrasi database, bukan sebagai backend aplikasi.

## 3. File SQL

Struktur database dibuat melalui file `database/schema.sql`.

File tersebut membuat database `smartretail_pos` beserta tabel:

1. users
2. kategori
3. produk
4. supplier
5. pembelian
6. detail_pembelian
7. batch_produk
8. transaksi
9. detail_transaksi
10. detail_transaksi_batch
11. stock_movements

## 4. Cara Menjalankan

### Menggunakan MySQL command line

Dari terminal, jalankan:

```bash
mysql -u root -p < database/schema.sql
```

Masukkan password MySQL ketika diminta.

### Menggunakan MySQL Workbench

1. Buka MySQL Workbench dan hubungkan ke server MySQL.
2. Buka file `database/schema.sql`.
3. Periksa isi script.
4. Jalankan script.
5. Refresh panel Schemas dan pastikan database `smartretail_pos` muncul.

## 5. Pemeriksaan Hasil

Jalankan query berikut:

```sql
USE smartretail_pos;
SHOW TABLES;
```

Untuk memeriksa relasi, gunakan fitur EER Diagram di MySQL Workbench atau periksa foreign key pada setiap tabel.

## 6. Aturan Pengembangan

- Jangan memasukkan password pengguna dalam bentuk teks biasa.
- Jangan mengunggah kredensial database ke repository.
- Gunakan akun database khusus aplikasi dengan hak akses minimum saat deployment.
- Gunakan prepared statements atau parameter binding dari backend C++.
- Jalankan operasi penjualan dalam transaksi database dan gunakan rollback jika ada kegagalan.
- Simpan perubahan struktur database sebagai migration atau versi SQL baru ketika proyek berkembang.

## 7. Kriteria Selesai

- Database `smartretail_pos` berhasil dibuat.
- Seluruh tabel berhasil dibuat.
- Foreign key dan index terpasang.
- Relasi sesuai dengan dokumen ERD.
- Database siap dihubungkan ke backend C++ pada tahap berikutnya.

**Status:** script database awal telah disiapkan. Pengujian koneksi dari backend C++ akan dilakukan pada tahap backend.
