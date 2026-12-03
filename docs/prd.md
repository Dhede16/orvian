# **Dokumen Rencana Aplikasi**

## **Identitas Proyek**

Proyek Akhir mata kuliah Pemrograman Perangkat Bergerak. Nama aplikasi: **ORVIAN**, aplikasi manajemen organisasi untuk mengatur event, keuangan, presensi, dan inventaris.

| Anggota kelompok | NIM |
| :---- | :---- |
| Dhede Febrian Purnawiranto | 256151011 |
| Affan | 256151002 |
| Ahmad Jaiz | 256151026 |
| Fasha Luthfi Wimar | 256151028 |

## **1\. Ringkasan & Latar Belakang**

Deskripsi singkat: Organisir adalah aplikasi mobile Flutter yang menyatukan event, keuangan, presensi, dan inventaris organisasi kampus dalam satu aplikasi.

**Masalah saat ini.** Pengurus mencatat rapat dan event di grup chat, kas di buku atau Excel, dan peminjaman barang di catatan terpisah. Akibatnya data tersebar, presensi rapat lambat direkap, laporan kas telat dibuat, dan barang sering terlambat kembali.

**Tujuan produk.**

•       Pengurus melihat saldo kas, rapat yang sedang berlangsung, agenda terdekat, dan aset yang dipinjam dari satu layar Beranda.

•       Presensi rapat lewat QR code dan laporan kas tersedia tanpa rekap manual.

•       Peran dan divisi menentukan fitur yang bisa diakses setiap pengurus..

## **2\. Target Pengguna, Divisi & Hak Akses**

Setiap pengguna punya satu peran dan satu divisi; desain menampilkannya sebagai badge di Beranda (contoh: Ketua Divisi PSDM). Pembagian hak akses di bawah adalah usulan dan belum tergambar di desain.

| Peran | Tugas utama | Event | Kas | Operasional (presensi & inventaris) |
| :---- | :---- | :---- | :---- | :---- |
| Admin / Ketua BEM | Mengelola organisasi, divisi, anggota, dan peran | Penuh | Lihat \+ setujui reimburse | Penuh |
| Bendahara | Mencatat kas, iuran, dan laporan | Lihat | Penuh | Lihat |
| Ketua Divisi | Membuat event dan rapat divisi | Buat \+ kelola event divisi | Lihat ringkasan \+ ajukan reimburse | Buka sesi presensi, ajukan pinjam, verifikasi pengembalian |
| Anggota | Mengikuti rapat dan kegiatan | Lihat \+ daftar | Bayar iuran \+ lihat status iuran sendiri | Pindai QR hadir \+ ajukan pinjam |

## **3\. Modul Event**

Modul ini ada di tab Event (layar Manajemen Event), dengan kartu Agenda Utama Terdekat di Beranda. Kolom Desain menandai apa yang sudah tergambar di Figma. P1 wajib di MVP, P2 versi berikutnya.

| ID | Kebutuhan | Prioritas |
| :---- | :---- | :---- |
| EV-01 | Buat Event: nama, deskripsi, tanggal, lokasi, divisi/kategori, kapasitas, anggaran target | P1 |
| EV-02 | Daftar event dengan tab Mendatang, Berlangsung, Selesai beserta jumlahnya | P1 |
| EV-03 | Pencarian nama event, divisi, atau lokasi, plus filter kategori | P1 |
| EV-04 | Event Prioritas BEM: ditandai (bookmark) dan tampil sebagai kartu besar dengan status pendaftaran | P1 |
| EV-05 | Kapasitas peserta (terisi dari kuota) dan jumlah peserta terdaftar | P1 |
| EV-06 | Realisasi anggaran dibanding target, terhubung ke transaksi di modul Kas | P1 |
| EV-07 | Kelola Kepanitiaan: menunjuk anggota dan peran panitia | P1 |
| EV-08 | Rundown acara per event | P1 |
| EV-09 | Penanda tenggat dokumen: Tenggat Proposal H-3, Revisi LPJ Dekanat | P1 |
| EV-10 | Kesiapan Panitia & Berkas dalam persen, tampil di Beranda | P2 |
| EV-11 | Ringkasan tahunan: total kegiatan terealisasi dan kepuasan peserta | P2 |

## **4\. Modul Kas (Keuangan)**

Modul ini ada di tab Kas (layar Laporan Kas), dengan ringkasan saldo dan tombol Catat Kas, Reimburse, serta Bayar Iuran di Beranda. Mata uang Rupiah (IDR); nominal di desain hanya data contoh.

