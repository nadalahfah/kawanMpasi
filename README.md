# KawanMPASI

Teman Setia Bunda, Nutrisi Aman Si Kecil. Aplikasi Flutter pendamping MPASI untuk orang tua.

## Fitur
- Daftar, login, dan logout
- Data anak: nama, tanggal lahir, alergi
- Catatan berat, tinggi, dan lingkar kepala beserta grafik
- Dadu MPASI: saran menu berdasarkan usia, alergi, gejala GTM, dan bahan di kulkas
- Jadwal MPASI dan vitamin: tambah, lihat, ubah, hapus
- Notifikasi lokal pengingat jadwal
- Info gizi bahan per 100 g

## Teknologi
- Flutter 3.47.4
- Supabase (autentikasi dan database, dengan Row Level Security)
- Public API: [USDA FoodData Central](https://fdc.nal.usda.gov/api-guide)

## Struktur
- `lib/core/`: logic bersama (data, akun, gizi, notifikasi, tema)
- `lib/features/`: halaman per fitur

## Menjalankan
1. `flutter pub get`
2. Buat file `gizi.env` di folder utama (tidak ikut di-commit), isi: `USDA_API_KEY=key_anda`
3. `flutter run --dart-define-from-file=gizi.env`

APK: `flutter build apk --release --dart-define-from-file=gizi.env`

## Anggota
- Nada Lahfah
- Siti Adelia Saharani
- Fatma Azilia Safitri

## Catatan
Data resep, label alergi, dan aturan GTM masih contoh dan belum divalidasi ahli gizi. Aplikasi ini bukan pengganti saran tenaga kesehatan.
