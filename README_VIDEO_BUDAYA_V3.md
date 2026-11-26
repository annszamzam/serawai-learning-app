# Video Budaya Serawai v3

Perubahan utama:

- Menghapus dua video lama yang bermasalah pada pengujian perangkat: `OMbefX1OsmI` dan `YXGdPgaApvE`.
- Menambahkan video pengganti yang lebih relevan dengan Bengkulu Selatan/Serawai:
  - `6ItJIufEC-M` — Tari Andun Bengkulu Selatan, Sanggar Tari Gema Serunai.
  - `7nXYSQLL_Go` — Tari Persembahan, Sanggar Seni Gema Serunai Manna / kanal pelestarian budaya.
  - `9NwvKI015NE` — Tari Lenggang Serawai, Bengkulu Selatan.
  - `ecpZ3xnBCZs` — Materi edukasi Tari Andun Bengkulu Selatan.
- Mempertahankan `MPPJ_WRQyks` karena link tersebut disebut langsung dalam penelitian konservasi Seni Dendang Serawai.
- Menambahkan penanganan `YoutubeError`: video yang kemudian dihapus/private/embed diblokir tidak lagi menghasilkan layar kosong; aplikasi menampilkan alasan dan tombol **Putar video berikutnya**.
- Playback tetap di dalam aplikasi Serawai; tidak ada tombol membuka YouTube untuk pemutaran video.

Setelah menyalin patch:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```
