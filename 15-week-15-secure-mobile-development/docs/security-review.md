# Security Review - Temuan dan Perbaikan

Lingkup: `07-week-7-clean-architecture/clean_notes` dan `06-week-6-authentication-security-fcm/campus_notify`.

| ID | Temuan | Bukti | Dampak | Severity | Mitigasi | Status |
|---|---|---|---|---|---|---|
| SEC-001 | Trafik cleartext masih diizinkan secara default | `AndroidManifest.xml` sebelum perubahan tidak punya `usesCleartextTraffic` | Data bisa disadap di jaringan publik | Tinggi | `android:usesCleartextTraffic="false"` + `res/xml/network_security_config.xml` | Diperbaiki |
| SEC-002 | Backup otomatis Android dapat mengekstrak data aplikasi | Manifest tanpa `allowBackup` | Catatan/token bisa terbaca dari backup | Tinggi | `android:allowBackup="false"` pada kedua aplikasi | Diperbaiki |
| SEC-003 | Build release tidak ter-obfuscate | Perintah build sebelumnya tanpa `--obfuscate` | Binary mudah dianalisis/dimodifikasi | Sedang | `flutter build appbundle --release --obfuscate --split-debug-info=build/symbols` (AAB 46,8 MB) | Diperbaiki |
| SEC-004 | Pesan error berpotensi memuat token | `FailureException.toString()` memakai pesan mentah | Token bocor ke log/UI | Tinggi | `redactSensitive()` di `core/security.dart`, dipakai `FailureException.toString()`; test `security_test.dart` | Diperbaiki |
| SEC-005 | Risiko secret ter-commit | `git ls-files` untuk `google-services`, `service-account`, `.jks`, `.keystore`, `.env` | Kredensial bocor permanen di riwayat | Tinggi | `.gitignore` + audit; hasil kosong; AAB tidak memuat file secret | Terverifikasi |
| SEC-006 | Token auth harus aman saat disimpan | `campus_notify/lib/data/token_store.dart` memakai `flutter_secure_storage` | Pencurian sesi | Tinggi | Secure storage + `maskToken` + test token terpotong | Sudah ada / terverifikasi |
| SEC-007 | Dependency usang | `flutter pub outdated`: 15 upgradable, 1 constrained | Potensi celah pada paket lama | Sedang | Dijadwalkan upgrade bertahap dengan regresi test | Terbuka (diterima sementara) |
| SEC-008 | Release ditandatangani debug key | `android/app/build.gradle.kts` memakai `signingConfigs.getByName("debug")` | AAB tidak layak Play Store; identitas signing tidak aman | Tinggi | Siapkan keystore produksi via GitHub Secrets sebelum rilis publik | Terbuka (diterima untuk tugas) |
| SEC-009 | Belum ada certificate pinning | Dio memakai system CA | MITM dengan CA tepercaya yang disusupi | Sedang | Pin hanya untuk domain yang dikendalikan; `jsonplaceholder`/Gemini adalah pihak ketiga | Diterima |
| SEC-010 | Warning DWARF pada build obfuscate | Peringatan Flutter: `--strip` tidak tersedia di 3.44.4 | Informasi debug tersisa di ELF | Rendah | Upgrade Flutter / konfigurasi native strip saat tersedia | Diterima |

## Verifikasi
```
flutter analyze --fatal-infos  -> No issues found
flutter test                   -> 36 test lulus (termasuk 7 test keamanan)
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
  -> app-release.aab 46,8 MB + 3 file symbols
git ls-files | grep -E "google-services|service-account|\.jks|\.keystore|\.env"
  -> kosong
```

## Catatan Pengujian Dinamis
Demo `adb shell run-as com.example.clean_notes ls shared_prefs` dan pemeriksaan
nilai pada secure storage memerlukan perangkat dalam mode debug. Perangkat uji
sedang terputus saat review ini disusun, sehingga bukti dinamis dicatat sebagai
langkah yang harus dijalankan (bukan diklaim sudah dilakukan):

```
adb shell run-as com.example.clean_notes ls shared_prefs
adb shell run-as com.example.clean_notes cat shared_prefs/FlutterSharedPreferences.xml
```
Yang diharapkan: preferensi tema/waktu dibuka ada di SharedPreferences, sedangkan
token/API key tidak muncul sebagai teks biasa (disimpan di secure storage).
