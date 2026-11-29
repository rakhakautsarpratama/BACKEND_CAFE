# ☕ Kopi Asik - Point of Sale & Cafe Management System

> **Uji Level Kompetensi Keahlian Rekayasa Perangkat Lunak (RPL)**  
> **SMK Taruna Bhakti Depok**  
> **Pengembang**: Rakha Kautsar Pratama

---

## 📌 Deskripsi Proyek
**Kopi Asik** adalah sistem manajemen Point of Sale (POS) dan pemesanan kafe berbasis multi-platform (Android & Web) yang dirancang untuk mempermudah operasional kasir/admin serta pelanggan kafe dalam melakukan pemesanan makanan dan minuman secara modern dan real-time.

---

## 🛠️ Tech Stack & Arsitektur
- **Frontend**: Flutter (Dart) - Clean State Management, Responsive UI
- **Backend**: Node.js & Express.js (RESTful API, MVC Architecture)
- **Database**: Cloud MySQL (Aiven Cloud)
- **Image Cloud Storage**: Cloudinary Media API
- **Autentikasi**: JSON Web Token (JWT) & Bcrypt Password Hashing

---

## ✨ Fitur Utama

### 📱 Sisi Pelanggan (Customer):
- **Katalog Menu Interaktif**: Filter kategori (Coffee, Non-Coffee, Pastry, Snack) & pencarian menu.
- **Kustomisasi Pesanan**: Pemilihan varian ukuran & opsi khusus.
- **Keranjang & Checkout**: Pilihan tipe pesanan (Dine-In / Take Away).
- **Pembayaran QRIS & Tunai**: Dukungan QRIS interaktif dan struk digital.
- **Riwayat Pesanan**: Pelacakan status pesanan secara real-time.

### 👑 Sisi Administrator / Toko:
- **Dashboard Toko**: Statistik total omset/pendapatan, total pesanan, jumlah produk, dan ringkasan bisnis.
- **Kelola Menu (CRUD)**: Tambah, edit, dan hapus menu dengan upload foto langsung ke Cloudinary.
- **Kelola Kategori**: Tambah dan atur kategori menu kafe.
- **Kelola Pesanan**: Update status pesanan (pending ➔ processing ➔ completed ➔ cancelled).

---

## 🚀 Cara Menjalankan Proyek

### 1. Backend (Node.js)
```bash
cd backend
npm install
npm run dev
```

### 2. Frontend (Flutter)
```bash
cd frontend
flutter pub get
flutter run
```

---
*Dibuat dengan dedikasi untuk Asesmen Akhir RPL SMK Taruna Bhakti.*
