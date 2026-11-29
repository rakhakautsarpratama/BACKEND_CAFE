# DOKUMENTASI UJI LEVEL KOMPETENSI KEAHLIAN RPL
## APLIKASI DIGITAL UMKM: "KOPI ASIK" (POINT OF SALE & KATALOG KAFE)
**Tahun Pelajaran 2026/2027 • SMK Taruna Bhakti**

---

## 1. Identitas & Informasi Proyek
* **Judul Proyek**: Kopi Asik Mobile - Sistem Digitalisasi Operasional & Katalog UMKM Kuliner
* **Pengembang**: Rakha Kautsar Pratama
* **Kompetensi Keahlian**: Rekayasa Perangkat Lunak (RPL)
* **Satuan Pendidikan**: SMK Taruna Bhakti
* **Tech Stack**:
  * **Backend**: Node.js, Express.js (REST API, JWT, Bcrypt, Multer)
  * **Database**: MySQL 8.0 (`db_kopi_asik`)
  * **Mobile Client**: Flutter 3.47 / Dart 3.13 (HTTP, Shared Preferences, Image Picker, Google Fonts)
  * **File Storage**: Local Multipart Static Storage (`/uploads`)

---

## 2. Entity-Relationship Diagram (ERD)

```mermaid
erDiagram
    USERS ||--o{ ORDERS : "places"
    CATEGORIES ||--o{ PRODUCTS : "contains"
    ORDERS ||--|{ ORDER_ITEMS : "has"
    PRODUCTS ||--o{ ORDER_ITEMS : "included_in"

    USERS {
        int id PK "AUTO_INCREMENT"
        string name "VARCHAR(100)"
        string email "VARCHAR(100) UNIQUE"
        string password "VARCHAR(255) Hashed"
        enum role "admin, costumer"
        string phone "VARCHAR(20)"
        timestamp created_at
        timestamp updated_at
    }

    CATEGORIES {
        int id PK "AUTO_INCREMENT"
        string name "VARCHAR(100)"
        string description "VARCHAR(255)"
        timestamp created_at
        timestamp updated_at
    }

    PRODUCTS {
        int id PK "AUTO_INCREMENT"
        int category_id FK "REFERENCES categories(id)"
        string name "VARCHAR(150)"
        text description
        decimal price "DECIMAL(12,2)"
        int stock "INT"
        string image "VARCHAR(255)"
        timestamp created_at
        timestamp updated_at
    }

    ORDERS {
        int id PK "AUTO_INCREMENT"
        string order_number "VARCHAR(50) UNIQUE"
        int user_id FK "REFERENCES users(id)"
        string customer_name "VARCHAR(100)"
        decimal total_amount "DECIMAL(12,2)"
        string payment_method "VARCHAR(50)"
        text notes
        enum status "pending, processing, completed, cancelled"
        timestamp created_at
        timestamp updated_at
    }

    ORDER_ITEMS {
        int id PK "AUTO_INCREMENT"
        int order_id FK "REFERENCES orders(id) ON DELETE CASCADE"
        int product_id FK "REFERENCES products(id) ON DELETE CASCADE"
        int quantity "INT"
        decimal price "DECIMAL(12,2)"
        decimal subtotal "DECIMAL(12,2)"
    }
```

---

## 3. Akun Pengujian (Testing Credentials) untuk Penguji

| Role | Email | Password | Hak Akses Utama |
| :--- | :--- | :--- | :--- |
| **Admin** | `admin@kopiasik.com` | `admin123` | Akses Dashboard Omzet, CRUD Menu (Tambah + Upload Foto, Edit, Hapus dengan dialog konfirmasi), Kelola Kategori, Ubah Status Pesanan |
| **Customer** | `user@kopiasik.com` | `user123` | Jelajah Katalog, Filter Kategori & Cari Menu, Pilih Varian (Size/Sugar), Buat Pesanan / Checkout, Pantau Status Riwayat Pesanan |

---

## 4. Daftar Endpoint REST API Backend

### A. Autentikasi (`/api/auth`)
* `POST /api/auth/register` (Publik): Mendaftarkan akun baru (password di-hash dengan `bcrypt`).
* `POST /api/auth/login` (Publik): Verifikasi kredensial dan generate JWT token.
* `GET /api/auth/me` (Privat - Bearer Token): Mengambil profil user yang sedang login.

