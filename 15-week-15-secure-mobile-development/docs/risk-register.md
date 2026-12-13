# Risk Register - Risiko Sisa

| ID | Risiko | Kemungkinan | Dampak | Keputusan | Justifikasi | Tindak Lanjut |
|---|---|---|---|---|---|---|
| R-01 | Release ditandatangani debug key | Tinggi | Tinggi | Diterima sementara | Hanya untuk tugas/beta internal, bukan distribusi publik | Buat keystore produksi + simpan di GitHub Secrets sebelum rilis |
| R-02 | Tidak ada certificate pinning | Rendah-Sedang | Sedang | Diterima | Domain yang dipakai adalah pihak ketiga (jsonplaceholder, Gemini); pinning domain pihak ketiga tidak disarankan | Terapkan pinning hanya jika memakai API kampus sendiri |
| R-03 | DWARF debug info tersisa di ELF | Rendah | Rendah | Diterima | `--strip` belum tersedia di Flutter 3.44.4 | Upgrade Flutter/AGP lalu build ulang dengan strip |
| R-04 | Perangkat root dapat membaca memori aplikasi | Sedang | Tinggi | Diterima | Keterbatasan platform; secure storage hanya melindungi data tersimpan | Deteksi root opsional, jangan simpan data sensitif berlebih |
| R-05 | 15 dependency usang | Sedang | Sedang | Diterima sementara | Upgrade menyeluruh berisiko regresi; dilakukan bertahap | Jadwalkan upgrade + jalankan test tiap paket |
| R-06 | API key AI tersimpan di perangkat | Sedang | Sedang | Diterima | Diperlukan agar fitur AI berjalan tanpa backend; disimpan di secure storage | Gunakan kunci ber-scope terbatas dan rotasi berkala |
| R-07 | Crashlytics/Analytics belum aktif | Tinggi | Sedang | Diterima sementara | `google-services.json` untuk `com.example.clean_notes` belum tersedia | Tambahkan aplikasi di Firebase Console lalu verifikasi dashboard (Minggu 14) |
| R-08 | Uji dinamis perangkat belum dijalankan | Sedang | Sedang | Diterima sementara | Perangkat uji terputus saat review | Jalankan `run-as`/secure storage demo saat perangkat tersambung |

## Keputusan
Risiko R-01, R-03, R-05, R-07, dan R-08 harus diselesaikan sebelum rilis publik.
R-02, R-04, dan R-06 adalah risiko yang diterima dengan kontrol tambahan dan
pemantauan, bukan diabaikan.