| ID | Kebutuhan | Prioritas |
| :---- | :---- | :---- |
| KU-01 | Total kas organisasi beserta persentase pertumbuhan bulanan | P1 |
| KU-02 | Saldo per sumber dana (rekening bank dan kas tunai bendahara) dengan waktu pembaruan | P1 |
| KU-03 | Ringkasan bulan berjalan: pemasukan (iuran, sponsorship) dan pengeluaran (operasional, logistik) | P1 |
| KU-04 | Catat Transaksi Baru: tipe, nominal, kategori, metode (rekening/tunai), event terkait, keterangan, foto bukti | P1 |
| KU-05 | Riwayat Transaksi dengan filter Semua, Pemasukan, Pengeluaran, Iuran, dan kategori lain | P1 |
| KU-06 | Iuran Wajib Anggota: nominal per bulan, persen terkumpul, jumlah lunas dan belum bayar | P1 |
| KU-07 | Cek Penunggak dan Reminder WA (membuka WhatsApp dengan pesan tagihan siap kirim) | P1 |
| KU-08 | Bayar Iuran oleh anggota: unggah bukti transfer, lalu diverifikasi bendahara | P1 |
| KU-09 | Reimburse: anggota mengajukan penggantian dana beserta nota, lalu disetujui | P1 |
| KU-10 | Unduh PDF laporan kas per rentang tanggal | P1 |
| KU-11 | Lihat Grafik: tren pemasukan dan pengeluaran | P2 |

**Aturan bisnis.** Hanya Bendahara yang dapat menambah atau mengubah transaksi. Transaksi yang sudah dikunci tidak dapat dihapus, hanya dikoreksi dengan transaksi pembalik agar jejak audit tetap ada.

## **5\. Modul Operasional: Presensi & Inventaris**

Tab Operasional memuat dua sub-tab: Presensi & Absensi serta Inventaris & Logistik. Ringkasan keduanya juga tampil di Beranda (kartu Live Rapat dan kartu Logistik & Aset).

**Presensi & Absensi.**

| ID | Kebutuhan | Prioritas |
| :---- | :---- | :---- |
| PR-01 | Sesi presensi untuk rapat atau kegiatan: nama, jadwal, ruang, status Sedang Berlangsung | P1 |
| PR-02 | Buka QR Presensi (penyelenggara) dan Pindai QR Hadir (anggota) | P1 |
| PR-03 | Tingkat kehadiran dalam persen, bar progres, dan hitungan Hadir, Izin, Alpha | P1 |
| PR-04 | Kartu Live Rapat Hari Ini di Beranda: jumlah hadir dari total anggota dan tombol Buka Scanner Presensi | P1 |
| PR-05 | Riwayat Presensi Terakhir: nama rapat, tanggal, jumlah hadir, persen hadir, status Selesai | P1 |
| PR-06 | Lihat Arsip: seluruh riwayat presensi | P1 |
| PR-07 | Anggota mengajukan izin dengan alasan sebelum rapat | P2 |

**Aturan presensi.** QR hanya berlaku selama sesi berlangsung dan satu anggota hanya bisa memindai satu kali per sesi. Anggota yang tidak memindai dan tidak mengajukan izin otomatis tercatat Alpha saat sesi ditutup.

**Inventaris & Logistik.**

| ID | Kebutuhan | Prioritas |
| :---- | :---- | :---- |
| IN-01 | Daftar aset: nama, model, jumlah unit, kategori, foto | P1 |
| IN-02 | Pinjam Aset: pilih aset dan jumlah unit, peminjam (divisi atau panitia event), tanggal pinjam, batas kembali | P1 |
| IN-03 | Ringkasan di Beranda: jumlah aset sedang dipinjam, daftar aset beserta peminjam dan jumlah unit | P1 |
| IN-04 | Peringatan Tenggat Hari Ini dan pengingat sebelum jam batas pengembalian | P1 |
| IN-05 | Verifikasi pengembalian fisik lewat form (Cek Form), termasuk kondisi saat kembali | P1 |
| IN-06 | Stok otomatis berkurang saat dipinjam dan bertambah saat dikembalikan | P1 |
| IN-07 | Kelola Semua: seluruh peminjaman aktif dan riwayatnya | P1 |
| IN-08 | Kondisi aset (Baik, Rusak ringan, Rusak berat, Hilang) dan riwayat per aset | P2 |
| IN-09 | Pindai barcode/QR aset untuk melihat atau meminjam | P2 |

