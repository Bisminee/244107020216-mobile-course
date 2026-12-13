# Release Report - Kandidat Beta 1.1.0+2

## 1. Kandidat Rilis
| Item | Nilai |
|---|---|
| Aplikasi | `clean_notes` (`com.example.clean_notes`) |
| Versi | `1.1.0+2` |
| Commit | `e6e18a7` (`chore(release): 1.1.0+2 kandidat beta`) |
| AAB lokal | `build/app/outputs/bundle/release/app-release.aab` (49,9 MB) |
| APK uji | `app-arm64-v8a-release.apk` (17,9 MB) |
| CI | Run `47456998993`, success, 6m03s |
| Artifact CI | `android-builds` (76.795.890 byte / 73,2 MB) |
| URL CI | https://github.com/Bisminee/244107020216-mobile-course/actions/runs/47456998993 |

Perubahan sejak `1.0.0+1`: fitur pencarian catatan, asisten AI (Gemini), perbaikan retry, dan optimasi rebuild.

## 2. Pemeriksaan Sebelum Rilis
```
dart format --output=none --set-exit-if-changed .   -> 0 file berubah
flutter analyze --fatal-infos                       -> No issues found
flutter test                                        -> 29 test lulus
flutter build appbundle --release                   -> app-release.aab 49,9 MB
```
Semua langkah yang sama juga dijalankan otomatis oleh CI dan lulus pada commit `e6e18a7`.

## 3. Distribusi
| Jalur | Status | Keterangan |
|---|---|---|
| Google Play Internal testing | Tidak tersedia | Tidak ada akses Play Console pada lingkungan ini |
| Firebase App Distribution | Tidak tersedia | Firebase CLI/akun distribusi tidak tersedia |
| Distribusi privat via adb | **Berhasil** | APK `1.1.0+2` ter-install di Samsung SM-A325F (Android 13); `versionName=1.1.0`, `versionCode=2002` terverifikasi |

Bukti distribusi privat:
```
adb install -r --user 0 app-arm64-v8a-release.apk  -> Success
dumpsys package com.example.clean_notes             -> versionName=1.1.0, versionCode=2002
```
Screenshot: `screenshots/device-install.png`, `screenshots/app-running.png`, `screenshots/detail-running.png`.

Sesuai catatan codelab, jalur alternatif ini didokumentasikan beserta keterbatasannya; tidak ada bukti dashboard/distribusi yang dibuat-buat.

## 4. Uji pada Perangkat (checklist)
| Alur | Status |
|---|---|
| Buka daftar catatan | Berhasil (`app-running.png`) |
| Tambah catatan | Berhasil - tersimpan dan muncul di daftar (`app-running.png`) |
| Buka detail catatan | Berhasil - menampilkan judul, isi, status, waktu (`detail-running.png`) |
| Cari judul catatan | Diuji lewat widget test; belum diulang manual di perangkat |
| Toggle mode gelap | Belum diuji manual di perangkat |
| Kirim pesan ke asisten AI | Belum diuji (butuh API key Gemini di perangkat) |

## 5. Monitoring
Konfigurasi Crashlytics + Analytics beserta kode dan langkah verifikasinya ada di `docs/monitoring-setup.md`.

**Keterbatasan:** project `clean_notes` belum memiliki `google-services.json` untuk package `com.example.clean_notes`, sehingga Crashlytics/Analytics belum dapat diverifikasi di dashboard. Yang tersedia pada repo ini adalah project Firebase `campus-notify-android` untuk aplikasi Minggu 6 (package berbeda).

## 6. Temuan dan Dampak
| Temuan | Dampak | Keputusan |
|---|---|---|
| Perangkat uji terputus sebelum instalasi | Bukti distribusi privat belum lengkap | Tahan perluasan distribusi sampai uji perangkat selesai |
| Integration test gagal handshake VM service (Minggu 12) | Alur otomatis di perangkat belum terbukti | Uji manual perangkat menjadi wajib sebelum rilis |
| Signing release memakai debug key (template) | AAB tidak layak untuk Play Store | Ganti ke keystore produksi via GitHub Secrets sebelum rilis publik |
| Crashlytics/Analytics belum terkonfigurasi | Crash-free rate belum terukur | Selesaikan `google-services.json` lalu verifikasi dashboard |

## 7. Keputusan Rilis
Status: **kandidat lulus build, pemeriksaan otomatis, dan uji alur utama di perangkat** (tambah catatan + detail pada versi `1.1.0+2`). Perluasan distribusi masih ditahan sampai:
1. Crashlytics/Analytics terverifikasi (minimal satu event dan satu error non-fatal).
2. Signing produksi disiapkan.
3. Alur lain (pencarian, mode gelap, asisten AI) diuji di perangkat.

## 8. Penggunaan AI untuk Log
- Konteks yang dianalisis: pesan error integration test `WebSocketChannelException ... /ws` (sudah disamarkan; tidak ada token, email, atau ID pengguna).
- Hipotesis AI: port forward/DDS terputus, bukan kegagalan assertion.
- Verifikasi: ulang `flutter test integration_test`, coba `flutter drive`, cek logcat perangkat, dan pastikan APK ter-install. Hasil: error terjadi sebelum test berjalan.
- Keputusan: masalah lingkungan, bukan logika aplikasi. Tidak ada saran AI yang diterapkan tanpa bukti.
