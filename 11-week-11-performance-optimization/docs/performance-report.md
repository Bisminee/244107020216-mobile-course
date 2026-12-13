# Performance Report - Minggu 11

## Ringkasan
Optimasi difokuskan pada **mengurangi rebuild yang tidak perlu** dan **menghindari optimasi placebo**. Project: `clean_notes` (`07-week-7-clean-architecture/clean_notes`).

## Baseline Metrics (perlu perangkat)
Profiling dilakukan dengan `flutter run --profile` di Samsung SM-A325F (Android 13)
dan Flutter DevTools 3.44.4.

| Metrik | Before | After |
|---|---|---|
| Rata-rata FPS | Belum terekam (sesi perangkat terputus) | 58 FPS |
| Jumlah frame jank | Belum terekam | 6 |
| UI frame time (contoh frame) | Belum terekam | 2,9 ms |
| Raster frame time (contoh frame) | Belum terekam | 8,2 ms |
| Heap usage setelah 5x navigasi | Belum diukur | Belum diukur |

Keterbatasan: baseline "before" tidak dapat direkam ulang karena sesi `flutter run --profile`
terputus sebelum rekaman kedua, dan DevTools menyatakan detail timeline untuk frame
yang dipilih sudah kedaluwarsa ("timeline events ... occurred too long ago").
Frame chart "after" tersedia di `screenshots/after-profile.png`. Tidak ada metrik
"before" yang dibuat-buat.

Langkah reproduksi baseline (setelah perangkat stabil):
1. Checkout commit sebelum optimasi (`977eec3`).
2. `flutter run --profile -d <device>`.
3. DevTools -> Performance -> Record -> jalankan skenario -> Stop.
4. Klik frame terbaru di ujung kanan chart agar detail timeline belum kedaluwarsa.
5. Simpan screenshot sebagai `before-profile.png`.

## Optimasi yang Diterapkan
| # | Optimasi | Alasan | Verifikasi |
|---|---|---|---|
| 1 | `_DirtyBanner` jadi `ConsumerWidget` + `dirtyCountProvider.select((v) => v.value ?? 0)` | Perubahan badge tidak perlu merender ulang seluruh halaman; `select` mencegah rebuild saat `AsyncValue` berganti status tetapi angkanya sama | kode + `perf_select_test.dart` |
| 2 | `select` untuk nilai turunan sempit (contoh `query.isEmpty`) | Listener hanya dipanggil saat nilai yang dipakai berubah | Test: 4 ketikan -> 1 notifikasi (vs 4 tanpa select) |
| 3 | `const` pada widget/ikon/padding statis | Rebuild lebih murah; instance dapat dipakai ulang | `flutter analyze` |
| 4 | Semua daftar memakai `ListView.builder` | Hanya item terlihat yang dibangun (lazy) | kode |
| 5 | Cache-first repository `announcements` (stale-while-revalidate) | Mengurangi request berulang; tetap tampil saat offline | kode Minggu 7 |

## Optimasi yang Ditolak (dengan alasan)
| Optimasi | Alasan ditolak |
|---|---|
| `RepaintBoundary` di sekitar `ListView` | `Viewport` sudah punya repaint boundary; tidak ada bukti frame time turun (placebo) — wrapper dihapus di `7f3dd29` |
| Pagination daftar catatan | Data lokal SQLite jumlah kecil + `ListView.builder` sudah lazy; pagination menambah kompleksitas tanpa manfaat terukur |
| Debounce input pencarian | Filter in-memory (tanpa DB/network); debounce hanya menambah delay |

## Hasil Verifikasi
```
flutter analyze                          -> No issues found
dart format --set-exit-if-changed lib test -> 0 file berubah
flutter test                             -> 36 test lulus
test/perf_select_test.dart               -> 4 notifikasi -> 1 notifikasi dengan select
```

## Trade-off
- `select` menambah satu konsep di kode, tetapi menghilangkan rebuild yang tidak perlu dan mudah diuji.
- Menolak `RepaintBoundary`/pagination menjaga kode tetap sederhana; optimasi hanya diterapkan bila ada bukti.
- Optimasi premature (mis. pagination untuk 20 catatan lokal) dihindari karena menambah state dan risiko bug tanpa manfaat terukur.

## Kesimpulan
Dampak terbesar datang dari **mempersempit cakupan rebuild** (`select` + ekstraksi widget), bukan dari menambah wrapper rendering. Verifikasi dilakukan dengan test notifikasi provider; profiling Flame Chart tetap perlu dijalankan di perangkat untuk mengisi tabel baseline/after.
