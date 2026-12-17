# 08. Integrasi Frontend dan Backend

## Tujuan

Menghubungkan halaman web dengan server C++ Crow dan database MySQL melalui HTTP API.

## Alur integrasi

```text
Browser
  |
  | GET / atau /products
  v
Crow server (C++)
  |
  | menyajikan HTML, CSS, dan JavaScript
  v
Frontend
  |
  | Fetch API: GET /api/products
  | Fetch API: POST /api/products
  v
Crow API route
  |
  | query SQL / prepared statement
  v
MySQL: smartretail_pos
```

## Fitur yang sudah dihubungkan

1. Browser membuka halaman awal dari server Crow.
2. Halaman awal memanggil `GET /api/health` dan menampilkan status database.
3. Halaman produk memanggil `GET /api/products` untuk menampilkan daftar produk.
4. Form produk mengirim JSON ke `POST /api/products`.
5. Backend memvalidasi field wajib dan menjalankan prepared statement untuk menyimpan data.
6. Frontend memuat ulang daftar produk setelah penyimpanan berhasil.

## Kontrak API

### GET /api/products

Contoh response sukses:

```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "sku": "PRD-001",
      "nama": "Contoh Produk",
      "satuan": "pcs",
      "harga_jual": "15000.00",
      "stok": 0
    }
  ]
}
```

### POST /api/products

Contoh request:

```json
{
  "sku": "PRD-001",
  "nama": "Contoh Produk",
  "satuan": "pcs",
  "harga_jual": "15000.00",
  "stok_minimum": 3
}
```

## Cara menjalankan integrasi

1. Jalankan MySQL.
2. Buat database dan tabel dengan menjalankan `database/schema.sql`.
3. Buat akun database aplikasi dengan izin minimum untuk membaca dan menambahkan data produk.
4. Atur environment variables sesuai `.env.example`.
5. Build backend mengikuti [backend/README.md](../backend/README.md).
6. Jalankan server dari root repository.
7. Buka `http://localhost:18080`.
8. Buka halaman Manajemen Produk, tambahkan produk, lalu pastikan produk muncul di tabel.

## Catatan keamanan dan batasan

- Frontend dan API disajikan dari origin yang sama untuk menghindari kebutuhan konfigurasi CORS pada tahap ini.
- Query insert menggunakan prepared statement.
- Password database tidak disimpan di source code.
- Endpoint produk belum memiliki autentikasi atau otorisasi. Gunakan hanya pada lingkungan pengembangan lokal sampai fitur keamanan selesai.
- Input harga perlu diperketat dengan validasi numerik di backend sebelum digunakan pada sistem produksi.
- Kode belum dinyatakan lolos build atau uji runtime. Pengujian formal dilakukan pada Stage 9.

## Status

Alur dasar frontend–backend–database telah disiapkan dalam source code. Verifikasi runtime masih perlu dilakukan di lingkungan pengembang.
