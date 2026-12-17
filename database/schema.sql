-- SmartRetail POS
-- Initial schema for MySQL 8.0+
-- Backend application: C++ (Crow)
-- Review and run this file in a development database first.

CREATE DATABASE IF NOT EXISTS smartretail_pos
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE smartretail_pos;

CREATE TABLE IF NOT EXISTS users (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nama VARCHAR(100) NOT NULL,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('admin', 'kasir') NOT NULL DEFAULT 'kasir',
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS kategori (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nama VARCHAR(100) NOT NULL UNIQUE,
    deskripsi VARCHAR(255) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS produk (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    kategori_id BIGINT UNSIGNED NULL,
    sku VARCHAR(50) NOT NULL UNIQUE,
    barcode VARCHAR(100) NULL UNIQUE,
    nama VARCHAR(150) NOT NULL,
    satuan VARCHAR(30) NOT NULL DEFAULT 'pcs',
    harga_jual DECIMAL(12,2) NOT NULL,
    stok INT UNSIGNED NOT NULL DEFAULT 0,
    stok_minimum INT UNSIGNED NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_produk_kategori
      FOREIGN KEY (kategori_id) REFERENCES kategori(id)
      ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT chk_produk_harga_jual CHECK (harga_jual >= 0),
    INDEX idx_produk_nama (nama),
    INDEX idx_produk_kategori (kategori_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS supplier (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nama VARCHAR(150) NOT NULL,
    kontak VARCHAR(100) NULL,
    telepon VARCHAR(30) NULL,
    email VARCHAR(120) NULL,
    alamat TEXT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_supplier_nama (nama)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS pembelian (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nomor_pembelian VARCHAR(40) NOT NULL UNIQUE,
    supplier_id BIGINT UNSIGNED NOT NULL,
    user_id BIGINT UNSIGNED NOT NULL,
    tanggal DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total DECIMAL(12,2) NOT NULL DEFAULT 0,
    status ENUM('draft', 'diterima', 'dibatalkan') NOT NULL DEFAULT 'draft',
    catatan VARCHAR(255) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_pembelian_supplier
      FOREIGN KEY (supplier_id) REFERENCES supplier(id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_pembelian_user
      FOREIGN KEY (user_id) REFERENCES users(id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_pembelian_total CHECK (total >= 0),
    INDEX idx_pembelian_tanggal (tanggal),
    INDEX idx_pembelian_status (status)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS detail_pembelian (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    pembelian_id BIGINT UNSIGNED NOT NULL,
    produk_id BIGINT UNSIGNED NOT NULL,
    jumlah INT UNSIGNED NOT NULL,
    harga_beli DECIMAL(12,2) NOT NULL,
    subtotal DECIMAL(12,2) NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_detail_pembelian_header
      FOREIGN KEY (pembelian_id) REFERENCES pembelian(id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_detail_pembelian_produk
      FOREIGN KEY (produk_id) REFERENCES produk(id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_detail_pembelian_jumlah CHECK (jumlah > 0),
    CONSTRAINT chk_detail_pembelian_harga CHECK (harga_beli >= 0 AND subtotal >= 0),
    INDEX idx_detail_pembelian_produk (produk_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS batch_produk (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    produk_id BIGINT UNSIGNED NOT NULL,
    detail_pembelian_id BIGINT UNSIGNED NOT NULL UNIQUE,
    kode_batch VARCHAR(80) NULL,
    tanggal_kedaluwarsa DATE NULL,
    jumlah_awal INT UNSIGNED NOT NULL,
    stok_tersisa INT UNSIGNED NOT NULL,
    harga_pokok DECIMAL(12,2) NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_batch_produk
      FOREIGN KEY (produk_id) REFERENCES produk(id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_batch_detail_pembelian
      FOREIGN KEY (detail_pembelian_id) REFERENCES detail_pembelian(id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_batch_jumlah CHECK (jumlah_awal > 0 AND stok_tersisa <= jumlah_awal),
    CONSTRAINT chk_batch_harga_pokok CHECK (harga_pokok >= 0),
    INDEX idx_batch_fefo (produk_id, tanggal_kedaluwarsa, stok_tersisa)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS transaksi (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nomor_transaksi VARCHAR(40) NOT NULL UNIQUE,
    user_id BIGINT UNSIGNED NOT NULL,
    tanggal DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    subtotal DECIMAL(12,2) NOT NULL DEFAULT 0,
    diskon_total DECIMAL(12,2) NOT NULL DEFAULT 0,
    total DECIMAL(12,2) NOT NULL DEFAULT 0,
    metode_pembayaran ENUM('tunai') NOT NULL DEFAULT 'tunai',
    dibayar DECIMAL(12,2) NOT NULL DEFAULT 0,
    kembalian DECIMAL(12,2) NOT NULL DEFAULT 0,
    status ENUM('selesai', 'dibatalkan') NOT NULL DEFAULT 'selesai',
    catatan VARCHAR(255) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_transaksi_user
      FOREIGN KEY (user_id) REFERENCES users(id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_transaksi_nilai CHECK (
      subtotal >= 0 AND diskon_total >= 0 AND total >= 0
      AND dibayar >= 0 AND kembalian >= 0
    ),
    INDEX idx_transaksi_tanggal (tanggal),
    INDEX idx_transaksi_user (user_id),
    INDEX idx_transaksi_status (status)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS detail_transaksi (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    transaksi_id BIGINT UNSIGNED NOT NULL,
    produk_id BIGINT UNSIGNED NOT NULL,
    nama_produk_snapshot VARCHAR(150) NOT NULL,
    jumlah INT UNSIGNED NOT NULL,
    harga_satuan DECIMAL(12,2) NOT NULL,
    harga_pokok_satuan DECIMAL(12,2) NOT NULL,
    diskon DECIMAL(12,2) NOT NULL DEFAULT 0,
    subtotal DECIMAL(12,2) NOT NULL,
    CONSTRAINT fk_detail_transaksi_header
      FOREIGN KEY (transaksi_id) REFERENCES transaksi(id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_detail_transaksi_produk
      FOREIGN KEY (produk_id) REFERENCES produk(id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_detail_transaksi_jumlah CHECK (jumlah > 0),
    CONSTRAINT chk_detail_transaksi_nilai CHECK (
      harga_satuan >= 0 AND harga_pokok_satuan >= 0
      AND diskon >= 0 AND subtotal >= 0
    ),
    INDEX idx_detail_transaksi_produk (produk_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS detail_transaksi_batch (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    detail_transaksi_id BIGINT UNSIGNED NOT NULL,
    batch_id BIGINT UNSIGNED NOT NULL,
    jumlah INT UNSIGNED NOT NULL,
    CONSTRAINT fk_alokasi_detail_transaksi
      FOREIGN KEY (detail_transaksi_id) REFERENCES detail_transaksi(id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_alokasi_batch
      FOREIGN KEY (batch_id) REFERENCES batch_produk(id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_alokasi_jumlah CHECK (jumlah > 0),
    UNIQUE KEY uq_detail_batch (detail_transaksi_id, batch_id),
    INDEX idx_alokasi_batch (batch_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS stock_movements (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    produk_id BIGINT UNSIGNED NOT NULL,
    batch_id BIGINT UNSIGNED NULL,
    user_id BIGINT UNSIGNED NOT NULL,
    tipe ENUM('stok_awal', 'pembelian', 'penjualan', 'penyesuaian', 'pembatalan_penjualan', 'retur') NOT NULL,
    perubahan_stok INT NOT NULL,
    referensi_tipe VARCHAR(30) NULL,
    referensi_id BIGINT UNSIGNED NULL,
    catatan VARCHAR(255) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_movement_produk
      FOREIGN KEY (produk_id) REFERENCES produk(id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_movement_batch
      FOREIGN KEY (batch_id) REFERENCES batch_produk(id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_movement_user
      FOREIGN KEY (user_id) REFERENCES users(id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_movement_delta CHECK (perubahan_stok <> 0),
    INDEX idx_movement_produk_tanggal (produk_id, created_at),
    INDEX idx_movement_batch_tanggal (batch_id, created_at),
    INDEX idx_movement_referensi (referensi_tipe, referensi_id)
) ENGINE=InnoDB;

-- No default admin account is created here.
-- Create users through a secure C++ setup/administration flow and store
-- a strong password hash in password_hash. Never store plaintext passwords.

-- FEFO selection should filter out expired and empty batches, then order
-- by tanggal_kedaluwarsa ASC (NULL expiry dates last), followed by id ASC.
-- Update batch_produk, produk, and stock_movements in one DB transaction.