**Aturan inventaris.** Aset berstatus Rusak berat atau Hilang tidak dapat dipinjam. Satu peminjaman tidak boleh melebihi stok yang tersedia, dan peminjaman dianggap selesai hanya setelah pengembaliannya diverifikasi.

## **6\. Fitur Umum**

Fitur ini dipakai di seluruh modul. Beranda menjadi pusat ringkasannya.

| ID | Kebutuhan | Prioritas |
| :---- | :---- | :---- |
| UM-01 | Registrasi, login, logout, dan lupa kata sandi | P1 |
| UM-02 | Organisasi, periode kepengurusan, divisi (contoh: PSDM, Kominfo, Pengabdian Masyarakat, Minat Bakat), dan manajemen anggota | P1 |
| UM-03 | Beranda: sapaan nama, badge peran dan divisi, kartu saldo kas, rapat live, agenda terdekat, dan logistik | P1 |
| UM-04 | Aksi Cepat: Presensi Rapat, Pinjam Aset, Buat Proposal, Broadcast, plus tautan Semua Fitur | P1 |
| UM-05 | Buat Proposal: mengajukan proposal kegiatan (judul, event terkait, anggaran, berkas) dan melacak status serta tenggatnya | P1 |
| UM-06 | Broadcast: kirim pengumuman ke seluruh anggota, divisi, atau panitia event | P1 |
| UM-07 | Notifikasi: ikon lonceng dengan penanda belum dibaca; push untuk rapat, tenggat, pengembalian aset, dan iuran | P1 |
| UM-08 | Navigasi bawah empat tab: Beranda, Event, Kas, Operasional | P1 |
| UM-09 | Profil pengguna lewat foto di pojok kanan atas | P1 |
| UM-10 | Log aktivitas (siapa mengubah apa) untuk transparansi | P2 |

## **7\. Data Utama & Fitur CRUD**

Setiap data utama aplikasi dapat dibuat, dibaca, diubah, dan dihapus. Data keuangan punya aturan khusus agar jejak audit tetap terjaga.

| Data | Create | Read | Update | Delete |
| :---- | :---- | :---- | :---- | :---- |
| Event | Buat Event | Daftar, detail, pencarian, tab status | Ubah detail, status, kapasitas, tanda prioritas | Batalkan atau hapus event |
| Panitia & peserta event | Tunjuk panitia, daftarkan peserta | Daftar panitia dan peserta | Ubah peran panitia, status pendaftaran | Keluarkan dari kepanitiaan |
| Proposal | Buat Proposal | Daftar, status, tenggat | Revisi berkas, ubah status | Hapus draf proposal |
| Transaksi kas | Catat Transaksi Baru | Riwayat, ringkasan, grafik | Koreksi lewat transaksi pembalik | Hanya draf; transaksi terkunci tidak dihapus |
| Iuran | Buat tagihan periode, catat pembayaran | Status lunas dan penunggak | Verifikasi pembayaran, ubah nominal tagihan | Batalkan tagihan yang salah |
| Reimburse | Ajukan reimburse | Daftar dan status pengajuan | Setujui atau tolak | Hapus pengajuan sebelum diproses |
| Sesi presensi | Buka sesi dan QR | Hitungan hadir live, riwayat | Tutup sesi, ubah jadwal | Hapus sesi yang salah dibuat |
| Catatan kehadiran | Pindai QR Hadir | Rekap per sesi dan per anggota | Koreksi status Hadir, Izin, Alpha | Hapus catatan yang salah |
| Aset | Tambah aset | Daftar dan detail aset | Ubah jumlah unit, kondisi | Hapus aset yang tidak sedang dipinjam |
| Peminjaman | Pinjam Aset | Daftar peminjaman aktif dan tenggat | Verifikasi pengembalian, perpanjang | Batalkan pengajuan sebelum disetujui |
| Anggota & divisi | Tambah anggota lewat kode undangan, buat divisi | Daftar anggota dan divisi | Ubah peran dan divisi | Keluarkan anggota, hapus divisi kosong |
| Broadcast | Kirim Broadcast | Riwayat pengumuman | Perbaiki sebelum dikirim | Hapus dari riwayat |

## **8\. Pendekatan Penyimpanan Data**

Organisir memakai pendekatan **hybrid offline-first: SQLite \+ Supabase (PostgreSQL)**. SQLite menjadi sumber data utama bagi tampilan, sedangkan Supabase menjadi penyimpanan bersama di cloud yang menyinkronkan data antarperangkat.

