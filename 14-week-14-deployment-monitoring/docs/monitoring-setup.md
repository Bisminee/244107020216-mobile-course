# Monitoring Setup - Crashlytics & Analytics

## Status
Kode dan langkah di bawah **belum diterapkan** ke `clean_notes` karena project Firebase untuk package `com.example.clean_notes` belum ada. Project Firebase yang tersedia (`campus-notify-android`) milik aplikasi Minggu 6 dengan package berbeda, sehingga `google-services.json`-nya tidak bisa dipakai.

## Langkah Konfigurasi
1. Firebase Console -> tambahkan aplikasi Android dengan package **`com.example.clean_notes`**.
2. Unduh `google-services.json` -> taruh di `clean_notes/android/app/`.
3. Tambahkan plugin Google Services:
   - `android/settings.gradle.kts`: `id("com.google.gms.google-services") version "4.4.2" apply false`
   - `android/app/build.gradle.kts`: `id("com.google.gms.google-services")`
4. Tambahkan dependency:
   ```
   cd 07-week-7-clean-architecture/clean_notes
   flutter pub add firebase_core firebase_crashlytics firebase_analytics
   ```
5. Inisialisasi di `main.dart` (setelah `Firebase.initializeApp()`):
   ```dart
   FlutterError.onError =
       FirebaseCrashlytics.instance.recordFlutterFatalError;
   PlatformDispatcher.instance.onError = (error, stack) {
     FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
     return true;
   };
   ```
6. Catat satu event non-sensitif:
   ```dart
   await FirebaseAnalytics.instance.logEvent(
     name: 'beta_feedback_sent',
     parameters: {'screen_name': 'home'},
   );
   ```
7. Build uji dan verifikasi di dashboard:
   - Crashlytics: kirim satu error non-fatal buatan, cek versi `1.1.0+2` dan stack trace.
   - Analytics: cek event `beta_feedback_sent` dengan parameter `screen_name=home`.

## Aturan Privasi
- Jangan mengirim isi formulir, email, token, NIK, nomor HP, atau lokasi presisi.
- Parameter event hanya metadata teknis (`screen_name`, `version`).
- Log yang dianalisis AI harus disamarkan lebih dulu (hapus token/ID/URL privat).

## Verifikasi yang Diharapkan
| Item | Target |
|---|---|
| Crashlytics | 1 error non-fatal tercatat, versi `1.1.0+2` |
| Analytics | event `beta_feedback_sent` muncul |
| Crash-free users | terukur setelah tester memakai build beta |
