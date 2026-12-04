# Tujuan
- menentukan bagian aplikasi yang perlu diuji dengan pengujian unit, widget, atau integrasi;
- menulis pengujian unit untuk logika dan kasus tepi;
- menguji tampilan serta interaksi widget Flutter;
- memisahkan dependensi agar kode mudah diuji, termasuk dengan fake repository;
- menjalankan pengujian integrasi dan menggunakan cakupan kode sebagai bahan evaluasi.

# Fitur Utama
Pengujian diterapkan pada project `clean_notes` (`07-week-7-clean-architecture/clean_notes`), yang sudah menerapkan Clean Architecture sehingga logika bisnis bisa diuji tanpa Flutter/SQLite.

| Jenis | Yang diuji | Contoh di project |
|---|---|---|
| Unit | Fungsi/use case tanpa UI | `filterNotes`, `AddNote`, `SyncNotes`, `AskAssistant`, `formatDateTime` |
| Widget | Tampilan dan interaksi | pencarian catatan, empty state, tombol clear |
| Integrasi | Alur utama di perangkat | tambah catatan -> tampil di daftar -> buka detail -> hapus |
| Provider | State + fake repository | sukses/gagal `notesProvider`, `chatProvider`, `authStateProvider` |

## Skenario Pengujian
1. **Sukses** - pencarian `belanja` menemukan catatan berjudul `Belanja mingguan` (case-insensitive).
2. **Kasus tepi** - query kosong/spasi saja mengembalikan semua catatan; query tanpa hasil mengembalikan list kosong (empty state).
3. **Input tidak valid** - `AddNote` menolak judul kosong dan tidak memanggil repository.
4. **Kegagalan** - `GetNotes`/`SyncNotes` meneruskan `Failure` tanpa melempar; provider error dengan fake repository.
5. **Interaksi widget** - mengetik query menyaring daftar; tombol clear mengembalikan daftar lengkap.
6. **Alur utama (integrasi)** - tambah catatan, buka detail, hapus (file `integration_test/app_test.dart`).

# Tech Stack
- Flutter / Dart
- `flutter_test`
- `integration_test` (dev dependency)
- `flutter analyze`, `dart format`, `flutter test --coverage`

# Cara Menjalankan
```
cd 07-week-7-clean-architecture/clean_notes
flutter pub get

# unit + widget test
flutter test

# dengan cakupan
flutter test --coverage

# integrasi (butuh perangkat)
flutter test integration_test/app_test.dart -d <device_id>
```

# Hasil
- `flutter test` -> **29 test lulus**.
- `flutter analyze` -> **No issues found**.
- `flutter test --coverage` -> **206 / 726 baris tercakup (28,4%)**.
- `dart format --set-exit-if-changed lib test integration_test` -> 0 file berubah.
- Test memakai fake repository (`FakeNoteRepository`, `_FakeAssistantRepository`, `FakeTokenStore`) sehingga tidak menyentuh SQLite/jaringan/secure storage sungguhan.

## Rincian Test
| File | Jumlah | Isi |
|---|---|---|
| `test/search_filter_test.dart` | 5 | case-insensitive, trim, query kosong, tanpa hasil, delegasi use case |
| `test/notes_page_test.dart` | 3 | hasil pencarian, empty state, tombol clear |
| `test/notes_usecases_test.dart` | 7 | AddNote validasi/trim, DeleteNote id invalid, SyncNotes |
| `test/get_notes_test.dart` | 2 | GetNotes sukses + failure |
| `test/format_and_model_test.dart` | 5 | format tanggal, fromMap aman null, dirty, toEntity |
| `test/assistant_test.dart` | 6 | validasi pertanyaan, chat sukses, error, retry tanpa duplikasi |
| `test/perf_select_test.dart` | 2 | select mengurangi notifikasi |
| `test/app_test.dart` | 1 | smoke test aplikasi |

## Pengujian Integrasi
File: `integration_test/app_test.dart` (alur tambah -> detail -> hapus).

Perintah yang dipakai:
```
flutter test integration_test/app_test.dart -d RR8RB00GMYW
```

**Kendala:** APK berhasil di-build dan di-install ke perangkat (Samsung SM-A325F, Android 13), tetapi test gagal sebelum berjalan dengan:
```
WebSocketChannelException: HttpException: Connection closed before full header was received
uri = http://127.0.0.1:<port>/<token>/ws
```
Percobaan alternatif `flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart -d RR8RB00GMYW` juga berhenti pada handshake VM service yang sama. Ini kendala lingkungan perangkat/koneksi debug, bukan kegagalan assertion test. Sesuai instruksi codelab, kendala dan perintahnya didokumentasikan di sini.

## Cakupan dan Keterbatasannya
Cakupan 28,4% terlihat rendah karena:
- Lapisan `data` (SQLite, Dio) diuji lewat fake, bukan implementasi asli.
- Halaman presentasi hanya dieksekusi sebagian oleh widget test.
- File `main.dart`, `screenshots_test.dart`, dan generator screenshot tidak dihitung sebagai perilaku.

Angka cakupan dipakai sebagai petunjuk, bukan target. Yang penting: aturan bisnis (validasi, filter, sync, error mapping) punya test yang akan gagal bila perilakunya rusak.

## Temuan yang Belum Terselesaikan
1. Integration test belum bisa dijalankan di perangkat ini karena handshake VM service (didokumentasikan di atas).
2. Cakupan lapisan `data` (repository impl SQLite/Dio) masih rendah; perlu test dengan database in-memory bila ingin menaikkannya.
3. Retry 401 pada `api_client.dart` baru diuji lewat logika/unit, belum dengan backend nyata.

# Refleksi
- **Bug apa yang paling mungkin terlewat tanpa pengujian yang Anda tulis?** Validasi judul kosong dan filter case-sensitive. Tanpa test, `contains` tanpa `toLowerCase` akan diam-diam tidak menemukan `Belanja mingguan` saat pengguna mengetik `belanja`, dan judul kosong bisa tersimpan.

- **Bagian mana yang perlu fake, dan bagaimana fake itu membuat pengujian lebih konsisten?** Repository dan penyimpanan eksternal: `NoteRepository`, `AssistantRepository`, `TokenStore`, dan `PreferencesRepository`. Fake membuat test tidak bergantung pada isi database, jaringan, atau Keystore, sehingga hasilnya deterministik dan cepat.

- **Apa perbedaan nilai yang diberikan pengujian widget dan pengujian integrasi pada fitur Anda?** Widget test memastikan interaksi UI (mengetik query, empty state, tombol clear) benar tanpa perangkat. Integration test memastikan alur nyata lintas layer (UI -> provider -> use case -> SQLite) berjalan di perangkat, termasuk hal yang tidak terlihat di widget test seperti inisialisasi database.

# Referensi
- [Slide Minggu 12: Pengujian dan Jaminan Kualitas](../00-slides/Week_12_Testing_Quality_Assurance.html)
- [Testing Flutter apps](https://docs.flutter.dev/testing/overview)
- [Introduction to widget testing](https://docs.flutter.dev/cookbook/testing/widget/introduction)
- [Integration testing](https://docs.flutter.dev/testing/integration-tests)
- [Dart test package](https://pub.dev/packages/test)

# Screenshot
Hasil `flutter test --coverage` + ringkasan cakupan
<img src="screenshots/test-coverage.png" width="500">

Hasil `flutter analyze`
<img src="screenshots/analyze.png" width="350">
