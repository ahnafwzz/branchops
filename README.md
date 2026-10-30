# BranchOps

Aplikasi Android untuk melaporkan dan melacak masalah operasional bisnis multi-cabang (mesin kasir rusak, pipa bocor, stok habis). Rencananya laporan dibuat lengkap dengan foto dan lokasi, tetap bisa dibuat saat offline, lalu terkirim otomatis saat sinyal kembali (dikerjakan bertahap di G2 dan G3). Proyek capstone mata kuliah PPB, domain Local Business Solutions.

## Status

| Gate | Isi | Status |
|---|---|---|
| G1 Fondasi | UI utuh, navigasi, data sementara di memori | dikerjakan |
| G2 Data | Supabase REST, SQLite, offline | belum |
| G3 Arsitektur dan Kualitas | state terpusat, test, kamera dan GPS | belum |
| G4 Rilis | profiling, signed build, dokumentasi | belum |

## Fitur saat ini (G1)

- Login dua peran: pelapor cabang dan teknisi (masih pura-pura, belum ke server)
- Daftar laporan dengan ringkasan per status dan filter status
- Buat laporan (nama pelapor, judul, deskripsi, kategori, prioritas)
- Detail laporan dengan timeline status
- Teknisi: daftar urut kritis dulu, banner tiket kritis, ubah status dan catatan
- Profil dengan info akun dan tombol keluar

## Stack

Flutter, Provider (state), uuid. Rencana berikutnya: sqflite (penyimpanan lokal) dan Supabase (login, REST API, penyimpanan foto).

## Menjalankan

```
flutter pub get
flutter run
flutter test
```

## Struktur

```
lib/
  models/          Issue, IssueEvent
  repositories/    IssueRepository (abstrak) dan versi memori
  providers/       AuthProvider, IssueProvider
  screens/         login, home, daftar, form, detail, profil
  widgets/         IssueCard, Pembungkus
  utils/           konstanta dan format waktu
```

Akses data lewat `IssueRepository` supaya penyimpanan di memori bisa diganti SQLite dan Supabase tanpa mengubah layar.

## Pemakaian AI

Dideklarasikan di setiap blok gate pada [CHANGELOG.md](CHANGELOG.md).
