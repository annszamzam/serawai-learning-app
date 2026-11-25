# Fitur Bahasa Indonesia dan Bahasa Serawai

## Ringkasan perubahan

Fitur bilingual menggunakan GetX Localization dan SharedPreferences yang sudah tersedia di project. Tidak ada dependency baru.

- Bahasa awal instalasi baru: Bahasa Indonesia (`id_ID`).
- Bahasa Serawai: `srw_ID`.
- Pilihan bahasa disimpan pada SharedPreferences dengan key `serawai_app_language`.
- Pilihan bahasa tersedia di Onboarding, Login, Register, dan Home.
- Teks antarmuka halaman kategori, pantun, materi, latihan, riwayat, dan dialog memakai localization key.
- Penjelasan NLP pada layar latihan dan riwayat dibangun dari skor sehingga mengikuti bahasa aktif.
- Teks pantun dan jawaban tetap dipertahankan dalam Bahasa Serawai.

## File baru

- `lib/app/localization/app_id.dart`
- `lib/app/localization/app_srw.dart`
- `lib/app/localization/app_translations.dart`
- `lib/app/localization/language_controller.dart`
- `lib/app/widgets/language_switcher.dart`

## File yang diubah

- `lib/main.dart`
- `lib/app/bindings/initial_binding.dart`
- `lib/app/data/models/pantun_model.dart`
- `lib/app/modules/splash/views/splash_view.dart`
- `lib/app/modules/auth/views/login_view.dart`
- `lib/app/modules/auth/views/register_view.dart`
- `lib/app/modules/auth/controllers/auth_controller.dart`
- `lib/app/modules/home/views/home_view.dart`
- `lib/app/modules/home/controllers/home_controller.dart`
- `lib/app/modules/kategori/views/kategori_view.dart`
- `lib/app/modules/kategori/controllers/kategori_controller.dart`
- `lib/app/modules/pantun/views/pantun_view.dart`
- `lib/app/modules/pantun/views/pantun_detail_view.dart`
- `lib/app/modules/pantun/controllers/pantun_controller.dart`
- `lib/app/modules/materi/views/materi_view.dart`
- `lib/app/modules/latihan/views/latihan_view.dart`
- `lib/app/modules/latihan/controllers/latihan_controller.dart`
- `lib/app/modules/riwayat/views/riwayat_view.dart`
- `lib/app/modules/riwayat/views/riwayat_detail_view.dart`

## Data arti pantun Bahasa Serawai

Saat ini dataset project memiliki `terjemahan` Bahasa Indonesia, tetapi belum menyediakan arti/parafrasa Bahasa Serawai untuk setiap pantun. Agar aplikasi tidak mengarang terjemahan, model sekarang mendukung field opsional:

```json
{
  "terjemahan": [
    "Terjemahan baris 1",
    "Terjemahan baris 2",
    "Terjemahan baris 3",
    "Terjemahan baris 4"
  ],
  "terjemahanSerawai": [
    "Arti/parafrasa Serawai baris 1",
    "Arti/parafrasa Serawai baris 2",
    "Arti/parafrasa Serawai baris 3",
    "Arti/parafrasa Serawai baris 4"
  ]
}
```

Field `terjemahanSerawai` bersifat opsional. Jika belum tersedia, ketika Bahasa Serawai dipilih halaman Materi memberi tahu pengguna bahwa terjemahan Bahasa Indonesia masih ditampilkan. Seeder saat ini memisahkan `questions` dan `vocabulary`, lalu menyimpan sisa field pantun (`pantunData`) sehingga field opsional ini ikut tersimpan jika nanti ditambahkan ke `tools/seed_data.json`.

Terjemahan Serawai untuk seluruh pantun perlu diperiksa oleh penutur/pengajar Serawai sebelum diisi ke dataset.

## Pengujian setelah mengganti file

Dari root project:

```powershell
flutter pub get
flutter analyze
flutter run -d chrome
```

Checklist:
1. Pada onboarding, pilih Indonesia lalu pastikan tulisan berubah.
2. Pilih Serawai dan pastikan tulisan berubah kembali.
3. Lanjut ke Login dan ubah bahasa di sana.
4. Buka Register dan periksa label serta validasi form.
5. Login, ubah bahasa di Home.
6. Buka kategori, daftar pantun, detail pantun, materi, latihan, dan riwayat.
7. Pastikan teks pantun dan opsi jawaban tetap Serawai.
8. Tutup aplikasi lalu jalankan lagi. Bahasa terakhir seharusnya tetap terpilih.
9. Uji alur Firebase dan NLP untuk memastikan perubahan UI tidak mengubah backend.

## Catatan

`flutter analyze` dan uji runtime harus dijalankan pada komputer pengembangan yang memiliki Flutter SDK. Arsip ini belum dapat diuji menggunakan Flutter SDK di lingkungan pembuatan arsip.