**Alasan memilih hybrid.**

| Pendekatan | Kelebihan untuk Organisir | Kekurangan untuk Organisir |
| :---- | :---- | :---- |
| SQLite saja | Cepat dan bisa dipakai tanpa internet | Data hanya ada di satu ponsel, sehingga Ketua, Bendahara, dan anggota tidak bisa berbagi data, atau presensi live|
| Supabase saja | Data bersama dan real-time antar pengurus | Beranda perlu memuat ulang tiap dibuka, dan rapat di ruangan bersinyal lemah bisa gagal mencatat presensi atau transaksi |
| Hybrid (dipilih) | Data dibagi antar pengurus, tetap bisa dipakai saat sinyal lemah, tampilan langsung muncul dari data lokal | Lebih kompleks: butuh logika sinkronisasi dan penanganan konflik |

Alasan utamanya ada tiga. Pertama, data event, kas, dan aset dipakai banyak pengurus sekaligus, sehingga perlu cloud bersama. Kedua, rapat, presensi, dan peminjaman terjadi di ruangan dengan sinyal yang tidak stabil. Ketiga, saldo kas dan agenda harus bisa dilihat cepat di Beranda tanpa menunggu jaringan.

**Cara kerja.**

1\.      Layar hanya membaca dan menulis data lewat repository ke SQLite.

2\.      Setiap perubahan lokal diberi waktu ubah dan status sinkron: Menunggu, Tersinkron, atau Gagal.

3\.      Layanan sinkronisasi mengirim perubahan berstatus Menunggu ke Supabase saat online, lalu mengunduh perubahan terbaru dari Supabase ke SQLite.

4\.      Penghapusan memakai penanda hapus (soft delete) agar ikut tersinkron ke perangkat lain.

 

**Strategi konflik per jenis data.**

| Data | Strategi | Alasan |
| :---- | :---- | :---- |
| Event, aset, anggota, divisi | Perubahan terbaru menang (berdasarkan waktu ubah) | Jarang diedit bersamaan |
| Transaksi kas dan pembayaran iuran | Hanya tambah (append-only); koreksi lewat transaksi pembalik | Tidak ada konflik edit dan jejak audit terjaga |
| Catatan presensi | ID tetap per sesi dan anggota, sehingga pindai ganda hanya tercatat sekali | Aman dikirim ulang |
| Peminjaman aset | Stok diperiksa ulang saat sinkron; bila melebihi, status menjadi Perlu ditinjau | Dua pengurus bisa meminjam unit terakhir saat sama-sama offline |

**Konsekuensi terhadap pengalaman pengguna.**

| Situasi | Yang dialami pengguna | Rancangan antarmuka |
| :---- | :---- | :---- |
| Membuka aplikasi | Beranda, saldo, dan daftar event langsung tampil dari data lokal tanpa loading panjang | Keterangan Diperbarui x menit yang lalu (sudah ada di kartu saldo) |
| Pertama kali login | Wajib online untuk mengunduh data organisasi; belum bisa offline | Layar loading dan pesan jelas bila belum ada koneksi |
| Data belum ada | Daftar event, transaksi, atau aset kosong | Tampilan kosong dengan ajakan menambah data |
| Sinyal hilang di ruang rapat | Presensi, transaksi, dan peminjaman tetap bisa dicatat | Banner Anda sedang offline dan ikon Menunggu sinkronisasi pada data yang belum terkirim |
| Presensi saat offline | Hitungan hadir live di ponsel penyelenggara baru bertambah setelah ponsel anggota tersinkron | Catatan kecil bahwa hitungan dapat bertambah setelah sinkronisasi |
| Kembali online | Data terkirim otomatis tanpa perlu diulang | Indikator Menyinkronkan lalu Tersinkron; tombol Coba lagi bila gagal |
| Unggah foto bukti (nota, bukti iuran) | Foto antre sampai online dan unggahan lebih lambat dari teks | Progres unggah per foto dan status antrean |
| Dua pengurus mengubah data yang sama | Perubahan yang lebih lama bisa tertimpa | Label Perlu ditinjau untuk peminjaman dan riwayat di log aktivitas |

Data lokal memakan ruang penyimpanan ponsel dan dihapus saat pengguna logout.

## **9\. Kebutuhan Non-Fungsional, Tech Stack & Struktur Data**

