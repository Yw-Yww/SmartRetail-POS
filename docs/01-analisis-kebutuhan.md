# Tahap 1 — Analisis Kebutuhan Sistem SmartRetail POS

## 1. Deskripsi Umum

SmartRetail POS adalah sistem kasir berbasis website untuk membantu operasional toko retail. Sistem mencakup transaksi penjualan, pengelolaan produk dan stok, pemantauan tanggal kedaluwarsa per batch, serta analisis penjualan.

Backend utama menggunakan C++ dengan framework Crow untuk menyediakan HTTP API. HTML dan CSS digunakan untuk antarmuka, sedangkan MySQL digunakan sebagai basis data relasional.

## 2. Latar Belakang

Pengelolaan toko secara manual dapat menimbulkan kesalahan perhitungan transaksi, ketidaksesuaian stok, keterlambatan mengetahui produk yang mendekati kedaluwarsa, dan kesulitan menyusun laporan penjualan. SmartRetail POS dirancang untuk mengintegrasikan proses tersebut agar data operasional lebih teratur dan mudah dipantau.

## 3. Tujuan Sistem

1. Mempermudah dan mempercepat transaksi penjualan.
2. Mengelola data produk, kategori, supplier, dan pembelian.
3. Memperbarui stok berdasarkan transaksi dan penerimaan barang.
4. Memantau tanggal kedaluwarsa setiap batch produk.
5. Menerapkan metode FEFO untuk menentukan batch yang diprioritaskan.
6. Menyediakan laporan omzet, produk terlaris, dan keuntungan kotor.
7. Membantu memperkirakan kebutuhan stok dari riwayat penjualan.

## 4. Pengguna dan Hak Akses

| Pengguna | Hak akses utama |
|---|---|
| Admin | Mengelola akun, produk, kategori, supplier, pembelian, stok, laporan, dan pengaturan sistem. |
| Kasir | Melakukan transaksi, mencari produk, mengelola keranjang, menyelesaikan pembayaran, dan melihat struk. |

Hak akses harus diperiksa oleh backend pada setiap endpoint yang membutuhkan otorisasi, bukan hanya dengan menyembunyikan menu pada antarmuka.

## 5. Kebutuhan Fungsional

| Kode | Modul | Kebutuhan |
|---|---|---|
| F-01 | Autentikasi | Login, logout, dan pengelolaan sesi pengguna. |
| F-02 | Pengguna | Pengelolaan akun serta role admin dan kasir. |
| F-03 | Dashboard | Menampilkan omzet, jumlah transaksi, jumlah produk, stok menipis, dan produk mendekati kedaluwarsa. |
| F-04 | Kategori | Menambah, mengubah, melihat, dan menghapus kategori sesuai aturan relasi data. |
| F-05 | Produk | Mengelola kode produk, nama, kategori, harga modal, harga jual, dan batas stok minimum. |
| F-06 | Transaksi | Pencarian produk, keranjang, kuantitas, subtotal, diskon, total, pembayaran, dan kembalian. |
| F-07 | Struk | Menyimpan dan menampilkan rincian transaksi. |
| F-08 | Stok | Mencatat stok masuk, stok keluar, penyesuaian, dan riwayat pergerakan stok. |
| F-09 | Batch dan kedaluwarsa | Menyimpan jumlah dan tanggal kedaluwarsa untuk setiap batch produk. |
| F-10 | FEFO | Memprioritaskan batch dengan tanggal kedaluwarsa paling awal yang masih layak dijual. |
| F-11 | Supplier | Mengelola data pemasok. |
| F-12 | Pembelian | Mencatat pembelian dan detail barang yang diterima. |
| F-13 | Laporan | Menampilkan laporan penjualan harian dan bulanan. |
| F-14 | Analitik | Mengurutkan produk terlaris, menghitung omzet dan keuntungan kotor, serta memperkirakan kebutuhan stok. |

## 6. Kebutuhan Nonfungsional

- **Keamanan:** Password disimpan dalam bentuk hash yang aman. Endpoint privat memerlukan autentikasi dan pemeriksaan role.
- **Integritas data:** Penyimpanan transaksi dan pengurangan stok dilakukan dalam transaksi database agar tidak terjadi perubahan sebagian.
- **Akurasi:** Perhitungan uang menggunakan tipe numerik desimal yang sesuai di database dan representasi integer satuan terkecil atau tipe fixed-point di C++.
- **Kinerja:** Query database dan endpoint API dirancang agar efisien untuk penggunaan toko.
- **Kemudahan penggunaan:** Navigasi konsisten, form jelas, dan pesan kesalahan mudah dipahami.
- **Responsivitas:** Antarmuka mendukung desktop dan tablet.
- **Pemeliharaan:** Kode C++ dipisahkan ke modul autentikasi, produk, transaksi, stok, batch, dan laporan.
- **Keandalan:** Operasi penting memiliki validasi, penanganan kesalahan, dan pencatatan yang memadai.

## 7. Alur Proses Bisnis Utama

### 7.1 Alur transaksi penjualan

