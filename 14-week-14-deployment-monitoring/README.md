# Tujuan
- menjelaskan alur kandidat rilis hingga pengujian beta;
- menyiapkan versi aplikasi dan Android App Bundle (AAB) untuk pengujian internal;
- mengonfigurasi Firebase Crashlytics dan Analytics untuk pengujian;
- meninjau sinyal rilis dan menentukan tindak lanjut berdasarkan bukti;
- menggunakan AI secara bertanggung jawab saat menganalisis log.

# Fitur Utama
Kandidat beta `clean_notes` versi **1.1.0+2** disiapkan dari project `07-week-7-clean-architecture/clean_notes`.

Alur rilis:
```
commit kandidat -> CI (format, analyze, test, build) -> artifact APK/AAB
   -> distribusi privat -> uji perangkat -> monitoring -> keputusan rilis
```

| Tahap | Yang dilakukan |
|---|---|
| Versi | `1.1.0+2` (version + build number) |
| Pemeriksaan | `dart format`, `flutter analyze --fatal-infos`, `flutter test` |
| Build | AAB release + APK arm64 release |
| CI | Workflow Flutter CI, artifact `android-builds` |
| Distribusi | Privat via adb (Play Console/App Distribution tidak tersedia) |
| Monitoring | Crashlytics + Analytics: langkah dan kode siap, verifikasi dashboard tertunda |

# Tech Stack
- Flutter / Dart
- GitHub Actions (dari Minggu 13)
- Android App Bundle (AAB) + APK
- Firebase Crashlytics dan Analytics (rencana konfigurasi)
- `flutter analyze`, `flutter test`, `dart format`

# Cara Menjalankan
```
cd 07-week-7-clean-architecture/clean_notes
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test
flutter build appbundle --release
flutter build apk --release --split-per-abi
```

Distribusi privat (saat perangkat tersambung):
```
adb install -r --user 0 build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
adb shell am start -n com.example.clean_notes/.MainActivity
adb shell dumpsys package com.example.clean_notes | grep versionName
```

# Kandidat Rilis
| Item | Nilai |
|---|---|
| Versi | `1.1.0+2` |
| Commit | `e6e18a7` |
| AAB lokal | 49,9 MB |
| APK arm64 | 17,9 MB |
| CI run | `47456998993` (success, 6m03s) |
| Artifact CI | `android-builds`, 73,2 MB |
| Perubahan | pencarian catatan, asisten AI, perbaikan retry, optimasi rebuild |

Detail lengkap: `docs/release-report.md`.

# Hasil
- Kandidat beta berhasil dibangun: AAB 49,9 MB dan APK arm64 17,9 MB.
- Semua pemeriksaan lulus: format 0 perubahan, analyze bersih, 29 test lulus.
- CI pada commit kandidat lulus dan menyimpan artifact APK/AAB.
- Distribusi privat via adb berhasil: APK `1.1.0+2` ter-install di Samsung SM-A325F; `versionName=1.1.0`, `versionCode=2002` terverifikasi.
- Alur utama di perangkat berhasil: tambah catatan dan buka detail pada build beta.
- Crashlytics/Analytics: kode dan langkah konfigurasi siap di `docs/monitoring-setup.md`; verifikasi dashboard tertunda karena `google-services.json` untuk `com.example.clean_notes` belum tersedia.
- Keputusan: build dan alur utama lulus; perluasan distribusi ditahan sampai monitoring, signing produksi, dan uji alur lain selesai.

# Refleksi
- **Bukti apa yang diperlukan sebelum memperluas distribusi beta?** Hasil uji alur utama di perangkat pada versi yang sama, crash-free users/sessions yang wajar, tidak ada issue baru yang berdampak pada alur utama, laporan tester yang cocok dengan versi/build, dan artifact yang bisa ditelusuri ke commit.

- **Bagaimana Anda memutuskan untuk menahan atau melanjutkan rilis?** Tahan bila ada crash pada alur utama, data hilang, atau masalah keamanan/privasi. Lanjutkan bila crash-free tinggi, tidak ada blocker, dan temuan kecil sudah terjadwal diperbaiki di patch berikutnya. Keputusan harus menyebut bukti, versi, dan penanggung jawab.

- **Data apa yang tidak perlu dikirim ke layanan monitoring?** Isi formulir, email, nomor HP, NIK, token/sesi, lokasi presisi, dan payload API sensitif. Cukup kirim metadata teknis seperti nama layar, versi aplikasi, tipe error, dan stack trace yang sudah disamarkan.

# Referensi
- [Slide Minggu 14: Deployment dan Monitoring](../00-slides/Week_14_Deployment_Monitoring.html)
- [Flutter: Build and release an Android app](https://docs.flutter.dev/deployment/android)
- [Google Play: Internal testing](https://support.google.com/googleplay/android-developer/answer/9845334)
- [Firebase Crashlytics for Flutter](https://firebase.google.com/docs/crashlytics/flutter/get-started)
- [Firebase Analytics for Flutter](https://firebase.google.com/docs/analytics/get-started?platform=flutter)
- [Firebase App Distribution](https://firebase.google.com/docs/app-distribution)

# Screenshot
Build kandidat beta (AAB + APK)
<img src="screenshots/aab-build.png" width="500">

Pemeriksaan sebelum rilis (format, analyze, test)
<img src="screenshots/checks.png" width="500">

CI kandidat rilis `1.1.0+2` (success)
<img src="screenshots/ci-release.png" width="500">

Distribusi privat via adb + verifikasi versi
<img src="screenshots/device-install.png" width="450">

Aplikasi beta berjalan di perangkat (catatan ditambahkan)
<img src="screenshots/app-running.png" width="350">

Detail catatan pada build beta
<img src="screenshots/detail-running.png" width="350">
