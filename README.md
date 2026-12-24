# Layasi Art 🎨

Aplikasi galeri & toko lukisan digital untuk seniman lokal Jambi.
Pengguna bisa melihat katalog lukisan, melihat detail, menambah ke keranjang,
checkout, dan melihat riwayat transaksi. Admin bisa CRUD lukisan.

**Nama:** Layasi Attaqi Fillah
**NIM:** 701240070
**Kelas:** SI 5C
**Mata Kuliah:** Pemrograman Mobile (UAS)

## Fitur Utama
- Katalog lukisan + pencarian
- Detail lukisan + kirim data antar halaman
- Keranjang belanja dengan Provider
- CRUD lukisan (Tambah, Lihat, Ubah, Hapus) dengan dialog konfirmasi hapus
- Checkout & Riwayat Transaksi
- Penyimpanan permanen dengan SQLite
- State Loading, Empty, dan Error

## Screenshot
![Home](screenshots/01-home.jpg)
![Detail](screenshots/02-detail.jpg)
![Keranjang](screenshots/03-keranjang.jpg)
![Admin](screenshots/04-admin.jpg)
![Riwayat](screenshots/05-riwayat.jpg)

## Teknologi
- Flutter 3.x, Dart 3.x, Material 3
- Provider (state management)
- SQLite (sqflite + path)
- Perangkat uji: OPPO CPH2473, Android 14

## Cara Menjalankan
```bash
flutter pub get
flutter run