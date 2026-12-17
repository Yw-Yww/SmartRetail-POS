# 07. Implementasi Awal Frontend

## Tujuan

Menyediakan antarmuka awal SmartRetail POS menggunakan HTML dan CSS.

## Halaman

- `frontend/index.html`: halaman awal dan indikator status server.
- `frontend/pages/products.html`: formulir tambah produk dan tabel daftar produk.
- `frontend/assets/css/style.css`: desain responsif.
- `frontend/assets/js/app.js`: kode JavaScript kecil untuk mengirim request HTTP ke API dan memperbarui tampilan.

## Fitur antarmuka awal

- Navigasi beranda dan manajemen produk.
- Indikator koneksi backend dan MySQL.
- Form input SKU, nama, satuan, harga jual, dan stok minimum.
- Tabel daftar produk dari database.
- Pesan berhasil atau gagal saat menyimpan produk.

## Catatan teknologi

HTML dan CSS membentuk antarmuka. Browser membutuhkan JavaScript kecil sebagai penghubung interaktif untuk memanggil API JSON melalui Fetch API. Logika bisnis dan akses database tetap berada di backend C++.

## Batasan

Halaman dashboard statistik, transaksi kasir, supplier, pembelian, laporan, dan login belum dibuat pada tahap awal ini. Desain dapat dikembangkan setelah endpoint backend terkait tersedia.
