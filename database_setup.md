# Setup Database ORVIAN

ORVIAN memakai Supabase untuk autentikasi dan sinkronisasi opsional. Simpan konfigurasi lokal di file `.env` pada folder proyek, sejajar dengan `pubspec.yaml`:

```text
C:\Users\NITRO\supercode\orvian\.env
```

Jangan taruh file ini di `lib/` atau `supabase/`. Flutter tidak membaca `.env` secara otomatis. Perintah run harus menyertakan `--dart-define-from-file=.env`.

## 1. Buat proyek Supabase

1. Buat proyek baru di Supabase dan tunggu sampai status proyek aktif.
2. Dari **Project Settings > API**, salin **Project URL** dan **publishable key**. Jika proyek masih memakai key lama, gunakan `anon` key yang bersifat publik.
3. Jangan pernah memakai `service_role` atau secret key di aplikasi Flutter.

## 2. Buat file `.env`

Buat file `.env` di root proyek dengan format berikut, tanpa tanda kutip:

```dotenv
SUPABASE_URL=https://PROJECT_REF.supabase.co
SUPABASE_ANON_KEY=sb_publishable_REPLACE_WITH_YOUR_PUBLIC_KEY
```

Ganti kedua nilai contoh dengan nilai dari proyek Supabase yang sama. Nama `SUPABASE_ANON_KEY` dipakai oleh kode aplikasi; nilainya boleh berupa publishable key atau legacy anon public key.

File `.env` sudah dikecualikan oleh `.gitignore`. Jangan menghapus aturan tersebut atau memasukkan key ke kode sumber. Key publik tetap dapat dilihat dari aplikasi web, jadi keamanan data harus bergantung pada Row Level Security (RLS), bukan kerahasiaan key.

## 3. Buat tabel, kebijakan, dan bucket

1. Di Supabase, buka **SQL Editor**.
2. Buka dan jalankan seluruh isi [`supabase/migrations/001_initial_schema.sql`](supabase/migrations/001_initial_schema.sql) satu kali pada proyek database yang masih kosong.
3. Pastikan query selesai tanpa error. Skrip membuat tabel, fungsi bantu RLS, kebijakan akses, dan bucket Storage.
4. Jangan menjalankan ulang skrip migrasi ini begitu saja. Tabel memakai `IF NOT EXISTS`, tetapi kebijakan `CREATE POLICY` tidak idempoten dan dapat gagal saat dibuat ulang.

Seed data bersifat opsional. Jika ingin mengisi contoh organisasi, event, akun kas, dan inventaris, jalankan [`supabase/seed.sql`](supabase/seed.sql) setelah migrasi. Seed tidak membuat akun pengguna, anggota, atau pembayaran iuran, dan datanya hanya contoh.

## 4. Aktifkan autentikasi

1. Buka **Authentication > Sign In / Providers** dan aktifkan provider **Email**.
2. Untuk pengujian lokal, matikan sementara konfirmasi email agar registrasi dapat langsung memperoleh sesi dan membuat baris profil melalui kebijakan RLS.
3. Jalankan aplikasi, pilih registrasi akun, lalu gunakan kode undangan contoh `UKMOLAHRAGA25` jika seed organisasi sudah dijalankan.
4. Periksa **Authentication > Users**, lalu tabel `public.users` dan `public.members`. Registrasi yang berhasil harus membuat akun Auth dan profil anggota.
5. Registrasi baru mendapat peran `Anggota`. Untuk pengujian peran bendahara, ubah peran lewat SQL Editor Supabase:

```sql
update public.members
set role = 'Bendahara'
where email = 'EMAIL_AKUN_ANDA';
```

Gunakan peran yang dikenali aplikasi, misalnya `Anggota`, `Bendahara`, `Ketua Divisi`, atau `Admin / Ketua UKM OLAHRAGA`.

Konfirmasi email sebaiknya tetap diaktifkan untuk penggunaan produksi. Alur registrasi aplikasi saat ini langsung menulis profil setelah `signUp`, sehingga alur konfirmasi email perlu ditangani sebelum dipakai di produksi.

## 5. Jalankan aplikasi

Dari root proyek:

```powershell
flutter pub get
flutter run -d chrome --dart-define-from-file=.env
```

Untuk Android atau Windows, ganti `chrome` dengan device ID dari `flutter devices`:

```powershell
flutter devices
flutter run -d <device-id> --dart-define-from-file=.env
```

Gunakan registrasi atau login email untuk menguji Supabase. Tombol **Demo Ketua** dan **Demo Bendahara** melewati autentikasi Supabase dan hanya mengubah peran lokal. Setelah mengubah `.env`, hentikan lalu jalankan ulang aplikasi karena nilainya dimasukkan saat build.

## 6. Periksa koneksi

- Di SQL Editor, jalankan `select id, name, invite_code from public.organizations;` untuk memastikan organisasi tersedia.
- Setelah registrasi, pastikan pengguna muncul di **Authentication > Users** dan profilnya ada di `public.users` serta `public.members`.
- Pantau **Logs** di Supabase jika login atau query ditolak. Pastikan URL dan key berasal dari proyek yang sama dan kebijakan RLS tidak dimatikan.
- Untuk mencoba data contoh, ingat seed tidak membuat anggota atau data iuran.

## Batasan implementasi saat ini

- Web melewati `LocalDatabase` SQLite. Layanan sinkronisasi aplikasi memakai database lokal sebagai antrean dan tempat menyimpan hasil pull, sehingga konfigurasi Supabase saja belum membuat data remote tersimpan atau tampil di UI Chrome.
- ID organisasi seed adalah `org-ukm-olahraga`, sedangkan state dan beberapa jalur sinkronisasi memakai default `org-bemft-2025`. Login juga belum memilih `org_id` anggota sebagai organisasi aktif. Karena itu autentikasi dapat berhasil sementara sinkronisasi data organisasi tetap kosong atau mengarah ke ID yang salah.
- Upload berkas ke Supabase Storage belum sepenuhnya terhubung dari alur UI.
- Beberapa kebijakan awal mengizinkan semua pengguna yang sudah login membaca data tertentu dan membaca/mengunggah objek Storage. Tinjau serta persempit kebijakan sebelum memasukkan data organisasi sungguhan.

Artinya, langkah di atas menghubungkan konfigurasi dan menyiapkan autentikasi Supabase. Sinkronisasi data end-to-end, khususnya di Chrome, masih memerlukan dukungan penyimpanan web dan pemilihan organisasi berdasarkan anggota yang login.