### B. Kategori Menu (`/api/categories`)
* `GET /api/categories` (Publik): Mengambil seluruh kategori beserta jumlah produk.
* `GET /api/categories/:id` (Publik): Detail satu kategori.
* `POST /api/categories` (**Admin Only**): Menambah kategori baru.
* `PUT /api/categories/:id` (**Admin Only**): Memperbarui data kategori.
* `DELETE /api/categories/:id` (**Admin Only**): Menghapus kategori beserta produk terkait (Cascade).

### C. Menu & Produk (`/api/products`)
* `GET /api/products` (Publik): Mendukung query filter `?category_id=...&search=...`.
* `GET /api/products/:id` (Publik): Detail satu produk menu.
* `POST /api/products` (**Admin Only - Multipart**): Tambah menu baru dengan upload file gambar (Multer).
* `PUT /api/products/:id` (**Admin Only - Multipart**): Edit data menu dan update file gambar.
* `DELETE /api/products/:id` (**Admin Only**): Menghapus produk dan file gambar terkait dari storage.

### D. Pesanan & Transaksi (`/api/orders`)
* `POST /api/orders` (Privat): Membuat transaksi pesanan baru, menghitung total otomatis, mengurangi stok produk.
* `GET /api/orders` (Privat): Menampilkan pesanan (Admin melihat semua pesanan masuk, Customer hanya melihat pesanan miliknya).
* `GET /api/orders/:id` (Privat): Detail nota pesanan dan rincian item.
* `PUT /api/orders/:id/status` (**Admin Only**): Memperbarui status pesanan (`pending` -> `processing` -> `completed` / `cancelled`).

### E. Statistik Dashboard (`/api/dashboard`)
* `GET /api/dashboard/stats` (**Admin Only**): Menampilkan total omzet, total pesanan, total menu terdaftar, total pelanggan, dan pesanan terbaru.

---

## 5. Fitur Aplikasi Mobile (Flutter) Sesuai Desain Figma

1. **Splash & Onboarding**:
   * Desain estetik nuansa *Forest Emerald Green* (`#1E3932`) dan *Warm Cream*.
2. **Autentikasi & Manajemen Sesi**:
   * Login, Register, simpan token di `SharedPreferences`.
   * Deteksi role otomatis: Admin dialihkan ke **Admin Panel Navigasi**, Customer dialihkan ke **Customer Catalog Navigasi**.
3. **Katalog & Belanja (Customer)**:
   * Banner promo diskon dinamis.
   * Search bar pencarian instan.
   * Filter kategori horizontal (*Semua, Coffee, Non-Coffee, Pastry, Snack*).
   * Detail menu dengan kustomisasi ukuran (Regular/Large) dan tingkat manis (Normal/Less/No Sugar).
   * Checkout & Konfirmasi pesanan dengan catatan untuk barista dan metode bayar (Tunai/QRIS).
   * Riwayat pesanan dengan badge status warna (*Menunggu, Diproses, Selesai, Dibatalkan*).
4. **Manajemen Toko & Kasir (Admin)**:
   * Dashboard ringkasan omzet & pesanan masuk.
   * Kelola Menu CRUD:
     * **Create**: Form tambah produk dengan fitur **Upload Foto Kamera / Galeri**.
     * **Read**: List produk lengkap dengan thumbnail foto dan harga.
     * **Update**: Edit data menu & ganti foto produk.
     * **Delete**: Hapus menu dengan **Dialog Konfirmasi Peringatan** sebelum data dihapus.
   * Kelola Pesanan Masuk: Bottom sheet satu klik untuk mengubah status pesanan.
   * Kelola Kategori: Dialog pop-up tambah, edit, dan hapus kategori.

---

## 6. Cara Menjalankan Aplikasi

### Menjalankan Backend:
```powershell
cd C:\asesmen_akhir\backend
# Pastikan MySQL80 aktif
node server.js
```
*Backend berjalan di:* `http://localhost:5000`

### Menjalankan Frontend Flutter:
```powershell
cd C:\asesmen_akhir\frontend

# Jalankan di Emulator Android:
flutter run -d emulator-5554

# Atau jalankan di Chrome/Windows Desktop:
flutter run -d chrome
# atau
flutter run -d windows
```

