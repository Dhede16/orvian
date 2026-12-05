# ORVIAN

ORVIAN adalah aplikasi Flutter untuk membantu pengurus organisasi mahasiswa mengelola kegiatan dan operasional organisasi dalam satu tempat. Aplikasi ini mencakup pencatatan event, keuangan, iuran, presensi, inventaris, proposal, dan pengumuman.

## Tujuan

ORVIAN dibuat untuk menyediakan alur kerja yang lebih tertata bagi pengurus. Informasi kegiatan, transaksi, kehadiran, dan aset dapat dicatat melalui modul yang saling terhubung, sehingga pengurus lebih mudah memantau status pekerjaan dan menyiapkan laporan.

Proyek ini masih dalam tahap pengembangan. Mode lokal dan beberapa alur UI dapat dicoba tanpa akun backend, sedangkan penggunaan bersama dan sinkronisasi memerlukan konfigurasi Supabase.

## Fitur

### Beranda dan akun

- Ringkasan organisasi dan aktivitas.
- Navigasi ke modul utama.
- Profil pengguna, preferensi notifikasi, dan status koneksi/sinkronisasi.
- Kontrol akses berdasarkan peran, seperti admin/ketua organisasi, bendahara, ketua divisi, dan anggota.

### Event dan proposal

- Membuat event dengan divisi, jadwal, lokasi, kapasitas, anggaran, dan status prioritas.
- Mencari event serta memfilter daftar berdasarkan status dan kategori.
- Melihat detail event, mendaftarkan peserta, mengelola kepanitiaan, dan menyusun rundown.
- Melihat status proposal/LPJ dan mencatat informasi berkas revisi.

### Keuangan dan iuran

- Mencatat pemasukan dan pengeluaran serta melihat ringkasan transaksi.
- Memfilter transaksi dan membuat laporan PDF.
- Memantau iuran anggota, status pembayaran, dan bukti yang dipilih.
- Mengajukan dan memproses reimburse sesuai peran pengguna.

### Presensi dan inventaris

- Membuka sesi presensi, membuat kode QR, mencatat kehadiran atau izin, dan melihat arsip sesi.
- Memindai QR menggunakan kamera atau memasukkan kode secara manual.
- Mencari dan memfilter inventaris.
- Mencatat peminjaman, mengurangi stok yang tersedia, serta memverifikasi pengembalian dan kondisi aset.

### Broadcast

- Menyusun pengumuman dengan target dan tingkat prioritas.
- Menyimpan broadcast dan membuat notifikasi di dalam aplikasi jika opsi notifikasi lokal diaktifkan.

## Teknologi

- Flutter dan Dart.
- SQLite untuk penyimpanan lokal pada platform yang didukung.
- Supabase Auth, PostgreSQL, dan Storage sebagai integrasi backend opsional.
- `mobile_scanner` untuk pemindaian QR.
- `image_picker` dan `file_picker` untuk memilih gambar atau berkas.
- `pdf` dan `printing` untuk membuat dan menampilkan laporan PDF.

## Persiapan

Siapkan:

1. Flutter SDK dengan Dart yang memenuhi batas di [`pubspec.yaml`](pubspec.yaml), yaitu Dart 3.13.4 atau lebih baru.
2. Visual Studio 2022 dengan workload **Desktop development with C++**, termasuk MSVC, CMake tools, dan Windows SDK jika ingin build untuk Windows.
3. Android Studio dan Android SDK jika ingin menjalankan aplikasi di emulator atau perangkat Android.
4. Perangkat Android dengan kamera untuk mencoba pemindaian QR. Berikan izin kamera saat diminta.
5. Koneksi internet jika ingin menggunakan Supabase.
6. Proyek Supabase hanya jika membutuhkan autentikasi dan sinkronisasi server. Mode lokal tidak memerlukannya.

Periksa instalasi Flutter dan perangkat yang tersedia:

```shell
flutter --version
flutter doctor
flutter devices
```

## Menjalankan aplikasi secara lokal

Dari direktori proyek, ambil dependensi lalu jalankan aplikasi:

```shell
flutter pub get
flutter run
```

Untuk memilih perangkat tertentu, gunakan ID yang ditampilkan oleh `flutter devices`:

```shell
flutter run -d <device-id>
```

Untuk menjalankan versi web di Chrome:

```shell
flutter run -d chrome
```

Untuk menjalankan aplikasi Windows:

