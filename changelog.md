# CHANGELOG

## Gate 1: Fondasi (P07)

Tag: gate-1 | Video demo sistem : https://youtu.be/EFYKzP77fdI

### Jadi

* 5 layar sudah jalan dan bisa dinavigasi: Login, Daftar Laporan, Buat Laporan, Detail dan Timeline, Profil.

* Data sementara disimpan di memori lewat IssueRepository, jadi laporan baru langsung muncul di daftar tapi hilang kalau aplikasi di-restart (SQLite baru di G2).

* Ada dua peran: pelapor cabang (ada tombol +) dan teknisi (daftar kritis dulu, ada banner tiket kritis, bisa ubah status di detail).

* Sudah dicoba di (isi perangkat atau emulator), hasilnya (isi).

### Macet

Sempat beberapa kali macet karena salah ketik perintah di terminal dan sering *typo* hal sepele (kurang nulis titik koma (;), koma (,), atau titik dua (:)). Lumayan bikin *error* merah pas di-run, tapi gampang diperbaiki setelah dicek ulang.

### Keputusan

Aku pakai kelas abstrak IssueRepository dari awal, isinya masih data di memori. Biar di G2 pas ganti ke SQLite aku tidak perlu ubah layar dan provider-nya. Sempat kepikiran langsung pakai SQLite, tapi waktu G1 lebih baik dipakai buat menyelesaikan UI dan cek tiga ukuran layar.

### AI

* **Dibantu AI:** Bikin *boilerplate* (kanvas/kerangka dasar) buat model data, provider, dan navigasi layar. Aku yang isi-isi detail logika dan UI di dalamnya.

* **Prompt kunci:** "Bantu aku buatkan kerangka aplikasi Flutter pakai Provider. Ada 5 layar: Login, Home, Form, Detail, dan Profile. Buatkan juga class model Issue dan IssueRepository pakai data dummy (in-memory list) dulu aja. Navigasi antar layarnya tolong dipasangkan."

* **Aku ubah manual:** Aku ganti tombol-tombolnya manual ke komponen Material 3 (seperti `FilledButton` dan `SegmentedButton`) karena AI kasih *widget* versi lama. Terus, logika filter yang aslinya ditaruh AI terlalu rumit di dalam layar, aku pindah fungsinya ke `issue_provider.dart` biar kode layarnya bersih dan logikanya terpusat.