1. Kasir login.
2. Kasir mencari dan memilih produk.
3. Backend memeriksa status produk dan ketersediaan stok.
4. Sistem menentukan batch yang digunakan berdasarkan FEFO.
5. Kasir mengatur jumlah barang di keranjang.
6. Backend memvalidasi ulang stok dan menghitung subtotal, diskon, serta total pembayaran.
7. Kasir memasukkan nominal pembayaran.
8. Backend memvalidasi pembayaran dan menghitung kembalian.
9. Backend menyimpan transaksi dan detail transaksi serta mengurangi stok batch secara atomik.
10. Sistem menampilkan struk transaksi.

### 7.2 Alur pembelian dan stok masuk

1. Admin memilih supplier.
2. Admin mencatat pembelian dan detail barang.
3. Barang diterima dan jumlah serta tanggal kedaluwarsa batch dicatat.
4. Sistem menambah stok batch dan mencatat pergerakan stok.
5. Riwayat pembelian dapat digunakan untuk pelacakan persediaan.

### 7.3 Alur pemantauan kedaluwarsa

1. Sistem membaca tanggal kedaluwarsa setiap batch.
2. Backend menghitung selisih hari terhadap tanggal saat ini.
3. Batch dikelompokkan menjadi kedaluwarsa, mendekati kedaluwarsa, atau masih aman berdasarkan ambang hari yang dapat dikonfigurasi.
4. Batch kedaluwarsa tidak boleh dipilih untuk transaksi.
5. Batch yang masih layak diprioritaskan menurut FEFO.

## 8. Aturan Bisnis Penting

1. Kode produk harus unik.
2. Stok tidak boleh menjadi negatif.
3. Kuantitas transaksi harus lebih besar dari nol.
4. Pembayaran tunai harus mencukupi total transaksi.
5. Diskon tidak boleh menyebabkan total pembayaran negatif.
6. Pengurangan stok dan penyimpanan transaksi harus berhasil sebagai satu kesatuan.
7. Produk dapat memiliki beberapa batch dengan tanggal kedaluwarsa berbeda.
8. FEFO memilih batch yang tanggal kedaluwarsanya paling awal di antara batch yang masih layak dijual dan memiliki stok tersedia.
9. Batch kedaluwarsa tidak dapat digunakan untuk penjualan.
10. Perubahan stok harus memiliki catatan alasan dan riwayat.
11. Keuntungan kotor dihitung dari nilai penjualan dikurangi harga modal barang yang benar-benar terjual; perlakuan diskon perlu ditetapkan konsisten.
12. Estimasi kebutuhan stok merupakan perkiraan berdasarkan rata-rata penjualan dalam periode tertentu, bukan angka pemesanan otomatis.

## 9. Batasan Versi Awal

- Sistem ditujukan untuk satu toko retail.
- Sistem berjalan pada lingkungan lokal selama tahap pengembangan.
- Role awal terdiri dari admin dan kasir.
- Pembayaran versi awal menggunakan uang tunai.
- Pemantauan kedaluwarsa menggunakan tanggal pada batch produk.
- Laporan dihitung dari transaksi yang tersimpan.
- Integrasi payment gateway, multi-cabang, dan aplikasi mobile tidak termasuk ruang lingkup versi awal.
- Teknologi yang digunakan dibatasi pada C++, Crow, HTML, CSS, dan MySQL. Tidak menggunakan PHP, Python, Laravel, atau Node.js.

## 10. Kriteria Keberhasilan

- Admin dan kasir dapat login dengan hak akses yang berbeda.
- Admin dapat mengelola data produk, kategori, supplier, dan pembelian.
- Kasir dapat menyelesaikan transaksi dengan perhitungan yang benar.
- Stok berkurang sesuai jumlah barang yang terjual.
- Sistem dapat menyimpan dan menampilkan riwayat transaksi.
- Sistem dapat mengidentifikasi stok minimum dan batch mendekati kedaluwarsa.
- FEFO memilih batch yang sesuai.
- Laporan menampilkan omzet, produk terlaris, dan estimasi keuntungan kotor berdasarkan data transaksi.
- Data tetap konsisten ketika terjadi kegagalan pada proses transaksi.

## 11. Risiko dan Hal yang Perlu Diputuskan

- Ambang hari untuk status mendekati kedaluwarsa.
- Kebijakan diskon: per produk atau per transaksi.
- Apakah satu produk boleh memiliki beberapa batch aktif.
- Periode rata-rata penjualan untuk estimasi kebutuhan stok.
- Apakah transaksi yang sudah selesai boleh dibatalkan melalui prosedur retur atau pembatalan khusus.

## 12. Kesimpulan

SmartRetail POS dirancang sebagai sistem kasir retail terintegrasi dengan C++ sebagai pusat logika bisnis, Crow sebagai HTTP API, HTML dan CSS sebagai antarmuka, serta MySQL sebagai penyimpanan data. Fokus utama sistem adalah transaksi yang akurat, pengelolaan stok yang konsisten, pemantauan kedaluwarsa berbasis batch, penerapan FEFO, dan penyediaan analitik penjualan.