```shell
flutter run -d windows
```

Build release Windows:

```powershell
flutter build windows --release
$release = 'build\windows\x64\runner\Release'
Copy-Item "$release\*" -Destination . -Recurse -Force
```

Build menghasilkan `orvian.exe` di `build\windows\x64\runner\Release`. Perintah salin menaruh executable beserta DLL dan folder `data` yang dibutuhkan di root proyek. Biarkan berkas pendukung tersebut tetap di samping `orvian.exe`.

Pada halaman login, tombol **Demo Ketua** dan **Demo Bendahara** membuka aplikasi dengan peran uji coba. Tombol tersebut melewati autentikasi backend dan hanya ditujukan untuk demonstrasi. Instalasi baru dapat menampilkan daftar kosong karena data contoh tidak otomatis dimasukkan ke SQLite lokal.

## Menghubungkan Supabase

Supabase bersifat opsional. Tanpa konfigurasi, aplikasi tidak menginisialisasi klien Supabase.
Panduan setup lengkap ada di [database_setup.md](database_setup.md).

1. Buat proyek Supabase.
2. Buka SQL Editor pada proyek tersebut, lalu jalankan [`supabase/migrations/001_initial_schema.sql`](supabase/migrations/001_initial_schema.sql).
3. Jalankan [`supabase/seed.sql`](supabase/seed.sql) agar organisasi dan kode undangan tersedia untuk registrasi. Seed juga berisi contoh akun kas, event, dan inventaris; ganti data contoh sebelum penggunaan sungguhan.
4. Aktifkan metode autentikasi email dan kata sandi yang akan digunakan.
5. Salin `.env.example` menjadi `.env`, isi URL dan publishable/anon key dari proyek yang sama, lalu jalankan:

```powershell
Copy-Item .env.example .env
flutter run -d chrome --dart-define-from-file=.env
```

Gunakan publishable/anon key untuk aplikasi klien. Jangan pernah memasukkan `service_role` key ke dalam aplikasi, perintah build yang dibagikan, atau repositori.

Migrasi menyiapkan tabel, kebijakan Row Level Security, dan bucket Storage. Sebelum memakai data sungguhan, tinjau kebijakan tersebut, kecocokan organisasi dan peran, serta alur sinkronisasi di lingkungan Supabase Anda. Konfigurasi SQL saja belum menjadikan aplikasi siap produksi.

## Penyimpanan dan batasan saat ini

- Pada platform dengan dukungan SQLite, perubahan lokal dapat disimpan dan menunggu sinkronisasi. Sinkronisasi server memerlukan Supabase yang sudah dikonfigurasi dan sesi login yang valid.
- Kode penyimpanan lokal melewati SQLite pada web. Tanpa Supabase, data web hanya berada di memori dan tidak bertahan setelah aplikasi dimuat ulang.
- Tombol demo mengganti peran untuk uji coba. Tombol itu bukan pengganti autentikasi atau manajemen akun produksi.
- Pemilih berkas proposal dan bukti saat ini belum mengunggah isi berkas ke Supabase Storage. Beberapa alur hanya mencatat nama atau path berkas.
- Opsi broadcast membuat notifikasi lokal dalam aplikasi. Integrasi push notification jarak jauh belum disiapkan.
- Migrasi dan seed Supabase merupakan titik awal pengembangan. Uji ulang izin kamera, autentikasi, kebijakan akses, sinkronisasi, dan penyimpanan berkas sebelum penggunaan organisasi.

## Pengujian dan pemeriksaan

Jalankan analyzer dan seluruh tes:

```shell
flutter analyze
flutter test
```

## Struktur proyek

```text
lib/
  core/
    config/       Konfigurasi Supabase
    database/     Penyimpanan lokal SQLite
    models/       Model data
    services/     Autentikasi, sinkronisasi, PDF, dan akses
    state/        State aplikasi
    theme/        Warna dan tema
  features/
    auth/         Login dan profil
    beranda/      Ringkasan
    broadcast/    Pengumuman
    event/        Event dan detail kegiatan
    kas/          Transaksi, iuran, dan laporan
    navigation/   Navigasi utama
    operasional/  Presensi dan inventaris
    proposal/     Pelacakan proposal dan LPJ
supabase/
  migrations/     Skema dan kebijakan backend
  seed.sql        Data contoh Supabase
test/             Tes widget dan layanan
```
