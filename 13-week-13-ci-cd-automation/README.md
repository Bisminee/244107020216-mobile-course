# Tujuan
- menjelaskan alur CI/CD dari commit hingga artefak aplikasi;
- membuat workflow untuk format, analisis, test, dan build Android;
- menyimpan APK/AAB sebagai artefak yang dapat ditinjau;
- menggunakan versioning dan memahami batasan penyimpanan secret.

# Fitur Utama
Pipeline CI/CD untuk project `clean_notes` (`07-week-7-clean-architecture/clean_notes`) memakai GitHub Actions.

Alur:
```
commit/pull request
      |
      v
checkout -> setup Flutter 3.44.4 -> flutter pub get
      -> dart format --set-exit-if-changed
      -> flutter analyze --fatal-infos
      -> flutter test --coverage
      -> flutter build apk --release
      -> flutter build appbundle --release
      -> upload artifact (retention 7 hari)
```

Karakteristik workflow:
- Trigger: `push` ke `main`, `pull_request` ke `main`, dan `workflow_dispatch`.
- Permission minimum: `contents: read`.
- `concurrency` membatalkan run lama pada branch yang sama.
- Versi Flutter dipin ke `3.44.4` agar formatter/analyzer konsisten dengan lokal.
- Repo bersifat monorepo, jadi semua langkah memakai `working-directory: 07-week-7-clean-architecture/clean_notes`.

File: `.github/workflows/flutter-ci.yml`

# Tech Stack
- Flutter / Dart
- GitHub Actions (`actions/checkout@v4`, `subosito/flutter-action@v2`, `actions/upload-artifact@v4`)
- `dart format`, `flutter analyze`, `flutter test --coverage`
- Android build (APK + AAB)

# Cara Menjalankan
Lokal (perintah yang sama dengan CI):
```
cd 07-week-7-clean-architecture/clean_notes
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test --coverage
flutter build apk --release
flutter build appbundle --release
```

Memicu workflow:
```
git push origin main
# atau: gh workflow run "Flutter CI"
```

Memeriksa hasil:
```
gh run list
gh run view <run-id>
gh run view <run-id> --log
```

# Bukti Run
| Item | Nilai |
|---|---|
| Workflow | Flutter CI |
| Run ID | 47398330162 |
| Commit | `097f755` |
| Trigger | push ke `main` |
| Durasi | 6 menit 35 detik |
| Hasil | success |
| Artifact | `android-builds` (76.795.891 byte / 73,2 MB) |
| Retensi artifact | 7 hari |
| URL | https://github.com/Bisminee/244107020216-mobile-course/actions/runs/47398330162 |

Semua step lulus: checkout, setup Flutter, pub get, format, analyze, test, build APK, build AAB, upload artifact.

## Artifact
`android-builds` berisi:
- `app-release.apk` (instalasi/uji internal)
- `app-release.aab` (format distribusi Google Play)

Artifact dapat diunduh dari halaman run pada tab **Actions**.

# Versioning
- Versi saat ini: `1.0.0+1` (di `pubspec.yaml`).
- Rencana rilis berikutnya: `1.1.0+2` (fitur pencarian + asisten AI).
- Ikuti semantic versioning: major untuk perubahan tidak kompatibel, minor untuk fitur, patch untuk perbaikan.
- Naikkan build number (`+2`) untuk setiap unggahan baru.
- Beri tag `v1.1.0` pada commit yang sudah lolos CI.

# Keamanan dan Batasan
- Workflow hanya memakai `permissions: contents: read`; tidak ada izin tulis.
- Tidak ada secret yang dipakai saat ini. Untuk rilis bertanda tangan, keystore dan password harus disimpan di **GitHub Actions Secrets**, bukan di repo.
- Build release di CI memakai **debug signing** dari template Flutter, sehingga APK/AAB ini cocok untuk uji internal, **bukan** untuk Play Store.
- Nilai `--dart-define` ikut terkompilasi ke aplikasi dan dapat diekstrak; jangan pernah memakainya untuk token/password.
- Pull request dari fork tidak mendapat akses ke Secrets repository.
- Artefak disimpan 7 hari agar tidak menumpuk; unduh jika perlu disimpan lebih lama.
- Build sukses tidak otomatis berarti siap rilis: signing, izin, kebijakan privasi, dan uji perangkat tetap perlu ditinjau manual.

# Hasil
- Pipeline CI menjalankan format, analyze, dan test pada setiap push/PR ke `main`.
- Build APK dan AAB otomatis dibuat setelah test lulus.
- Artefak build tersimpan dan dapat diunduh dari tab Actions.
- Versi Flutter dipin sehingga hasil lokal dan CI konsisten.
- Run pertama berhasil (success) dalam 6m35s.

# Refleksi
- **Masalah apa yang ditemukan otomatis sebelum perubahan di-merge?** Format yang tidak konsisten, pelanggaran lint (`flutter analyze --fatal-infos`), dan test yang gagal. Ketiganya membuat job gagal sebelum perubahan masuk ke `main`, sehingga reviewer tidak perlu menghabiskan waktu pada masalah mekanis.

- **Informasi apa yang Anda butuhkan untuk menyelidiki build yang gagal?** Run ID, commit SHA, nama step yang gagal, dan log step tersebut (`gh run view <id> --log`). Versi Flutter yang dipin juga penting agar kegagalan bisa direproduksi lokal dengan versi yang sama.

- **Bagian mana yang masih perlu persetujuan atau pemeriksaan manual sebelum rilis?** Pembuatan dan penyimpanan keystore signing, unggahan ke Play Console, peninjauan izin aplikasi dan kebijakan privasi, serta uji perangkat nyata (terutama fitur FCM dan AI yang tidak tercakup test otomatis).

# Referensi
- [Slide Minggu 13: CI/CD dan Otomatisasi](../00-slides/Week_13_CICD_Automation.html)
- [GitHub Actions documentation](https://docs.github.com/actions)
- [Continuous delivery with Flutter](https://docs.flutter.dev/deployment/cd)
- [Build and release an Android app](https://docs.flutter.dev/deployment/android)
- [Using secrets in GitHub Actions](https://docs.github.com/actions/security-guides/using-secrets-in-github-actions)
- [Semantic Versioning](https://semver.org/)

# Screenshot
Hasil run CI (success, semua step lulus)
<img src="screenshots/ci-run.png" width="500">

Isi workflow `.github/workflows/flutter-ci.yml`
<img src="screenshots/workflow.png" width="500">

Artifact hasil build
<img src="screenshots/artifact.png" width="350">
