# 03. Rancangan Database dan ERD

## 1. Tujuan

Database SmartRetail POS dirancang untuk menyimpan data pengguna, kategori, produk, batch stok, supplier, pembelian, transaksi penjualan, dan pergerakan stok.

DBMS yang digunakan adalah **MySQL 8.0+** dengan engine InnoDB agar relasi foreign key dan transaksi database dapat digunakan.

## 2. Daftar Tabel

| Tabel | Fungsi |
|---|---|
| users | Akun admin dan kasir |
| kategori | Kategori produk |
| produk | Informasi produk dan ringkasan stok |
| supplier | Data pemasok |
| pembelian | Header transaksi pembelian |
| detail_pembelian | Rincian produk pada pembelian |
| batch_produk | Stok produk berdasarkan batch dan tanggal kedaluwarsa |
| transaksi | Header transaksi penjualan |
| detail_transaksi | Rincian produk yang dijual |
| detail_transaksi_batch | Alokasi batch untuk setiap detail penjualan |
| stock_movements | Catatan setiap perubahan stok |

## 3. Relasi Antar Tabel

- Satu kategori dapat memiliki banyak produk.
- Satu produk dapat memiliki banyak batch.
- Satu supplier dapat memiliki banyak pembelian.
- Satu pembelian memiliki banyak detail pembelian.
- Satu detail pembelian dapat menghasilkan satu batch stok.
- Satu pengguna dapat mencatat banyak pembelian dan transaksi.
- Satu transaksi memiliki banyak detail transaksi.
- Satu detail transaksi dapat mengambil stok dari satu atau beberapa batch.
- Satu batch dapat digunakan pada banyak alokasi detail transaksi.
- Setiap pergerakan stok terkait dengan produk dan, jika relevan, batch tertentu.

## 4. ERD

Diagram berikut menggambarkan relasi utama database.

```mermaid
erDiagram
    USERS ||--o{ TRANSAKSI : mencatat
    USERS ||--o{ PEMBELIAN : mencatat
    USERS ||--o{ STOCK_MOVEMENTS : membuat
    KATEGORI ||--o{ PRODUK : mengelompokkan
    PRODUK ||--o{ BATCH_PRODUK : memiliki
    SUPPLIER ||--o{ PEMBELIAN : memasok
    PEMBELIAN ||--|{ DETAIL_PEMBELIAN : berisi
    DETAIL_PEMBELIAN ||--o| BATCH_PRODUK : menghasilkan
    TRANSAKSI ||--|{ DETAIL_TRANSAKSI : berisi
    PRODUK ||--o{ DETAIL_TRANSAKSI : dijual
    DETAIL_TRANSAKSI ||--o{ DETAIL_TRANSAKSI_BATCH : dialokasikan
    BATCH_PRODUK ||--o{ DETAIL_TRANSAKSI_BATCH : digunakan
    PRODUK ||--o{ STOCK_MOVEMENTS : dicatat
    BATCH_PRODUK ||--o{ STOCK_MOVEMENTS : memengaruhi

    USERS {
        bigint id PK
        varchar nama
        varchar username UK
        varchar password_hash
        enum role
    }
    KATEGORI {
        bigint id PK
        varchar nama UK
    }
    PRODUK {
        bigint id PK
        bigint kategori_id FK
        varchar sku UK
        varchar nama
        decimal harga_jual
        int stok
    }
    SUPPLIER {
        bigint id PK
        varchar nama
        varchar telepon
    }
    PEMBELIAN {
        bigint id PK
        bigint supplier_id FK
        bigint user_id FK
        datetime tanggal
        decimal total
    }
    DETAIL_PEMBELIAN {
        bigint id PK
        bigint pembelian_id FK
        bigint produk_id FK
        int jumlah
        decimal harga_beli
    }
    BATCH_PRODUK {
        bigint id PK
        bigint produk_id FK
        bigint detail_pembelian_id FK
        date tanggal_kedaluwarsa
        int jumlah_awal
        int stok_tersisa
    }
    TRANSAKSI {
        bigint id PK
        bigint user_id FK
        datetime tanggal
        decimal total
        decimal dibayar
        decimal kembalian
    }
    DETAIL_TRANSAKSI {
        bigint id PK
        bigint transaksi_id FK
        bigint produk_id FK
        int jumlah
        decimal harga_satuan
    }
    DETAIL_TRANSAKSI_BATCH {
        bigint id PK
        bigint detail_transaksi_id FK
        bigint batch_id FK
        int jumlah
    }
    STOCK_MOVEMENTS {
        bigint id PK
        bigint produk_id FK
        bigint batch_id FK
        bigint user_id FK
        varchar tipe
        int perubahan_stok
    }
```

## 5. Aturan Data Penting

1. SKU produk dan username pengguna harus unik.
2. Harga, jumlah, dan nilai pembayaran tidak boleh negatif.
3. Stok ringkasan produk harus sama dengan jumlah stok tersisa dari seluruh batch aktif produk tersebut.
4. Penjualan mengambil stok dari batch yang belum kedaluwarsa dengan urutan FEFO: tanggal kedaluwarsa paling awal digunakan lebih dahulu.
5. Batch yang sudah kedaluwarsa tidak boleh dipakai untuk penjualan.
6. Satu detail penjualan dapat dialokasikan ke beberapa batch melalui tabel detail_transaksi_batch.
7. Setiap penerimaan dan pengeluaran stok dicatat di stock_movements.
8. Pembuatan transaksi penjualan, alokasi batch, pencatatan pergerakan stok, dan pembaruan stok harus berada dalam satu transaksi database.
9. Data transaksi yang sudah tercatat sebaiknya tidak dihapus langsung. Pembatalan dilakukan melalui prosedur yang mengembalikan stok dan mencatat pergerakan stok pembalik.

## 6. Keputusan Desain

- Nilai uang menggunakan DECIMAL(12,2), bukan FLOAT.
- Primary key menggunakan BIGINT UNSIGNED AUTO_INCREMENT.
- Waktu pencatatan menggunakan DATETIME.
- Tabel menggunakan InnoDB dan relasi foreign key.
- Harga jual disimpan pada produk; harga beli aktual disimpan pada detail pembelian dan batch.
- Harga jual dan harga pokok pada detail transaksi disimpan sebagai snapshot agar laporan historis tidak berubah ketika harga produk diperbarui.
- Kolom stok pada produk merupakan ringkasan yang harus selalu diperbarui bersama stok batch.

## 7. Catatan Implementasi

File SQL awal tersedia di `database/schema.sql`. Rancangan ini merupakan dasar implementasi dan dapat dikembangkan setelah pengujian kebutuhan transaksi, retur, dan kebijakan diskon ditentukan.
