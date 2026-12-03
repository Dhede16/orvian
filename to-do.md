# 📋 TO-DO & PANDUAN KONFIGURASI FIREBASE - ORVIAN MOBILE

Dokumen ini memuat seluruh langkah konfigurasi **Firebase** yang harus Anda lakukan agar backend cloud terhubung sempurna dengan aplikasi mobile **ORVIAN (Sistem Manajemen Pengurus BEM FT)** sesuai PRD dan Figma design.

---

## 📑 DAFTAR ISI
1. [Langkah 1: Pembuatan Proyek Firebase](#1-pembuatan-proyek-firebase)
2. [Langkah 2: Konfigurasi Platform Android](#2-konfigurasi-platform-android)
3. [Langkah 3: Konfigurasi Platform iOS (Opsional)](#3-konfigurasi-platform-ios)
4. [Langkah 4: Konfigurasi Firebase Authentication](#4-konfigurasi-firebase-authentication)
5. [Langkah 5: Konfigurasi Cloud Firestore (Database)](#5-konfigurasi-cloud-firestore)
6. [Langkah 6: Firestore Security Rules (RBAC)](#6-firestore-security-rules)
7. [Langkah 7: Konfigurasi Firebase Storage](#7-konfigurasi-firebase-storage)
8. [Langkah 8: Konfigurasi Firebase Cloud Messaging (FCM)](#8-konfigurasi-firebase-cloud-messaging)
9. [Langkah 9: Inisialisasi FlutterFire di Flutter](#9-inisialisasi-flutterfire)

---

## 1. PEMBUATAN PROYEK FIREBASE
- [ ] Buka [Firebase Console](https://console.firebase.google.com/).
- [ ] Klik **Add Project** / **Tambahkan Proyek**.
- [ ] Beri nama proyek: `orvian-mobile` (atau `orvian-bemft`).
- [ ] Aktifkan Google Analytics jika diperlukan, pilih Default Account.
- [ ] Tunggu hingga proses provisi proyek selesai.

---

## 2. KONFIGURASI PLATFORM ANDROID
- [ ] Di Project Overview, klik ikon **Android** untuk menambahkan aplikasi Android.
- [ ] **Android Package Name**: `com.example.orvian` (sesuaikan dengan `applicationId` di `android/app/build.gradle`).
- [ ] **App Nickname**: `ORVIAN BEM FT`.
- [ ] **Debug Signing Certificate SHA-1**:
  - Jalankan di terminal:
    ```powershell
    cd android
    ./gradlew signingReport
    ```
  - Salin nilai **SHA-1** dan masukkan ke kolom konfigurasi Firebase. *(Penting untuk autentikasi & push notification)*.
- [ ] Unduh file **`google-services.json`**.
- [ ] Pindahkan file `google-services.json` ke folder:
  ```
  android/app/google-services.json
  ```
- [ ] Periksa file `android/build.gradle` (Project level) pastikan baris ini ada:
  ```groovy
  buildscript {
      dependencies {
          classpath 'com.google.gms:google-services:4.4.2'
      }
  }
  ```
- [ ] Periksa file `android/app/build.gradle` (App level) pastikan plugin diaplikasikan:
  ```groovy
  plugins {
      id "com.android.application"
      id "kotlin-android"
      id "dev.flutter.flutter-gradle-plugin"
      id "com.google.gms.google-services"
  }
  ```
- [ ] Pastikan `minSdkVersion` minimal **21** (disarankan **23** untuk kamera/scanner & sqflite).

---

## 3. KONFIGURASI PLATFORM iOS (OPSIONAL)
- [ ] Di Firebase Console, klik **Add App** -> **iOS**.
- [ ] **iOS Bundle ID**: `com.example.orvian` (sesuaikan dengan Xcode/Runner).
- [ ] Unduh **`GoogleService-Info.plist`** dan letakkan di `ios/Runner/GoogleService-Info.plist`.

---

## 4. KONFIGURASI FIREBASE AUTHENTICATION
- [ ] Masuk ke menu **Build > Authentication** di Firebase Console.
- [ ] Klik **Get Started**.
- [ ] Di tab **Sign-in method**, aktifkan penyedia **Email/Password**.
- [ ] Di tab **Users**, buat akun uji coba asistensi/demo sesuai yang tertera di layar login aplikasi:
  - **Akun Ketua BEM (Full Access):**
    - Email: `256151011@student.ac.id` (Dhede Febrian Purnawiranto)
    - Password: `PengurusFT2025!`
  - **Akun Bendahara (Kas & LPJ):**
    - Email: `256151002@student.ac.id` (Affan Maulana)
    - Password: `PengurusFT2025!`
  - **Akun Anggota / Koordinator:**
    - Email: `256151026@student.ac.id` (Ahmad Jaiz)
    - Password: `PengurusFT2025!`
  - **Akun Sekretaris:**
    - Email: `256151028@student.ac.id` (Fasha Luthfi Wimar)
    - Password: `PengurusFT2025!`

---

## 5. KONFIGURASI CLOUD FIRESTORE (DATABASE)
- [ ] Masuk ke menu **Build > Firestore Database**.
- [ ] Klik **Create Database**.
- [ ] Pilih lokasi: **`asia-southeast2` (Jakarta)** untuk performa latensi terendah di Indonesia.
- [ ] Mulai dalam mode: **Production Mode**.
- [ ] Buat koleksi-koleksi utama (Collections) sesuai skema PRD:

| Koleksi | Deskripsi | Dokumen Contoh / Field Utama |
|---|---|---|
| `users` | Profil Pengguna | `uid`, `email`, `name`, `nim`, `photoUrl`, `phone`, `createdAt` |
| `organizations` | Data Organisasi | `name: "BEM FT 2025"`, `period: "2025/2026"`, `inviteCode: "BEMFT25"`, `campus: "Kampus Utama"` |
| `divisions` | Divisi BEM | `orgId`, `name: "PSDM"`, `code: "psdm"`, `memberCount: 8` |
| `members` | Relasi User & Role | `userId`, `orgId`, `divisionId`, `role: "Ketua Pelaksana" \| "Bendahara" \| "Anggota"`, `status: "Aktif"` |
| `events` | Manajemen Kegiatan | `name: "LDKM 2025"`, `category: "PSDM"`, `startDate`, `endDate`, `location`, `capacity: 100`, `registered: 84`, `budgetTarget: 18500000`, `budgetRealized: 12000000`, `isPriority: true`, `status: "Mendatang"` |
| `attendance_sessions`| Sesi Presensi QR | `orgId`, `title: "Rapat Pleno Koordinasi"`, `room: "Ruang Rapat BEM"`, `token`, `expiresAt`, `isActive: true`, `totalMembers: 50`, `presentCount: 42` |
| `attendance_records` | Log Presensi Hadir | `sessionId`, `memberId`, `memberName`, `status: "Hadir" \| "Izin" \| "Alpha"`, `timestamp: timestamp` |
| `accounts` | Rekening / Kas Buku | `name: "Bank Mandiri"`, `accountNumber: "137-00-xxxx"`, `balance: 12300000` |
| `transactions` | Transaksi Kas (Append-only) | `type: "in" \| "out"`, `amount: 450000`, `category: "Konsumsi Rapat"`, `sourceAccount: "Bank Mandiri"`, `eventId: "ldkm-2025"`, `description`, `receiptUrl`, `createdAt` |
| `dues` | Iuran Kas Wajib | `period: "November 2025"`, `dueAmount: 25000`, `totalMembers: 50`, `paidMembers: 34`, `unpaidMembers: 16` |
| `dues_payments` | Pembayaran Iuran Anggota | `duesId`, `memberId`, `memberName`, `status: "Lunas" \| "Menunggak" \| "Verifikasi"`, `proofUrl` |
| `items` | Katalog Inventaris & Logistik | `code: "IN-01"`, `name: "Proyektor Epson EB-X400"`, `category: "Elektronik"`, `totalUnits: 3`, `availableUnits: 3`, `location: "Gudang BEM FT Rak B-2"`, `condition: "Baik"` |
| `loans` | Peminjaman Inventaris | `itemId`, `borrowerName: "Ahmad Jaiz"`, `division: "Kominfo"`, `units: 1`, `borrowDate`, `returnDeadline`, `status: "Dipinjam" \| "Dikembalikan" \| "Tenggat"` |
| `proposals` | Pengajuan Proposal & LPJ | `title`, `eventId`, `budget: 18500000`, `stage: 3`, `status: "Pengesahan Dekanat"`, `deadline: "15 Nov 2025"`, `files: []` |
| `broadcasts` | Pengumuman Organisasi | `title`, `content`, `target: "Semua Anggota"`, `priority: "Urgent"`, `sentAt`, `pushEnabled: true`, `waEnabled: true` |

---

## 6. FIRESTORE SECURITY RULES
- [ ] Di tab **Firestore Database > Rules**, tempel aturan keamanan Role-Based Access Control berikut:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    // Helper Functions
    function isAuthenticated() {
      return request.auth != null;
    }
    
    function getUserRole() {
      return request.auth.token.role;
    }

    // Koleksi Users
    match /users/{userId} {
      allow read: if isAuthenticated();
      allow write: if isAuthenticated() && request.auth.uid == userId;
    }

    // Koleksi Organisasi & Divisi
    match /organizations/{orgId} {
      allow read: if isAuthenticated();
      allow write: if isAuthenticated();
    }
    
    match /divisions/{divId} {
      allow read: if isAuthenticated();
      allow write: if isAuthenticated();
    }

    // Event & Program Kerja
    match /events/{eventId} {
      allow read: if isAuthenticated();
      allow create, update: if isAuthenticated();
      allow delete: if isAuthenticated();
    }

    // Transaksi Kas (Append-only: tidak boleh di-delete langsung)
    match /transactions/{txId} {
      allow read: if isAuthenticated();
      allow create: if isAuthenticated();
      allow update, delete: if false; // Append-only untuk audit trail
    }

    // Presensi & Absensi QR
    match /attendance_sessions/{sessionId} {
      allow read: if isAuthenticated();
      allow write: if isAuthenticated();
    }

    match /attendance_records/{recordId} {
      allow read: if isAuthenticated();
      allow create: if isAuthenticated();
      allow update: if isAuthenticated();
    }

    // Inventaris & Peminjaman
    match /items/{itemId} {
      allow read: if isAuthenticated();
      allow write: if isAuthenticated();
    }

    match /loans/{loanId} {
      allow read: if isAuthenticated();
      allow write: if isAuthenticated();
    }

    // Proposal & Broadcast
    match /proposals/{propId} {
      allow read: if isAuthenticated();
      allow write: if isAuthenticated();
    }

    match /broadcasts/{bcId} {
      allow read: if isAuthenticated();
      allow create: if isAuthenticated();
    }
  }
}
```

---

## 7. KONFIGURASI FIREBASE STORAGE
- [ ] Masuk ke menu **Build > Storage**.
- [ ] Klik **Get Started** dan pilih lokasi `asia-southeast2`.
- [ ] Buat struktur folder di Storage:
  - `receipts/` : Bukti nota & transfer kas
  - `proposals/` : Berkas PDF proposal kegiatan
  - `lpj/` : Berkas PDF LPJ dekanat
  - `items/` : Foto barang inventaris
  - `avatars/` : Foto profil anggota BEM
- [ ] Konfigurasi **Storage Rules**:
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.resource.size < 10 * 1024 * 1024; // Maksimal 10MB
    }
  }
}
```

---

## 8. KONFIGURASI FIREBASE CLOUD MESSAGING (FCM)
- [ ] Masuk ke **Project Settings > Cloud Messaging**.
- [ ] Aktifkan **Firebase Cloud Messaging API (V1)**.
- [ ] Catat Server Key / Generate Private Key (Service Account) untuk backend WhatsApp Bot / Webhook reminder.
- [ ] Untuk Android, pastikan notification channel id dibuat di aplikasi (`orvian_urgent_notifications`, `orvian_general`).

---

## 9. INISIALISASI FLUTTERFIRE
Jika ingin menghubungkan langsung dependensi Firebase ke Flutter:
- [ ] Install Firebase CLI di laptop:
  ```powershell
  npm install -g firebase-tools
  dart pub global activate flutterfire_cli
  ```
- [ ] Login ke Firebase CLI:
  ```powershell
  firebase login
  ```
- [ ] Konfigurasikan proyek otomatis ke dalam Flutter:
  ```powershell
  flutterfire configure --project=orvian-mobile
  ```
  *(Perintah ini akan secara otomatis membuat file `lib/firebase_options.dart`)*.
- [ ] Di file `lib/main.dart`, baris inisialisasi sudah siap dipanggil:
  ```dart
  WidgetsFlutterBinding.ensureInitialized();
  // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  ```

---
*Catatan: Aplikasi ORVIAN sudah didesain arsitektur Offline-First ready. Frontend saat ini berjalan responsif dan cepat menggunakan Local Mock State & Model Repository, siap disambungkan ke SQLite dan Firebase kapan saja tanpa mengubah tata letak UI.*