**Kebutuhan non-fungsional.**

•       Kinerja: Beranda tampil dalam 3 detik dari data lokal; pemindaian QR presensi tercatat dalam 2 detik.

•       Offline-first: fitur inti (presensi, catat transaksi, pinjam aset, lihat data terakhir) tetap berjalan tanpa internet.

•       Keamanan: autentikasi dikelola Supabase Auth, akses data dibatasi per peran, divisi, dan organisasi lewat kebijakan Row Level Security (RLS) di Supabase.

•       Kompatibilitas: Android 8.0 ke atas; iOS menyusul bila diperlukan.

•       Tampilan: mengikuti desain Figma (mode terang, lebar 390 px), warna biru royal dengan aksen kuning, memakai Material Design 3\.

•       Kemudahan kode: struktur folder sederhana dan mudah dipahami untuk konteks akademik.

**Tech stack.** Dipilih agar sejalan dengan materi perkuliahan.

| Lapisan | Pilihan | Alasan |
| :---- | :---- | :---- |
| UI & tema | Flutter (Dart), Material Design 3, tema warna, tipografi, dan font kustom lewat pubspec.yaml | Komponen konsisten di semua halaman |
| Arsitektur | Folder-by-feature dan pola repository | Layar tidak tahu data berasal dari SQLite atau Supabase |
| Navigasi | go\_router | Alur antar halaman dan navigasi bawah 4 tab |
| State management | Riverpod (atau Provider) | Status data dan status sinkronisasi dibagi ke seluruh layar |
| Database lokal | SQLite (sqflite) | Sumber data utama tampilan, bekerja offline |
| Database cloud | Supabase PostgreSQL, Supabase Auth, dan Supabase Storage | Data bersama, login, dan foto bukti |
| Deteksi koneksi | connectivity\_plus | Memicu sinkronisasi dan banner offline |
| QR presensi | qr\_flutter (membuat QR) dan mobile\_scanner (memindai) | Buka QR Presensi dan Pindai QR Hadir |
| Reminder iuran | url\_launcher (membuka WhatsApp) | Reminder WA tanpa API berbayar |
| Grafik & laporan | fl\_chart dan paket pdf | Lihat Grafik dan Unduh PDF |

 

**Struktur folder (folder-by-feature).**

lib/  
   core/      	\# tema, router, database SQLite, layanan sinkronisasi  
   features/  
 	auth/    	\# login, profil  
 	beranda/ 	\# ringkasan  
 	event/   	\# model, repository, provider, layar  
 	kas/  
 	presensi/  
 	inventaris/  
 	proposal/  
**Struktur data.** Setiap tabel Supabase PostgreSQL dipetakan ke tabel SQLite bernama sama, ditambah kolom sync\_status, updated\_at, dan is\_deleted.

| Tabel Supabase / SQLite | Isi pokok | Relasi |
| :---- | :---- | :---- |
| users | nama, email, foto | satu pengguna bisa di banyak organisasi |
| organizations | nama, periode kepengurusan, kode undangan | punya banyak divisi dan anggota |
| divisions | nama divisi | milik satu organisasi |
| members | user, organisasi, divisi, peran | penghubung users, organizations, divisions |
| events | nama, kategori/divisi, tanggal, lokasi, kapasitas, status, anggaran target, prioritas | milik satu organisasi |
| event\_participants | event, anggota, peran panitia, status pendaftaran | penghubung events dan members |
| proposals | jenis (proposal/LPJ), judul, event, anggaran, berkas, status, tenggat | milik satu event |
| attendance\_sessions | nama rapat/kegiatan, jadwal, ruang, kode QR, status | milik satu organisasi |
| attendance\_records | sesi, anggota, status (Hadir/Izin/Alpha), waktu | penghubung sesi dan anggota |
| accounts | nama sumber dana (bank/tunai), saldo | milik satu organisasi |
| transactions | tipe, nominal, kategori, metode, bukti, event (opsional) | milik satu account |
| dues | periode, nominal per anggota; pembayaran per anggota dengan status dan bukti | milik satu organisasi |
| reimbursements | pemohon, nominal, nota, status | membuat transaksi saat disetujui |
| items | nama, model, jumlah unit, kategori, kondisi | milik satu organisasi |
| loans | aset, peminjam (divisi atau event), jumlah unit, tgl pinjam, batas kembali, status verifikasi | penghubung items dan divisions/events |
| broadcasts | pengirim, target, isi, waktu | milik satu organisasi |

##  

