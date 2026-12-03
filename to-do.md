# 📋 TO-DO & PANDUAN KONFIGURASI SUPABASE - ORVIAN MOBILE

Dokumen ini memuat seluruh langkah konfigurasi **Supabase (PostgreSQL, Auth, Storage, RLS, & Realtime)** agar backend cloud terhubung sempurna dengan aplikasi mobile **ORVIAN (Sistem Manajemen Pengurus BEM FT)** sesuai `docs/prd.md`.

---

## 📑 DAFTAR ISI
1. [Langkah 1: Pembuatan Proyek Supabase](#1-pembuatan-proyek-supabase)
2. [Langkah 2: Konfigurasi Platform Android](#2-konfigurasi-platform-android)
3. [Langkah 3: Konfigurasi Supabase Authentication](#3-konfigurasi-supabase-authentication)
4. [Langkah 4: Migrasi Skema PostgreSQL & Seed Data](#4-migrasi-skema-postgresql--seed-data)
5. [Langkah 5: Verifikasi Row Level Security (RBAC)](#5-verifikasi-row-level-security-rbac)
6. [Langkah 6: Konfigurasi Supabase Storage](#6-konfigurasi-supabase-storage)
7. [Langkah 7: Menjalankan Aplikasi dengan Supabase](#7-menjalankan-aplikasi-dengan-supabase)

---

## 1. PEMBUATAN PROYEK SUPABASE
- [ ] Buka [Supabase Dashboard](https://supabase.com/dashboard).
- [ ] Klik **New Project**.
- [ ] Isi **Name**: `orvian-mobile` (atau `orvian-bemft`).
- [ ] Pilih **Region**: `Southeast Asia (Singapore)` (`ap-southeast-1`) untuk latensi terendah di Indonesia.
- [ ] Simpan **Database Password** dengan aman, lalu klik **Create new project**.
- [ ] Setelah proyek aktif, buka **Project Settings > API** dan catat:
  - **Project URL** (`SUPABASE_URL`)
  - **anon / public key** (`SUPABASE_ANON_KEY`)

---

## 2. KONFIGURASI PLATFORM ANDROID
Sudah dikonfigurasi di repositori:
- [x] `android/app/build.gradle.kts`: `minSdk = 23` (kompatibel dengan `mobile_scanner` & `sqflite`).
- [x] `android/app/src/main/AndroidManifest.xml`: izin `INTERNET`, `CAMERA`, serta `<queries>` untuk membuka WhatsApp (`https` / `whatsapp`).
- [ ] (Opsional untuk rilis produksi) Ubah `applicationId` di `android/app/build.gradle.kts` jika ingin menggunakan ID unik sendiri.

---

## 3. KONFIGURASI SUPABASE AUTHENTICATION
- [ ] Di Supabase Dashboard, masuk ke **Authentication > Providers**.
- [ ] Pastikan penyedia **Email** aktif (**Enable Email provider**).
- [ ] (Opsional untuk pengembangan cepat) Matikan **Confirm email** sementara di **Authentication > Providers > Email** agar akun baru bisa langsung login.
- [ ] Di menu **Authentication > Users**, buat akun uji coba / demo sesuai data kelompok:
  - **Admin / Ketua BEM (Full Access):**
    - Email: `256151011@student.ac.id` (Dhede Febrian Purnawiranto)
    - Password: `PengurusFT2025!`
  - **Bendahara (Modul Kas, Iuran & Verifikasi):**
    - Email: `256151002@student.ac.id` (Affan Maulana)
    - Password: `PengurusFT2025!`
  - **Ketua Divisi (Event Divisi, Presensi & Logistik):**
    - Email: `256151026@student.ac.id` (Ahmad Jaiz)
    - Password: `PengurusFT2025!`
  - **Anggota:**
    - Email: `256151028@student.ac.id` (Fasha Luthfi Wimar)
    - Password: `PengurusFT2025!`

---

## 4. MIGRASI SKEMA POSTGRESQL & SEED DATA
File migrasi SQL dan seed data sudah tersedia di repositori ini:
- `supabase/migrations/001_initial_schema.sql`
- `supabase/seed.sql`

Langkah di Supabase Dashboard:
- [ ] Masuk ke **SQL Editor > New query**.
- [ ] Salin seluruh isi [001_initial_schema.sql](supabase/migrations/001_initial_schema.sql) lalu klik **Run**.
- [ ] Buat query baru, salin seluruh isi [seed.sql](supabase/seed.sql) lalu klik **Run**.
- [ ] Pastikan tabel berikut berhasil terbentuk di **Table Editor**:
  - `users`, `organizations`, `divisions`, `members`
  - `events`, `event_participants`, `event_rundowns`, `proposals`
  - `attendance_sessions`, `attendance_records`
  - `accounts`, `transactions`, `dues`, `dues_payments`, `reimbursements`
  - `items`, `loans`, `broadcasts`, `activity_logs`

---

## 5. VERIFIKASI ROW LEVEL SECURITY (RBAC)
File `001_initial_schema.sql` otomatis mengaktifkan **Row Level Security (RLS)** dengan aturan peran sesuai `docs/prd.md`:
- `Admin / Ketua BEM`: Akses penuh organisasi, divisi, anggota, event, presensi, inventaris, dan persetujuan reimburse.
- `Bendahara`: Satu-satunya peran yang diizinkan menambah transaksi kas (`transactions` bersifat **append-only**, `UPDATE`/`DELETE` ditolak RLS demi jejak audit).
- `Ketua Divisi`: Mengelola event divisi, membuka sesi presensi QR, dan memverifikasi pengembalian aset.
- `Anggota`: Mendaftar event, memindai QR hadir, mengajukan izin/reimburse/pinjam aset, dan mengunggah bukti iuran.

---

## 6. KONFIGURASI SUPABASE STORAGE
Skema `001_initial_schema.sql` otomatis membuat bucket berikut:
- `receipts` (private): Bukti nota transaksi, reimburse, & bukti transfer iuran
- `proposals` (private): Berkas PDF proposal kegiatan
- `lpj` (private): Berkas PDF LPJ dekanat
- `items` (public): Foto barang inventaris
- `avatars` (public): Foto profil anggota

Periksa di **Storage > Buckets** untuk memastikan kelima bucket dan policy akses `authenticated` sudah aktif.

---

## 7. MENJALANKAN APLIKASI DENGAN SUPABASE
Aplikasi ORVIAN memakai arsitektur **Hybrid Offline-First (`SQLite` + `Supabase`)**.
- **Tanpa konfigurasi Supabase (Mode Lokal SQLite / Demo):**
  ```powershell
  flutter run
  ```
- **Terhubung penuh ke Supabase Cloud:**
  ```powershell
  flutter run --dart-define=SUPABASE_URL=https://PROJECT_ID.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
  ```
- **Build APK Android:**
  ```powershell
  flutter build apk --release --dart-define=SUPABASE_URL=https://PROJECT_ID.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
  ```

---
*Catatan: Seluruh fitur inti (Beranda, Event, Kas + PDF/Grafik, Presensi QR + Scanner, Inventaris + Cek Pengembalian, Proposal/LPJ, Broadcast, dan Log Aktivitas) bekerja offline-first lewat SQLite lokal dan otomatis tersinkron ke Supabase saat online.*
