# Threat Model - clean_notes & campus_notify

## 1. Aset yang Dilindungi
| Aset | Lokasi | Klasifikasi |
|---|---|---|
| Catatan pengguna | SQLite lokal (`clean_notes.db`) | Konfidensial |
| Token akses & refresh | `flutter_secure_storage` (`campus_notify`) | Terbatas |
| API key AI (Gemini) | `flutter_secure_storage` (`clean_notes`) | Terbatas |
| FCM installation ID | memori + backend (simulasi) | Internal |
| Signing key rilis | di luar repo (belum disiapkan) | Terbatas |
| Log aplikasi | perangkat / logcat | Internal |

## 2. Aktor dan Jalur Serangan
| Aktor | Jalur |
|---|---|
| Penyerang dengan akses fisik | membuka data aplikasi, backup, clipboard, screenshot |
| Penyerang di jaringan publik | MITM, DNS spoofing, sertifikat palsu |
| Malware/perangkat root | membaca file aplikasi, memori, log |
| Pihak ketiga (supply chain) | dependency usang/tidak terpercaya |
| Analyzer binary | membongkar APK/AAB untuk mencari string/rahasia |

## 3. Ancaman, Kontrol, dan Risiko Awal
| # | Ancaman | Kontrol yang Ada | Risiko Awal |
|---|---|---|---|
| T1 | Backup otomatis mengekstrak data aplikasi | `android:allowBackup="false"` | Tinggi -> Rendah |
| T2 | Trafik HTTP disadap | `usesCleartextTraffic="false"` + `network_security_config` | Tinggi -> Rendah |
| T3 | Token/API key bocor lewat log atau pesan error | `redactSensitive` pada `FailureException`, token tidak di-log | Tinggi -> Rendah |
| T4 | Token auth dibaca dari SharedPreferences | `flutter_secure_storage` (Keystore/Keychain) | Tinggi -> Rendah |
| T5 | Binary release mudah dibongkar | `--obfuscate` + `--split-debug-info` | Sedang -> Rendah-Sedang |
| T6 | Secret tidak sengaja ter-commit | `.gitignore`, audit `git ls-files` | Tinggi -> Rendah |
| T7 | Dependency usang membawa celah | audit `flutter pub outdated` | Sedang -> Sedang |
| T8 | MITM dengan sertifikat palsu | TLS + system CA (belum pinning) | Sedang -> Sedang |

## 4. Prinsip
- Jangan mempercayai klien: otorisasi tetap di server pada aplikasi nyata.
- Minimisasi data: yang tidak perlu tidak dikirim/di-log.
- Pertahanan berlapis: secure storage + TLS + backup mati + obfuscation.
- Risiko yang tidak dapat dihilangkan dicatat dan diterima secara eksplisit di `risk-register.md`.
