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

## Gate 2: Data (P10)

Tag: gate-2 | Video: https://youtu.be/3M35kc0uHM0

### Jadi
- Aplikasi terhubung ke Supabase lewat REST (paket http, tanpa SDK): daftar, masuk, baca, tulis, dan hapus laporan.
- Token disimpan di flutter_secure_storage, jadi sesi tetap ada setelah aplikasi ditutup.
- Data tersimpan di SQLite. Laporan yang dibuat saat offline mengantre (Tertunda) dan terkirim otomatis saat koneksi kembali.
- Tiga kegagalan dibedakan: tidak ada jaringan (oranye), sesi berakhir (kembali ke login dengan pesan), data ditolak server (merah, misalnya akun belum diaktifkan admin).
- Hak akses dijaga RLS di server: pelapor hanya melihat laporan cabangnya, teknisi melihat semua dan hanya bisa mengubah status, pelapor bisa membatalkan laporan yang masih Baru.
- Kunci Supabase ada di .env yang tidak ikut ke repo.
- Belum ada: foto dan GPS (G3). Ubah status dan batalkan laporan butuh internet.

### Macet
- RLS tabel issues sempat kumatikan sementara untuk melihat error aslinya. Setelah itu kuhidupkan lagi dan kuperiksa daftar policy dan izin tabelnya.
- SQL untuk mengaktifkan akun teknisi sempat tidak memasukkan baris apa pun karena mencari cabang bernama "Teknisi 02". Ternyata teknisi tidak perlu cabang, jadi branch_id dikosongkan.
- Penanda Online tetap Online saat URL server kusalahkan, karena hanya mengukur jaringan HP, bukan keterjangkauan server. Pesan kegagalannya kubedakan.
- (tambahkan satu kendala lain kalau ada)

### Keputusan
Laporan baru selalu disimpan ke SQLite dulu, baru dikirim. Kalau server membalas 409 (id sudah ada), laporan dianggap sudah terkirim. Alasan: satu jalur kode untuk online dan offline, dan kirim ulang tidak menggandakan data karena id dibuat di HP. Alternatif yang ditolak: kirim langsung ke server dengan cadangan offline, karena menimbulkan dua jalur yang bisa bertentangan.

### AI
- **Dibantu AI:** Implementasi awal seluruh komponen G2 (`database_helper`, `issue_repository_sqlite`, `sync_service`, `auth_provider`, serta layar login dan profil) saya bangun terlebih dahulu. Claude (Anthropic) kemudian digunakan sebagai *code reviewer* untuk mengecek potensi *bug*, merapikan struktur klien API, serta memvalidasi rancangan *query* SQL dan aturan RLS di Supabase agar sesuai dengan kebutuhan relasi tabel.
- **Prompt kunci:** *"Bantu review file-file ini untuk mengecek potensi bug pada alur sinkronisasi dan autentikasi, lalu berikan saran perbaikan struktur kodenya per bagian agar lebih rapi dan mudah dipelihara."*
- **Yang saya kerjakan & ubah manual beserta alasannya:**
  - Mengeksekusi skema SQL di Supabase secara langsung, membuat akun uji (dua pelapor dan satu teknisi), serta mengisi tabel `profiles`. **Alasan:** peran dan cabang hanya boleh ditetapkan oleh admin agar tidak ada pengguna yang bisa mendaftar sendiri sebagai teknisi.
  - Mengosongkan `branch_id` khusus untuk akun teknisi. **Alasan:** teknisi pusat tidak terikat pada satu cabang tertentu, dan halaman profilnya harus menampilkan *Kantor Pusat*.
  - Menyesuaikan fungsi masuk di `auth_provider.dart` dengan menambahkan pesan *"Email belum dikonfirmasi"* serta menghapus notifikasi *"Sesi berakhir"* saat pengguna mencoba masuk ulang. **Alasan:** menampilkan pesan *"Email atau kata sandi salah"* untuk semua respons *error* 400 membingungkan pengguna.
  - Menonaktifkan RLS tabel `issues` sementara saat *debugging* untuk melacak *error* relasi *foreign key* aslinya, lalu mengaktifkannya kembali dan memverifikasi ulang seluruh *policy* serta izin tabel. **Alasan:** memastikan keamanan data tetap terjaga dan tidak terbuka untuk akses ilegal.
  - Melakukan pengujian mandiri terhadap tiga skenario kegagalan (memutus jaringan, merusak token sementara, dan mengubah `SUPABASE_URL` di `.env`). **Alasan:** memastikan ketiga kondisi *error* tersebut memberikan umpan balik yang jelas dan berbeda di sisi pengguna.
- **Analisis:** Pada saran awal AI, `connectivity_plus` digunakan untuk penanda *Online/Offline* sekaligus penentu apakah sinkronisasi dijalankan. Saat saya uji dengan mengubah URL server menjadi alamat yang salah, penanda tetap berstatus *Online*, tetapi *snackbar* justru menampilkan *"Tidak ada koneksi internet"*. Ternyata, `connectivity_plus` hanya mendeteksi ketersediaan jaringan di perangkat (Wi-Fi/seluler), bukan keterjangkauan server. Oleh karena itu, saya menyimpulkan bahwa penanda *Online* hanya mencerminkan status jaringan HP, sedangkan status server harus dibedakan dari hasil *request* HTTP. Pesan kegagalan kemudian dipisah menjadi *"Tidak ada koneksi internet"* (mode pesawat/tanpa sinyal) dan *"Tidak dapat terhubung ke server"* (server tidak terjangkau).