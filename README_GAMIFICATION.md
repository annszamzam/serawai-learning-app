# Serawai Learning – Gamification Tahap 1

Implementasi ini menambahkan **XP, streak, ringkasan gamifikasi di Home, dan leaderboard mingguan** tanpa mengubah aturan pembukaan level yang sudah ada.

## Prinsip desain

XP dipisahkan dari nilai pembelajaran. Nilai NLP tetap menunjukkan kualitas jawaban, sedangkan XP memberi penghargaan pada aktivitas dan konsistensi.

### Rumus XP

Untuk **pantun yang sama pada hari yang sama (WIB / UTC+7)**:

| Percobaan | XP dasar | Bonus kualitas | Masuk leaderboard |
|---|---:|---:|---:|
| 1 | 10 | penuh | ya |
| 2 | 5 | 50% bonus (dibulatkan ke bawah) | ya |
| 3+ | 2 | 0 | tidak |

Bonus kualitas berdasarkan rata-rata `finalScore` NLP seluruh soal dalam satu pantun:

| Skor kualitas | Bonus penuh |
|---|---:|
| 0–49 | 0 XP |
| 50–69 | 2 XP |
| 70–84 | 4 XP |
| 85–94 | 6 XP |
| 95–100 | 8 XP |

Pantun yang pertama kali diselesaikan sepanjang akun mendapat **+3 XP bonus eksplorasi**.

Semua pengulangan tetap mendapat XP pribadi. Percobaan ke-3 dan seterusnya tidak menambah XP leaderboard agar pengguna tidak dapat menaikkan ranking hanya dengan mengulang satu pantun terus-menerus.

## Keamanan

Flutter **tidak menghitung XP**. Backend menghitung XP dari hasil NLP yang sudah disimpan server-side menggunakan `attemptId`.

Alur:

1. Flutter membuat `attemptId` ketika latihan dimulai.
2. Setiap `/analyze` mengirim `attemptId`.
3. Backend menyimpan hasil analisis pertama untuk tiap question pada attempt tersebut.
4. Setelah semua soal selesai, Flutter memanggil `/gamification/complete`.
5. Backend memeriksa bahwa seluruh soal pantun sudah dianalisis.
6. Backend menghitung XP dan menyimpan semua perubahan dalam Firestore transaction.
7. `attemptId` yang sama bersifat idempotent dan tidak dapat memberi XP dua kali.

## Struktur Firestore baru

```text
users/{uid}/gamification/summary
users/{uid}/gamification_attempts/{attemptId}
users/{uid}/gamification_attempts/{attemptId}/answers/{questionId}
users/{uid}/gamification_daily/{date}__{pantunId}
users/{uid}/gamification_pantun/{pantunId}
users/{uid}/xp_transactions/{attemptId}
leaderboards/{weekId}/entries/{uid}
```

Semua data ini ditulis oleh Firebase Admin SDK pada backend.

## File baru

```text
lib/app/data/models/gamification_summary_model.dart
lib/app/data/models/xp_award_model.dart
lib/app/data/models/leaderboard_model.dart
lib/app/data/services/gamification_service.dart
lib/app/modules/gamification/bindings/leaderboard_binding.dart
lib/app/modules/gamification/controllers/leaderboard_controller.dart
lib/app/modules/gamification/views/leaderboard_view.dart
```

## File yang diganti

```text
lib/app/bindings/initial_binding.dart
lib/app/data/services/nlp_service.dart
lib/app/modules/home/controllers/home_controller.dart
lib/app/modules/home/views/home_view.dart
lib/app/modules/latihan/controllers/latihan_controller.dart
lib/app/routes/app_pages.dart
lib/app/routes/app_routes.dart
lib/app/localization/app_id.dart
lib/app/localization/app_srw.dart
nlp_backend/app.py
nlp_backend/gamification_service.py
nlp_backend/test_gamification_rules.py
```

## Memasang patch

Ekstrak ZIP ke folder terpisah, misalnya:

```text
D:\serawai_gamification_patch
```

Lalu dari PowerShell:

```powershell
robocopy "D:\serawai_gamification_patch\lib" "D:\serawai_learning_app\lib" /E
Copy-Item "D:\serawai_gamification_patch\nlp_backend\app.py" "D:\serawai_learning_app\nlp_backend\app.py" -Force
Copy-Item "D:\serawai_gamification_patch\nlp_backend\gamification_service.py" "D:\serawai_learning_app\nlp_backend\gamification_service.py" -Force
```

Jangan menyalin service-account JSON ke repository.

## Pemeriksaan kode

Dari root Flutter:

```cmd
flutter pub get
flutter analyze
flutter test
```

Backend:

```cmd
cd /d D:\serawai_learning_app\nlp_backend
call .venv\Scripts\activate.bat
set "GOOGLE_APPLICATION_CREDENTIALS=D:\serawai_secrets\serawailearningapp-admin.json"
set "FIREBASE_PROJECT_ID=serawailearningapp"
python -m py_compile app.py gamification_service.py
python -m unittest test_gamification_rules.py
python -m uvicorn app:app --host 0.0.0.0 --port 8000
```

## Pengujian XP

Untuk satu pantun yang belum pernah dikerjakan:

1. Selesaikan pantun sekali → cek XP dasar + bonus kualitas + 3 bonus pantun baru.
2. Ulangi pantun pada hari yang sama → tetap mendapat XP, tetapi lebih kecil.
3. Ulangi ketiga kali → mendapat 2 XP pribadi, leaderboard tidak bertambah.
4. Periksa Home → `Total XP`, streak, dan peringkat mingguan.
5. Buka `Papan Peringkat` → pengguna harus muncul jika memiliki XP leaderboard.

## Firestore Security Rules

Karena Flutter membaca gamifikasi melalui FastAPI, **jangan memberikan write access client** ke koleksi gamifikasi. Jika rules saat ini hanya mengizinkan subcollection `progress` dan `histories`, collection baru di atas otomatis tertolak karena Firestore menggunakan deny-by-default.

Jangan menambahkan rule seperti:

```text
allow read, write: if request.auth != null;
```

untuk `leaderboards`, `gamification`, `xp_transactions`, `gamification_daily`, atau `gamification_attempts`.

## Catatan penelitian

Angka XP di atas adalah **parameter desain aplikasi**, bukan angka baku dari satu penelitian tertentu. Landasan penelitian digunakan untuk prinsipnya: aturan poin transparan, leaderboard mempertimbangkan engagement dan performa, serta pengulangan tetap dihargai tanpa membuat kompetisi mudah dimanipulasi.

Referensi utama:

- Li, C., Liang, L., Fryer, L. K., & Shum, A. (2024). *The use of leaderboards in education: A systematic review of empirical evidence in higher education*. Journal of Computer Assisted Learning, 40(6), 3406–3442. DOI: 10.1111/jcal.13077.
- Li, L., Hew, K. F., & Du, J. (2024). *Gamification enhances student intrinsic motivation, perceptions of autonomy and relatedness, but minimal impact on competency: a meta-analysis and systematic review*. Educational Technology Research and Development, 72, 765–796.
