# Tujuan
- menjelaskan OWASP Mobile Top 10 (2024) dan memetakan risikonya pada aplikasi Flutter yang telah dibangun;
- menyimpan token dan data sensitif menggunakan secure storage yang disediakan sistem operasi;
- mengelola secrets dan konfigurasi tanpa menanamkannya di kode sumber atau riwayat Git;
- menerapkan keamanan komunikasi API, certificate pinning, dan hardening build release;
- melakukan privacy review, data minimization, dan menyusun risk register;
- menggunakan AI sebagai asisten review dengan verifikasi manual yang terdokumentasi.

# Ruang Lingkup
Review mencakup dua aplikasi pada repository ini:
- `clean_notes` (`07-week-7-clean-architecture/clean_notes`) - catatan, pencarian, asisten AI.
- `campus_notify` (`06-week-6-authentication-security-fcm/campus_notify`) - autentikasi, token, FCM.

Dokumen:
- `docs/threat-model.md` - aset, ancaman, kontrol, risiko awal.
- `docs/security-review.md` - temuan, bukti, dampak, mitigasi, status.
- `docs/risk-register.md` - risiko sisa dan keputusan menerima risiko.

# Hardening yang Diterapkan
| # | Perubahan | File | Bukti |
|---|---|---|---|
| 1 | Tolak trafik cleartext | `AndroidManifest.xml` + `res/xml/network_security_config.xml` (kedua aplikasi) | `screenshots/manifest-hardening.png` |
| 2 | Nonaktifkan backup otomatis | `android:allowBackup="false"` (kedua aplikasi) | `screenshots/manifest-hardening.png` |
| 3 | Redaksi token pada pesan error | `lib/core/security.dart` + `FailureException.toString()` | `screenshots/tests-security.png` |
| 4 | Obfuscate build release + pisahkan symbol | `flutter build appbundle --release --obfuscate --split-debug-info=build/symbols` | `screenshots/obfuscation.png` |
| 5 | Audit secrets dan artefak | `git ls-files`, grep, cek isi AAB | `screenshots/secrets-audit.png` |

Catatan secure storage: `campus_notify` sudah menyimpan token di `flutter_secure_storage` (bukan SharedPreferences) dan hanya menampilkan token terpotong (`maskToken`). `clean_notes` menyimpan API key AI di secure storage; preferensi tema/waktu dibuka tetap di SharedPreferences karena non-sensitif.

# Cara Verifikasi
```
cd 07-week-7-clean-architecture/clean_notes
flutter analyze --fatal-infos
flutter test

# build ter-obfuscate
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols

# audit secrets
git ls-files | grep -E "google-services|service-account|\.jks|\.keystore|\.env"
grep -RIn -E "api[_-]?key|secret|password" lib

# uji dinamis (butuh perangkat debug)
adb shell run-as com.example.clean_notes ls shared_prefs
adb shell run-as com.example.clean_notes cat shared_prefs/FlutterSharedPreferences.xml
```

# Hasil
- 4 perbaikan kode/konfigurasi nyata: cleartext ditolak, backup dimatikan, redaksi token, dan build obfuscate + symbol.
- Audit secrets bersih: tidak ada `google-services.json`, service account, keystore, atau `.env` yang ter-track; AAB tidak memuat file secret.
- `flutter analyze --fatal-infos` bersih dan **36 test lulus** (7 test keamanan baru).
- AAB ter-obfuscate 46,8 MB beserta 3 file symbols untuk symbolication crash.
- Risiko sisa (debug signing, tanpa pinning, DWARF, dependency usang, monitoring belum aktif) tercatat dan diterima secara eksplisit.
- Uji dinamis `run-as` belum dijalankan karena perangkat uji terputus; langkah dan ekspektasinya didokumentasikan, bukan diklaim.

# Refleksi
- **Risiko keamanan apa yang paling berdampak pada aplikasi Anda dan mengapa?** Kebocoran token/API key (M1/M9). Nilai tersebut memberi akses langsung ke akun atau layanan AI, berlaku lama, dan sering bocor lewat jalur yang dianggap sepele: log, pesan error, backup, atau penyimpanan biasa. Dampaknya lebih besar daripada sekadar data catatan yang bersifat lokal.

- **Kontrol mana yang gagal atau belum ada, dan bagaimana Anda memprioritaskan perbaikannya?** Yang belum ada: certificate pinning, signing produksi, dan monitoring crash. Prioritas saya berdasarkan likelihood x impact: cleartext, backup, dan kebocoran token diperbaiki lebih dulu karena dampaknya tinggi dan perbaikannya murah. Pinning dan signing ditunda karena membutuhkan domain/keystore yang belum tersedia.

- **Bagian mana dari hasil AI yang Anda tolak setelah verifikasi, dan apa alasannya?** AI menyarankan certificate pinning untuk semua endpoint dan `badCertificateCallback` yang mengembalikan `true` sebagai fallback. Keduanya ditolak: pinning domain pihak ketiga (jsonplaceholder, Gemini) tidak stabil karena sertifikat dapat berubah tanpa kendali kita, dan callback `true` justru mematikan manfaat TLS. Pinning hanya masuk akal untuk API kampus sendiri.

- **Risiko sisa apa yang Anda terima, dan dengan justifikasi apa?** Debug signing, DWARF yang tersisa, tanpa pinning, perangkat root, dependency usang, dan monitoring yang belum aktif. Semuanya diterima sementara karena keterbatasan lingkungan tugas (tidak ada Play Console/keystore, `--strip` belum tersedia, perangkat uji terputus), dengan catatan bahwa risiko tersebut wajib diselesaikan sebelum rilis publik.

# Referensi
- [Slide Minggu 15: Secure Mobile Development](../00-slides/Week_15_Secure_Mobile_Development.html)
- [OWASP Mobile Top 10](https://owasp.org/www-project-mobile-top-10/)
- [OWASP MASVS](https://mas.owasp.org/MASVS/)
- [OWASP MASTG](https://mas.owasp.org/MASTG/)
- [Flutter: Security](https://docs.flutter.dev/security)
- [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage)
- [Android: Network security configuration](https://developer.android.com/privacy-and-security/security-config)
- [UU No. 27 Tahun 2022 tentang Pelindungan Data Pribadi](https://peraturan.bpk.go.id/Details/229798/uu-no-27-tahun-2022)
- [MobSF](https://github.com/MobSF/Mobile-Security-Framework-MobSF)

# Screenshot
Hardening konfigurasi Android + network security config
<img src="screenshots/manifest-hardening.png" width="500">

Build release ter-obfuscate + symbols
<img src="screenshots/obfuscation.png" width="450">

Audit secrets dan artefak rilis
<img src="screenshots/secrets-audit.png" width="500">

Test keamanan + analisis statis
<img src="screenshots/tests-security.png" width="500">
