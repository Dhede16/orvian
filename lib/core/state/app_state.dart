import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../database/local_database.dart';
import '../models/app_models.dart';
import '../services/auth_service.dart';
import '../services/rbac_service.dart';
import '../services/sync_service.dart';

class AppState extends ChangeNotifier {
  static final AppState _instance = AppState._internal();
  factory AppState() => _instance;
  AppState._internal();

  final LocalDatabase _db = LocalDatabase();
  final SyncService _syncService = SyncService();

  bool _initialized = false;
  bool isSyncing = false;
  int pendingSyncCount = 0;

  // Current User & Organization
  UserProfile currentUser = const UserProfile(
    id: 'demo-ketua',
    name: 'Dhede Febrian P.',
    nim: '256151011',
    email: '256151011@student.ac.id',
    phone: '081234567890',
    role: 'Ketua Pelaksana LDKM',
    division: 'Divisi PSDM',
    photoUrl: '',
    accessLevel: 'Admin / Ketua BEM (Akses Penuh Event & Operasional)',
  );

  String currentOrgId = 'org-bemft-2025';
  String currentOrg = 'BEM FT 2025';
  String currentPeriod = '2025/2026';
  String currentInviteCode = 'BEMFT25';
  bool isOnline = true;
  String lastSync = '2 menit yang lalu';
  String syncStatusLabel = 'Tersinkron Penuh';
  bool notifRapatEnabled = true;
  bool notifKasEnabled = true;

  List<OrganizationInfo> organizations = [
    const OrganizationInfo(
      id: 'org-bemft-2025',
      name: 'BEM FT 2025',
      period: '2025/2026',
      inviteCode: 'BEMFT25',
    ),
    const OrganizationInfo(
      id: 'org-hmti-2025',
      name: 'HMTI FT 2025',
      period: '2025/2026',
      inviteCode: 'HMTIFT25',
    ),
  ];

  List<DivisionInfo> divisions = [
    const DivisionInfo(id: 'div-psdm', orgId: 'org-bemft-2025', name: 'Divisi PSDM', code: 'psdm'),
    const DivisionInfo(id: 'div-kominfo', orgId: 'org-bemft-2025', name: 'Divisi Kominfo', code: 'kominfo'),
    const DivisionInfo(id: 'div-pengmas', orgId: 'org-bemft-2025', name: 'Divisi Pengabdian Masyarakat', code: 'pengmas'),
    const DivisionInfo(id: 'div-minat', orgId: 'org-bemft-2025', name: 'Divisi Minat Bakat', code: 'minat'),
    const DivisionInfo(id: 'div-keuangan', orgId: 'org-bemft-2025', name: 'Biro Keuangan BEM', code: 'keuangan'),
  ];

  List<OrgMember> members = [
    const OrgMember(
      id: 'mem-1',
      name: 'Dhede Febrian P.',
      nim: '256151011',
      email: '256151011@student.ac.id',
      phone: '081234567890',
      division: 'Divisi PSDM',
      role: 'Admin / Ketua BEM',
    ),
    const OrgMember(
      id: 'mem-2',
      name: 'Affan Maulana',
      nim: '256151002',
      email: '256151002@student.ac.id',
      phone: '081234567891',
      division: 'Biro Keuangan BEM',
      role: 'Bendahara',
    ),
    const OrgMember(
      id: 'mem-3',
      name: 'Ahmad Jaiz',
      nim: '256151026',
      email: '256151026@student.ac.id',
      phone: '081234567892',
      division: 'Divisi Kominfo',
      role: 'Ketua Divisi',
    ),
    const OrgMember(
      id: 'mem-4',
      name: 'Fasha Luthfi Wimar',
      nim: '256151028',
      email: '256151028@student.ac.id',
      phone: '081234567893',
      division: 'Divisi PSDM',
      role: 'Anggota',
    ),
    const OrgMember(
      id: 'mem-5',
      name: 'Rizky Ramadhan',
      nim: '256151030',
      email: '256151030@student.ac.id',
      phone: '081234567894',
      division: 'Divisi Minat Bakat',
      role: 'Anggota',
    ),
    const OrgMember(
      id: 'mem-6',
      name: 'Nabila Putri',
      nim: '256151031',
      email: '256151031@student.ac.id',
      phone: '081234567895',
      division: 'Divisi Kominfo',
      role: 'Anggota',
    ),
  ];

  // Kas Summary
  int totalKas = 14850000;
  int mandiriBalance = 12300000;
  int cashBalance = 2550000;
  int monthlyIncome = 6200000;
  int monthlyExpense = 2150000;
  int duesMonthlyAmount = 25000;
  String duesPeriod = 'November 2025';

  // Transactions
  List<TransactionItem> transactions = [
    const TransactionItem(
      id: 'TX-01',
      title: 'Penerimaan Dana Sponsor',
      type: 'in',
      amount: 4000000,
      category: 'Event LDKM',
      date: '12 Nov',
      account: 'Bank Mandiri',
      eventName: 'Latihan Dasar Kepemimpinan (LDKM) 2025',
    ),
    const TransactionItem(
      id: 'TX-02',
      title: 'Pembelian Banner & Spanduk',
      type: 'out',
      amount: 350000,
      category: 'Perlengkapan',
      date: '11 Nov',
      account: 'Kas Tunai',
      eventName: 'Latihan Dasar Kepemimpinan (LDKM) 2025',
    ),
    const TransactionItem(
      id: 'TX-03',
      title: 'Iuran Kas 5 Anggota Humas',
      type: 'dues',
      amount: 125000,
      category: 'Kas Rutin',
      date: '10 Nov',
      account: 'Kas Tunai',
    ),
    const TransactionItem(
      id: 'TX-04',
      title: 'Reimburse Konsumsi Rapat',
      type: 'out',
      amount: 420000,
      category: 'Konsumsi',
      date: '08 Nov',
      account: 'Bank Mandiri',
    ),
  ];

  // Reimbursements
  List<ReimbursementItem> reimbursements = [
    const ReimbursementItem(
      id: 'RMB-01',
      requesterName: 'Ahmad Jaiz',
      title: 'Cetak Sertifikat & ID Card Panitia LDKM',
      amount: 325000,
      account: 'Bank Mandiri',
      eventName: 'Latihan Dasar Kepemimpinan (LDKM) 2025',
      status: 'Menunggu',
    ),
    const ReimbursementItem(
      id: 'RMB-02',
      requesterName: 'Fasha Luthfi Wimar',
      title: 'Konsumsi Rapat Pleno PSDM',
      amount: 180000,
      account: 'Kas Tunai',
      status: 'Disetujui',
      approvedBy: 'Dhede Febrian P.',
    ),
  ];

  // Events
  List<EventItem> events = [
    const EventItem(
      id: 'EV-LDKM',
      title: 'Latihan Dasar Kepemimpinan (LDKM) 2025',
      description: 'Kaderisasi kepemimpinan dan manajemen organisasi mahasiswa baru Fakultas Teknik.',
      category: 'Divisi PSDM',
      dateText: '22 – 24 Nov 2025',
      location: 'Villa Bukit Pinus, Cigombong, Bogor',
      capacity: 100,
      registered: 84,
      budgetTarget: 18500000,
      budgetRealized: 12000000,
      isPriority: true,
      status: 'Mendatang',
      readinessPercent: 78,
      reminderTag: 'Tenggat Proposal Dekanat H-3',
      revisionTag: 'Revisi LPJ Dekanat',
      satisfactionScore: 4.8,
    ),
    const EventItem(
      id: 'EV-UIUX',
      title: 'Workshop UI/UX Design & Career Talk',
      description: 'Pelatihan desain produk digital dan persiapan karier industri teknologi.',
      category: 'Divisi Kominfo',
      dateText: '28 Nov 2025',
      location: 'Ruang Seminar Gd. B Lt. 2',
      capacity: 120,
      registered: 120,
      budgetTarget: 3500000,
      budgetRealized: 3500000,
      isPriority: false,
      status: 'Mendatang',
      readinessPercent: 90,
      satisfactionScore: 4.9,
    ),
    const EventItem(
      id: 'EV-BAKSOS',
      title: 'Bakti Sosial & Desa Binaan',
      description: 'Pengabdian masyarakat dan penyuluhan teknologi tepat guna.',
      category: 'Divisi Pengabdian Masyarakat',
      dateText: '05 Des 2025',
      location: 'Desa Sukamulya',
      capacity: 80,
      registered: 65,
      budgetTarget: 8000000,
      budgetRealized: 4500000,
      isPriority: false,
      status: 'Mendatang',
      readinessPercent: 60,
      reminderTag: 'Tenggat Proposal H-3',
      revisionTag: 'Revisi LPJ Dekanat',
      satisfactionScore: 4.6,
    ),
    const EventItem(
      id: 'EV-FUTSAL',
      title: 'Turnamen Futsal Antar Angkatan',
      description: 'Kompetisi olahraga mempererat solidaritas antar angkatan FT.',
      category: 'Divisi Minat Bakat',
      dateText: '10 Des 2025',
      location: 'GOR Pajajaran',
      capacity: 16,
      registered: 16,
      budgetTarget: 5000000,
      budgetRealized: 2500000,
      isPriority: false,
      status: 'Mendatang',
      readinessPercent: 85,
      satisfactionScore: 4.7,
    ),
    const EventItem(
      id: 'EV-RAKER',
      title: 'Rapat Kerja Divisi Kominfo',
      description: 'Penyusunan kalender publikasi dan media partner semester genap.',
      category: 'Divisi Kominfo',
      dateText: '15 Nov 2025',
      location: 'Ruang Rapat BEM FT',
      capacity: 30,
      registered: 28,
      budgetTarget: 1500000,
      budgetRealized: 900000,
      isPriority: false,
      status: 'Berlangsung',
      readinessPercent: 70,
      satisfactionScore: 4.5,
    ),
    const EventItem(
      id: 'EV-OPREC',
      title: 'Open Recruitment Anggota Baru 2025',
      description: 'Seleksi dan wawancara calon pengurus BEM FT periode 2025/2026.',
      category: 'Divisi PSDM',
      dateText: '20 Okt 2025',
      location: 'Gedung B Lt. 1',
      capacity: 150,
      registered: 150,
      budgetTarget: 2000000,
      budgetRealized: 1900000,
      isPriority: false,
      status: 'Selesai',
      readinessPercent: 100,
      satisfactionScore: 4.9,
    ),
    const EventItem(
      id: 'EV-SEMINAR',
      title: 'Seminar Nasional Teknologi Terapan',
      description: 'Seminar nasional inovasi rekayasa berkelanjutan bersama praktisi.',
      category: 'Divisi Kominfo',
      dateText: '05 Okt 2025',
      location: 'Auditorium Gd. A Lt. 3',
      capacity: 200,
      registered: 186,
      budgetTarget: 6500000,
      budgetRealized: 6300000,
      isPriority: false,
      status: 'Selesai',
      readinessPercent: 100,
      satisfactionScore: 4.8,
    ),
  ];

  List<EventParticipant> eventParticipants = [
    const EventParticipant(
      id: 'EP-1',
      eventId: 'EV-LDKM',
      memberName: 'Dhede Febrian P.',
      committeeRole: 'Ketua Pelaksana',
      registrationStatus: 'Panitia',
    ),
    const EventParticipant(
      id: 'EP-2',
      eventId: 'EV-LDKM',
      memberName: 'Fasha Luthfi Wimar',
      committeeRole: 'Sekretaris Pelaksana',
      registrationStatus: 'Panitia',
    ),
    const EventParticipant(
      id: 'EP-3',
      eventId: 'EV-LDKM',
      memberName: 'Affan Maulana',
      committeeRole: 'Bendahara Panitia',
      registrationStatus: 'Panitia',
    ),
    const EventParticipant(
      id: 'EP-4',
      eventId: 'EV-LDKM',
      memberName: 'Ahmad Jaiz',
      committeeRole: 'Koordinator Logistik & Acara',
      registrationStatus: 'Panitia',
    ),
  ];

  List<EventRundownItem> eventRundowns = [
    const EventRundownItem(
      id: 'RD-1',
      eventId: 'EV-LDKM',
      timeSlot: '07:00 – 08:30 WIB',
      activity: 'Registrasi & Keberangkatan Peserta ke Villa Bukit Pinus',
      pic: 'Divisi Acara & Kesekretariatan',
    ),
    const EventRundownItem(
      id: 'RD-2',
      eventId: 'EV-LDKM',
      timeSlot: '09:30 – 11:30 WIB',
      activity: 'Pembukaan & Materi Kepemimpinan Mahasiswa FT',
      pic: 'Ketua Pelaksana & Dekanat',
    ),
    const EventRundownItem(
      id: 'RD-3',
      eventId: 'EV-LDKM',
      timeSlot: '13:00 – 16:00 WIB',
      activity: 'Focus Group Discussion & Simulasi Manajemen Konflik',
      pic: 'Tim Fasilitator PSDM',
    ),
  ];

  // Proposals & LPJ
  List<ProposalItem> proposals = [
    const ProposalItem(
      id: 'PROP-LDKM-25',
      eventId: 'EV-LDKM',
      docType: 'Proposal',
      title: 'Proposal Kegiatan Latihan Dasar Kepemimpinan Mahasiswa (LDKM) 2025',
      budget: 18500000,
      stage: 3,
      status: 'Pengesahan Dekanat',
      deadline: '15 Nov 2025',
      picName: 'Dhede Febrian P.',
      fileUrl: 'proposal_ldkm_2025_v2.pdf',
      notes: 'Menunggu tanda tangan Wakil Dekan III untuk pencairan termin 1.',
    ),
    const ProposalItem(
      id: 'LPJ-OPREC-25',
      eventId: 'EV-OPREC',
      docType: 'LPJ',
      title: 'LPJ Open Recruitment Anggota Baru 2025',
      budget: 1900000,
      stage: 4,
      status: 'Selesai / Disahkan',
      deadline: '28 Okt 2025',
      picName: 'Fasha Luthfi Wimar',
      fileUrl: 'lpj_oprec_2025_final.pdf',
    ),
  ];

  // Inventory
  List<InventoryItem> inventory = [
    const InventoryItem(
      code: 'IN-01',
      name: 'Proyektor Epson EB-X400',
      category: 'Elektronik',
      totalUnits: 3,
      availableUnits: 1,
      borrowedUnits: 2,
      condition: 'Baik',
      borrower: 'Biro Kominfo',
      deadline: 'Hari ini, 17:00 WIB',
      location: 'Gudang BEM FT Rak A-1',
    ),
    const InventoryItem(
      code: 'IN-02',
      name: 'Mic Wireless Shure SVX288 (2 Unit)',
      category: 'Sound System',
      totalUnits: 4,
      availableUnits: 2,
      borrowedUnits: 2,
      condition: 'Baik',
      borrower: 'Divisi Seni & Budaya',
      deadline: 'Besok, 12:00 WIB',
      location: 'Gudang BEM FT Rak S-2',
    ),
    const InventoryItem(
      code: 'IN-03',
      name: 'Walkie Talkie HT Baofeng (4 Unit)',
      category: 'Komunikasi',
      totalUnits: 8,
      availableUnits: 4,
      borrowedUnits: 4,
      condition: 'Baik',
      borrower: 'Panitia MUBES 2025',
      deadline: '15 Nov 2025',
      location: 'Gudang BEM FT Rak K-1',
    ),
    const InventoryItem(
      code: 'IN-04',
      name: 'Speaker Portable Baretone 15"',
      category: 'Sound System',
      totalUnits: 2,
      availableUnits: 2,
      borrowedUnits: 0,
      condition: 'Baik 100%',
      location: 'Gudang BEM FT Rak B-2',
    ),
    const InventoryItem(
      code: 'IN-05',
      name: 'Kabel Roll 25 Meter Heavy Duty',
      category: 'Kelistrikan',
      totalUnits: 5,
      availableUnits: 5,
      borrowedUnits: 0,
      condition: 'Baik 100%',
      location: 'Gudang BEM FT Rak L-3',
    ),
    const InventoryItem(
      code: 'IN-06',
      name: 'Kamera Mirrorless Sony A6400',
      category: 'Dokumentasi',
      totalUnits: 2,
      availableUnits: 0,
      borrowedUnits: 0,
      condition: 'Rusak berat (Autofocus Lens Kit Macet)',
      location: 'Perbaikan Teknisi',
      isLocked: true,
    ),
  ];

  List<LoanRecord> loanRecords = [
    const LoanRecord(
      id: 'LN-01',
      itemCode: 'IN-01',
      itemName: 'Proyektor Epson EB-X400',
      borrowerName: 'Ahmad Jaiz',
      division: 'Biro Kominfo',
      eventName: 'Rapat Kerja Divisi Kominfo',
      units: 2,
      borrowDate: '12 Nov 2025',
      deadline: 'Hari ini, 17:00 WIB',
      status: 'Dipinjam',
    ),
    const LoanRecord(
      id: 'LN-02',
      itemCode: 'IN-02',
      itemName: 'Mic Wireless Shure SVX288 (2 Unit)',
      borrowerName: 'Rizky Ramadhan',
      division: 'Divisi Seni & Budaya',
      units: 2,
      borrowDate: '12 Nov 2025',
      deadline: 'Besok, 12:00 WIB',
      status: 'Dipinjam',
    ),
    const LoanRecord(
      id: 'LN-03',
      itemCode: 'IN-03',
      itemName: 'Walkie Talkie HT Baofeng (4 Unit)',
      borrowerName: 'Panitia MUBES 2025',
      division: 'Divisi PSDM',
      units: 4,
      borrowDate: '11 Nov 2025',
      deadline: '15 Nov 2025',
      status: 'Dipinjam',
    ),
  ];

  // Presensi live & Sessions
  List<AttendanceSession> attendanceSessions = [
    const AttendanceSession(
      id: 'SES-PLENO-01',
      title: 'Rapat Pleno Koordinasi LDKM & Kas Bulanan',
      scheduleText: 'Hari ini, 14:00 – 16:00 WIB',
      room: 'Ruang Rapat BEM FT & Google Meet',
      qrToken: 'ORVIAN-PLENO-2025-11',
      status: 'Sedang Berlangsung',
      totalMembers: 50,
    ),
    const AttendanceSession(
      id: 'SES-EVAL-00',
      title: 'Rapat Evaluasi Proker Tengah Periode',
      scheduleText: '09 Nov 2025 • 19:00 WIB',
      room: 'Ruang Rapat 2',
      qrToken: 'ORVIAN-EVAL-2025-11',
      status: 'Selesai',
      totalMembers: 50,
    ),
    const AttendanceSession(
      id: 'SES-RAKER-00',
      title: 'Raker Awal Kabinet BEM FT',
      scheduleText: '02 Nov 2025 • 13:00 WIB',
      room: 'Auditorium Gd. A',
      qrToken: 'ORVIAN-RAKER-2025-11',
      status: 'Selesai',
      totalMembers: 50,
    ),
  ];

  int attendancePresent = 42;
  int attendancePermit = 5;
  int attendanceAlpha = 3;
  int attendanceTotal = 50;

  List<AttendanceRecord> attendanceRecords = [
    const AttendanceRecord(
      sessionId: 'SES-PLENO-01',
      memberName: 'Ahmad Naufal',
      division: 'Divisi Kastrat',
      time: '14:28 WIB',
      status: 'Hadir',
    ),
    const AttendanceRecord(
      sessionId: 'SES-PLENO-01',
      memberName: 'Siti Rahmadani',
      division: 'Divisi Medkraf',
      time: '14:27 WIB',
      status: 'Hadir',
    ),
    const AttendanceRecord(
      sessionId: 'SES-PLENO-01',
      memberName: 'Fikri Pratama',
      division: 'Divisi PSDM',
      time: '14:20 WIB',
      status: 'Hadir',
    ),
  ];

  // Dues / Iuran
  List<MemberDues> duesList = [
    const MemberDues(
      id: 'dues-rizky',
      name: 'Rizky Ramadhan',
      division: 'Divisi Minat & Bakat',
      phone: '081234567894',
      unpaidMonths: 2,
      amount: 50000,
      status: 'Menunggak',
    ),
    const MemberDues(
      id: 'dues-nabila',
      name: 'Nabila Putri',
      division: 'Divisi Kominfo',
      phone: '081234567895',
      unpaidMonths: 1,
      amount: 25000,
      status: 'Verifikasi Struk',
      proofFilename: 'struk_bca_nabila_nov.jpg',
    ),
    const MemberDues(
      id: 'dues-dimas',
      name: 'Dimas Satria',
      division: 'Divisi PSDM',
      phone: '081234567896',
      unpaidMonths: 1,
      amount: 25000,
      status: 'Menunggak',
    ),
    const MemberDues(
      id: 'dues-siti',
      name: 'Siti Rahma',
      division: 'Divisi Pengabdian Masyarakat',
      phone: '081234567897',
      unpaidMonths: 0,
      amount: 25000,
      status: 'Lunas',
    ),
  ];

  // Broadcasts & Activity Logs & Notifications
  List<BroadcastItem> broadcasts = [
    const BroadcastItem(
      id: 'BC-01',
      title: 'Pengingat Rundown & Gladi Bersih LDKM 2025',
      content: 'Gladi kotor dan finalisasi perlengkapan logistik dilaksanakan Jumat pukul 16.00 WIB.',
      target: "Panitia LDKM '25",
      priority: 'Urgent',
      senderName: 'Dhede Febrian P.',
      sentAtText: 'Hari ini, 09:15 WIB',
      pushEnabled: true,
      waEnabled: true,
    ),
  ];

  List<ActivityLogItem> activityLogs = [
    const ActivityLogItem(
      id: 'LOG-01',
      actorName: 'Dhede Febrian P.',
      actorRole: 'Admin / Ketua BEM',
      action: 'Menyetujui draf proposal LDKM 2025',
      detail: 'Tahap 3 Pengesahan Dekanat • #PROP-LDKM-25',
      timeText: 'Hari ini, 08:30 WIB',
    ),
    const ActivityLogItem(
      id: 'LOG-02',
      actorName: 'Affan Maulana',
      actorRole: 'Bendahara',
      action: 'Mencatat penerimaan dana sponsor',
      detail: 'Rp 4.000.000 ke Bank Mandiri • #TX-01',
      timeText: 'Kemarin, 19:15 WIB',
    ),
  ];

  List<AppNotificationItem> notifications = [
    const AppNotificationItem(
      id: 'NOTIF-01',
      title: 'Sesi Rapat Pleno Sedang Berlangsung',
      body: 'Segera pindai QR presensi di Ruang Rapat BEM FT.',
      category: 'rapat',
      timeText: '5 menit lalu',
    ),
    const AppNotificationItem(
      id: 'NOTIF-02',
      title: 'Tenggat Pengembalian Proyektor Hari Ini',
      body: 'Proyektor Epson EB-X400 wajib dikembalikan sebelum 17:00 WIB.',
      category: 'aset',
      timeText: '1 jam lalu',
    ),
    const AppNotificationItem(
      id: 'NOTIF-03',
      title: 'Tenggat Proposal Dekanat H-3',
      body: 'Proposal LDKM 2025 menunggu pengesahan Wakil Dekan III.',
      category: 'tenggat',
      timeText: '3 jam lalu',
    ),
  ];

  int get unreadNotificationCount => notifications.where((n) => !n.isRead).length;

  AttendanceSession get activeAttendanceSession => attendanceSessions.firstWhere(
        (s) => s.status == 'Sedang Berlangsung',
        orElse: () => attendanceSessions.first,
      );

  List<AttendanceSession> get archivedAttendanceSessions =>
      attendanceSessions.where((s) => s.status == 'Selesai').toList();

  double get attendancePercent =>
      attendanceTotal == 0 ? 0 : attendancePresent / attendanceTotal;

  /// Initialize SQLite persistence & connectivity watcher cleanly.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    await _db.init();
    if (_db.isAvailable) {
      await _hydrateOrSeedLocalDb();
      pendingSyncCount = await _db.countPendingAll();
    }

    isOnline = await _syncService.checkOnline();
    _syncService.startListening(
      onConnectivityChanged: (online) {
        isOnline = online;
        syncStatusLabel = online ? 'Online • Siap Sinkron' : 'Mode Offline (SQLite)';
        notifyListeners();
      },
      onSyncCompleted: () async {
        await _reloadFromDb();
      },
    );
    notifyListeners();
  }

  Future<void> _hydrateOrSeedLocalDb() async {
    final savedUser = await _db.getMeta('current_user');
    if (savedUser != null && savedUser.isNotEmpty) {
      currentUser = UserProfile.fromMap(jsonDecode(savedUser) as Map<String, dynamic>);
    } else {
      await _db.setMeta('current_user', jsonEncode(currentUser.toMap()));
    }

    final savedSync = await _db.getMeta('last_sync');
    if (savedSync != null && savedSync.isNotEmpty) lastSync = savedSync;

    final existingEvents = await _db.getActiveRows('events');
    if (existingEvents.isEmpty) {
      await _seedLocalDatabase();
    } else {
      await _reloadFromDb();
    }
  }

  Future<void> _seedLocalDatabase() async {
    await _db.upsertBatch('organizations', organizations.map((e) => e.toMap()).toList(),
        idSelector: (m) => m['id'].toString());
    await _db.upsertBatch('divisions', divisions.map((e) => e.toMap()).toList(),
        idSelector: (m) => m['id'].toString());
    await _db.upsertBatch('members', members.map((e) => e.toMap()).toList(),
        idSelector: (m) => m['id'].toString());
    await _db.upsertBatch('events', events.map((e) => e.toMap()).toList(),
        idSelector: (m) => m['id'].toString());
    await _db.upsertBatch('event_participants', eventParticipants.map((e) => e.toMap()).toList(),
        idSelector: (m) => m['id'].toString());
    await _db.upsertBatch('event_rundowns', eventRundowns.map((e) => e.toMap()).toList(),
        idSelector: (m) => m['id'].toString());
    await _db.upsertBatch('proposals', proposals.map((e) => e.toMap()).toList(),
        idSelector: (m) => m['id'].toString());
    await _db.upsertBatch('attendance_sessions', attendanceSessions.map((e) => e.toMap()).toList(),
        idSelector: (m) => m['id'].toString());
    await _db.upsertBatch('attendance_records', attendanceRecords.map((e) => e.toMap()).toList(),
        idSelector: (m) => m['id'].toString());
    await _db.upsertBatch('transactions', transactions.map((e) => e.toMap()).toList(),
        idSelector: (m) => m['id'].toString());
    await _db.upsertBatch('dues_payments', duesList.map((e) => e.toMap()).toList(),
        idSelector: (m) => m['id'].toString());
    await _db.upsertBatch('reimbursements', reimbursements.map((e) => e.toMap()).toList(),
        idSelector: (m) => m['id'].toString());
    await _db.upsertBatch('items', inventory.map((e) => e.toMap()).toList(),
        idSelector: (m) => m['code'].toString());
    await _db.upsertBatch('loans', loanRecords.map((e) => e.toMap()).toList(),
        idSelector: (m) => m['id'].toString());
    await _db.upsertBatch('broadcasts', broadcasts.map((e) => e.toMap()).toList(),
        idSelector: (m) => m['id'].toString());
    await _db.upsertBatch('activity_logs', activityLogs.map((e) => e.toMap()).toList(),
        idSelector: (m) => m['id'].toString());
  }

  Future<void> _reloadFromDb() async {
    if (!_db.isAvailable) return;
    final evRows = await _db.getActiveRows('events');
    if (evRows.isNotEmpty) events = evRows.map(EventItem.fromMap).toList();
    final txRows = await _db.getActiveRows('transactions');
    if (txRows.isNotEmpty) {
      transactions = txRows.map(TransactionItem.fromMap).toList();
      _recalculateKasTotals();
    }
    final invRows = await _db.getActiveRows('items');
    if (invRows.isNotEmpty) inventory = invRows.map(InventoryItem.fromMap).toList();
    final loanRows = await _db.getActiveRows('loans');
    if (loanRows.isNotEmpty) loanRecords = loanRows.map(LoanRecord.fromMap).toList();
    final duesRows = await _db.getActiveRows('dues_payments');
    if (duesRows.isNotEmpty) duesList = duesRows.map(MemberDues.fromMap).toList();
    final rmbRows = await _db.getActiveRows('reimbursements');
    if (rmbRows.isNotEmpty) reimbursements = rmbRows.map(ReimbursementItem.fromMap).toList();
    final propRows = await _db.getActiveRows('proposals');
    if (propRows.isNotEmpty) proposals = propRows.map(ProposalItem.fromMap).toList();
    final sesRows = await _db.getActiveRows('attendance_sessions');
    if (sesRows.isNotEmpty) attendanceSessions = sesRows.map(AttendanceSession.fromMap).toList();
    final attRows = await _db.getActiveRows('attendance_records');
    if (attRows.isNotEmpty) attendanceRecords = attRows.map(AttendanceRecord.fromMap).toList();
    final bcRows = await _db.getActiveRows('broadcasts');
    if (bcRows.isNotEmpty) broadcasts = bcRows.map(BroadcastItem.fromMap).toList();
    final memRows = await _db.getActiveRows('members');
    if (memRows.isNotEmpty) members = memRows.map(OrgMember.fromMap).toList();
    final divRows = await _db.getActiveRows('divisions');
    if (divRows.isNotEmpty) divisions = divRows.map(DivisionInfo.fromMap).toList();
    final logRows = await _db.getActiveRows('activity_logs');
    if (logRows.isNotEmpty) activityLogs = logRows.map(ActivityLogItem.fromMap).toList();

    pendingSyncCount = await _db.countPendingAll();
    notifyListeners();
  }

  void _recalculateKasTotals() {
    // Base opening balance + net of recorded transactions beyond initial seed
    if (transactions.length <= 4) return;
    int mandiri = 8720000;
    int cash = 2775000;
    int income = 2075000;
    int expense = 1380000;
    for (final tx in transactions) {
      final isCredit = tx.type == 'in' || tx.type == 'dues';
      if (isCredit) {
        income += tx.amount;
        if (tx.account.contains('Mandiri')) {
          mandiri += tx.amount;
        } else {
          cash += tx.amount;
        }
      } else {
        expense += tx.amount;
        if (tx.account.contains('Mandiri')) {
          mandiri -= tx.amount;
        } else {
          cash -= tx.amount;
        }
      }
    }
    mandiriBalance = mandiri;
    cashBalance = cash;
    totalKas = mandiri + cash;
    monthlyIncome = income;
    monthlyExpense = expense;
  }

  void _persistRow(String table, String id, Map<String, dynamic> data, {bool isDeleted = false}) {
    if (!_db.isAvailable) return;
    unawaited(() async {
      await _db.upsertRow(table, id, data, syncStatus: 'pending', isDeleted: isDeleted);
      pendingSyncCount = await _db.countPendingAll();
      if (isOnline) {
        await _syncService.syncNow(orgId: currentOrgId);
        pendingSyncCount = await _db.countPendingAll();
      }
      notifyListeners();
    }());
  }

  void _logActivity(String action, String detail) {
    final log = ActivityLogItem(
      id: 'LOG-${DateTime.now().millisecondsSinceEpoch}',
      orgId: currentOrgId,
      actorName: currentUser.name,
      actorRole: RbacService.roleLabel(RbacService.parseRole(currentUser.role)),
      action: action,
      detail: detail,
      timeText: _nowTimeLabel(),
    );
    activityLogs.insert(0, log);
    _persistRow('activity_logs', log.id, log.toMap());
  }

  String _nowTimeLabel() {
    final now = DateTime.now();
    return 'Hari ini, ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} WIB';
  }

  Future<SyncResult> syncNow() async {
    isSyncing = true;
    syncStatusLabel = 'Menyinkronkan...';
    notifyListeners();

    isOnline = await _syncService.checkOnline();
    final result = await _syncService.syncNow(orgId: currentOrgId);

    isSyncing = false;
    final now = DateTime.now();
    lastSync = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} WIB';
    pendingSyncCount = await _db.countPendingAll();
    syncStatusLabel = result.success
        ? (pendingSyncCount > 0 ? 'Menunggu ($pendingSyncCount)' : 'Tersinkron Penuh')
        : 'Gagal Sinkron';
    if (_db.isAvailable) {
      await _db.setMeta('last_sync', lastSync);
    }
    notifyListeners();
    return result;
  }

  void setAuthenticatedUser(UserProfile user) {
    currentUser = user;
    if (_db.isAvailable) {
      unawaited(_db.setMeta('current_user', jsonEncode(user.toMap())));
    }
    notifyListeners();
  }

  Future<void> logout() async {
    await AuthService().signOut();
    pendingSyncCount = 0;
    notifyListeners();
  }

  // --- Organization, Divisions, Members ---
  void switchOrganization(OrganizationInfo org) {
    currentOrgId = org.id;
    currentOrg = org.name;
    currentPeriod = org.period;
    currentInviteCode = org.inviteCode;
    _logActivity('Berpindah organisasi aktif', '${org.name} (${org.period})');
    notifyListeners();
  }

  bool joinOrganizationByCode(String code) {
    final clean = code.trim().toUpperCase();
    final found = organizations.where((o) => o.inviteCode.toUpperCase() == clean).toList();
    if (found.isEmpty) return false;
    switchOrganization(found.first);
    return true;
  }

  void addDivision(String name) {
    final clean = name.trim();
    if (clean.isEmpty) return;
    final div = DivisionInfo(
      id: 'div-${DateTime.now().millisecondsSinceEpoch}',
      orgId: currentOrgId,
      name: clean,
      code: clean.toLowerCase().replaceAll(' ', '-'),
    );
    divisions.add(div);
    _persistRow('divisions', div.id, div.toMap());
    _logActivity('Menambah divisi baru', clean);
    notifyListeners();
  }

  void removeDivision(String id) {
    divisions.removeWhere((d) => d.id == id);
    _persistRow('divisions', id, {'id': id, 'org_id': currentOrgId}, isDeleted: true);
    notifyListeners();
  }

  void addMember({
    required String name,
    required String nim,
    required String division,
    required String role,
  }) {
    final member = OrgMember(
      id: 'mem-${DateTime.now().millisecondsSinceEpoch}',
      orgId: currentOrgId,
      name: name.trim(),
      nim: nim.trim(),
      division: division,
      role: role,
    );
    members.add(member);
    _persistRow('members', member.id, member.toMap());
    _logActivity('Menambahkan anggota baru', '${member.name} ($role • $division)');
    notifyListeners();
  }

  void updateMemberRole(String memberId, {String? role, String? division}) {
    final idx = members.indexWhere((m) => m.id == memberId);
    if (idx == -1) return;
    members[idx] = members[idx].copyWith(role: role, division: division);
    _persistRow('members', memberId, members[idx].toMap());
    _logActivity('Mengubah peran/divisi anggota', '${members[idx].name} -> ${members[idx].role}');
    notifyListeners();
  }

  void removeMember(String memberId) {
    final removed = members.where((m) => m.id == memberId).toList();
    members.removeWhere((m) => m.id == memberId);
    _persistRow('members', memberId, {'id': memberId, 'org_id': currentOrgId}, isDeleted: true);
    if (removed.isNotEmpty) {
      _logActivity('Mengeluarkan anggota', removed.first.name);
    }
    notifyListeners();
  }

  // --- Events CRUD, Participants, Rundowns ---
  void addEvent(EventItem item) {
    events.insert(0, item);
    _persistRow('events', item.id, item.toMap());
    _logActivity('Membuat event baru', item.title);
    notifyListeners();
  }

  void updateEvent(EventItem updated) {
    final idx = events.indexWhere((e) => e.id == updated.id);
    if (idx == -1) return;
    events[idx] = updated;
    _persistRow('events', updated.id, updated.toMap());
    _logActivity('Memperbarui detail event', updated.title);
    notifyListeners();
  }

  void deleteEvent(String id) {
    final removed = events.where((e) => e.id == id).toList();
    events.removeWhere((e) => e.id == id);
    _persistRow('events', id, {'id': id, 'org_id': currentOrgId}, isDeleted: true);
    if (removed.isNotEmpty) {
      _logActivity('Menghapus/membatalkan event', removed.first.title);
    }
    notifyListeners();
  }

  void toggleEventPriority(String id) {
    final idx = events.indexWhere((e) => e.id == id);
    if (idx == -1) return;
    final next = !events[idx].isPriority;
    events[idx] = events[idx].copyWith(isPriority: next);
    _persistRow('events', id, events[idx].toMap());
    notifyListeners();
  }

  void registerForEvent(String eventId) {
    final idx = events.indexWhere((e) => e.id == eventId);
    if (idx == -1) return;
    final ev = events[idx];
    final already = eventParticipants.any(
      (p) => p.eventId == eventId && p.memberName == currentUser.name,
    );
    if (already || ev.registered >= ev.capacity) return;

    events[idx] = ev.copyWith(registered: ev.registered + 1);
    final participant = EventParticipant(
      id: 'EP-${DateTime.now().millisecondsSinceEpoch}',
      eventId: eventId,
      memberName: currentUser.name,
      committeeRole: 'Peserta',
      registrationStatus: 'Terdaftar',
    );
    eventParticipants.add(participant);
    _persistRow('events', ev.id, events[idx].toMap());
    _persistRow('event_participants', participant.id, participant.toMap());
    _logActivity('Mendaftar event', ev.title);
    notifyListeners();
  }

  void assignCommitteeMember({
    required String eventId,
    required String memberName,
    required String committeeRole,
  }) {
    final existingIdx = eventParticipants.indexWhere(
      (p) => p.eventId == eventId && p.memberName == memberName,
    );
    if (existingIdx != -1) {
      final updated = EventParticipant(
        id: eventParticipants[existingIdx].id,
        eventId: eventId,
        memberName: memberName,
        committeeRole: committeeRole,
        registrationStatus: 'Panitia',
      );
      eventParticipants[existingIdx] = updated;
      _persistRow('event_participants', updated.id, updated.toMap());
    } else {
      final created = EventParticipant(
        id: 'EP-${DateTime.now().millisecondsSinceEpoch}',
        eventId: eventId,
        memberName: memberName,
        committeeRole: committeeRole,
        registrationStatus: 'Panitia',
      );
      eventParticipants.add(created);
      _persistRow('event_participants', created.id, created.toMap());
    }
    _logActivity('Menunjuk panitia event', '$memberName ($committeeRole)');
    notifyListeners();
  }

  void addEventRundown({
    required String eventId,
    required String timeSlot,
    required String activity,
    required String pic,
  }) {
    final item = EventRundownItem(
      id: 'RD-${DateTime.now().millisecondsSinceEpoch}',
      eventId: eventId,
      timeSlot: timeSlot,
      activity: activity,
      pic: pic,
    );
    eventRundowns.add(item);
    _persistRow('event_rundowns', item.id, item.toMap());
    notifyListeners();
  }

  // --- Kas, Reimburse, Dues ---
  void addTransaction(TransactionItem item) {
    transactions.insert(0, item);
    if (item.type == 'in' || item.type == 'dues') {
      totalKas += item.amount;
      monthlyIncome += item.amount;
      if (item.account.contains('Mandiri')) {
        mandiriBalance += item.amount;
      } else {
        cashBalance += item.amount;
      }
    } else {
      totalKas -= item.amount;
      monthlyExpense += item.amount;
      if (item.account.contains('Mandiri')) {
        mandiriBalance -= item.amount;
      } else {
        cashBalance -= item.amount;
      }
    }
    _persistRow('transactions', item.id, item.toMap());
    _logActivity('Mencatat transaksi kas', '${item.title} (Rp ${item.amount})');
    notifyListeners();
  }

  /// PRD Section 4: Transaksi terkunci dikoreksi dengan transaksi pembalik agar jejak audit tetap ada.
  void reverseTransaction(TransactionItem original) {
    final isCredit = original.type == 'in' || original.type == 'dues';
    final reversal = TransactionItem(
      id: 'REV-${DateTime.now().millisecondsSinceEpoch}',
      orgId: currentOrgId,
      title: 'Koreksi Pembalik: ${original.title}',
      type: isCredit ? 'out' : 'in',
      amount: original.amount,
      category: 'Koreksi Audit',
      date: 'Hari ini',
      account: original.account,
      eventName: original.eventName,
      hasReceipt: false,
      isLocked: true,
      reversalOfId: original.id,
    );
    addTransaction(reversal);
  }

  void submitReimbursement({
    required String title,
    required int amount,
    required String account,
    String? eventName,
    String? receiptPath,
  }) {
    final rmb = ReimbursementItem(
      id: 'RMB-${DateTime.now().millisecondsSinceEpoch}',
      orgId: currentOrgId,
      requesterName: currentUser.name,
      title: title,
      amount: amount,
      account: account,
      eventName: eventName,
      receiptPath: receiptPath,
      status: 'Menunggu',
    );
    reimbursements.insert(0, rmb);
    _persistRow('reimbursements', rmb.id, rmb.toMap());
    _logActivity('Mengajukan reimburse', '$title (Rp $amount)');
    notifyListeners();
  }

  void approveReimbursement(String id) {
    final idx = reimbursements.indexWhere((r) => r.id == id);
    if (idx == -1 || reimbursements[idx].status != 'Menunggu') return;
    final updated = reimbursements[idx].copyWith(
      status: 'Disetujui',
      approvedBy: currentUser.name,
    );
    reimbursements[idx] = updated;
    _persistRow('reimbursements', id, updated.toMap());

    // Create linked expense transaction
    addTransaction(
      TransactionItem(
        id: 'TX-RMB-${DateTime.now().millisecondsSinceEpoch}',
        orgId: currentOrgId,
        title: 'Reimburse: ${updated.title}',
        type: 'reimburse',
        amount: updated.amount,
        category: 'Reimburse',
        date: 'Hari ini',
        account: updated.account,
        eventName: updated.eventName,
        receiptPath: updated.receiptPath,
      ),
    );
  }

  void rejectReimbursement(String id) {
    final idx = reimbursements.indexWhere((r) => r.id == id);
    if (idx == -1 || reimbursements[idx].status != 'Menunggu') return;
    reimbursements[idx] = reimbursements[idx].copyWith(
      status: 'Ditolak',
      approvedBy: currentUser.name,
    );
    _persistRow('reimbursements', id, reimbursements[idx].toMap());
    _logActivity('Menolak pengajuan reimburse', reimbursements[idx].title);
    notifyListeners();
  }

  void submitDuesProof(String name, String filename) {
    final idx = duesList.indexWhere((m) => m.name == name);
    if (idx == -1) return;
    final m = duesList[idx];
    duesList[idx] = MemberDues(
      id: m.effectiveId,
      name: m.name,
      division: m.division,
      phone: m.phone,
      unpaidMonths: m.unpaidMonths,
      amount: m.amount,
      status: 'Verifikasi Struk',
      proofFilename: filename,
    );
    _persistRow('dues_payments', duesList[idx].effectiveId, duesList[idx].toMap());
    _logActivity('Mengunggah bukti iuran', '$name ($filename)');
    notifyListeners();
  }

  void verifyDuesPayment(String name) {
    final index = duesList.indexWhere((member) => member.name == name);
    if (index == -1) return;

    final member = duesList[index];
    duesList[index] = MemberDues(
      id: member.effectiveId,
      name: member.name,
      division: member.division,
      phone: member.phone,
      unpaidMonths: 0,
      amount: member.amount,
      status: 'Lunas',
      proofFilename: member.proofFilename,
    );
    _persistRow('dues_payments', duesList[index].effectiveId, duesList[index].toMap());
    _logActivity('Memverifikasi bukti iuran', member.name);
    notifyListeners();
  }

  void markDuesPaid(String name) {
    final index = duesList.indexWhere((member) => member.name == name);
    if (index == -1) return;

    final member = duesList[index];
    duesList[index] = MemberDues(
      id: member.effectiveId,
      name: member.name,
      division: member.division,
      phone: member.phone,
      unpaidMonths: 0,
      amount: member.amount,
      status: 'Lunas',
    );
    _persistRow('dues_payments', duesList[index].effectiveId, duesList[index].toMap());
    _logActivity('Membukukan pembayaran iuran', member.name);
    notifyListeners();
  }

  // --- Presensi & Absensi ---
  void openAttendanceSession({
    required String title,
    required String room,
    String scheduleText = 'Hari ini, Sekarang',
  }) {
    final session = AttendanceSession(
      id: 'SES-${DateTime.now().millisecondsSinceEpoch}',
      orgId: currentOrgId,
      title: title.trim(),
      scheduleText: scheduleText,
      room: room.trim(),
      qrToken: 'ORVIAN-${DateTime.now().millisecondsSinceEpoch}',
      status: 'Sedang Berlangsung',
      totalMembers: members.length > 10 ? members.length : 50,
    );
    attendanceSessions.insert(0, session);
    attendancePresent = 0;
    attendancePermit = 0;
    attendanceAlpha = 0;
    attendanceTotal = session.totalMembers;
    _persistRow('attendance_sessions', session.id, session.toMap());
    _logActivity('Membuka sesi presensi QR', '${session.title} (${session.room})');
    notifyListeners();
  }

  /// PRD Section 5: Anggota yang tidak memindai & tidak izin otomatis tercatat Alpha saat sesi ditutup.
  void closeAttendanceSession(String sessionId) {
    final idx = attendanceSessions.indexWhere((s) => s.id == sessionId);
    if (idx == -1) return;
    attendanceSessions[idx] = attendanceSessions[idx].copyWith(status: 'Selesai');
    _persistRow('attendance_sessions', sessionId, attendanceSessions[idx].toMap());

    for (final member in members) {
      final hasRecord = attendanceRecords.any(
        (r) => r.sessionId == sessionId && r.memberName == member.name,
      );
      if (!hasRecord) {
        final alpha = AttendanceRecord(
          sessionId: sessionId,
          memberName: member.name,
          division: member.division,
          time: 'Sesi Ditutup',
          status: 'Alpha',
        );
        attendanceRecords.add(alpha);
        attendanceAlpha += 1;
        _persistRow('attendance_records', alpha.effectiveId, alpha.toMap());
      }
    }
    _logActivity('Menutup sesi presensi & rekap Alpha otomatis', attendanceSessions[idx].title);
    notifyListeners();
  }

  void recordAttendance(String name, String division, {String? sessionId}) {
    final sid = sessionId ?? activeAttendanceSession.id;
    final alreadyPresent = attendanceRecords.any(
      (record) => record.sessionId == sid && record.memberName == name && record.status == 'Hadir',
    );
    if (alreadyPresent || attendancePresent >= attendanceTotal) return;

    attendancePresent += 1;
    final record = AttendanceRecord(
      sessionId: sid,
      memberName: name,
      division: division,
      time: 'Baru saja',
      status: 'Hadir',
    );
    attendanceRecords.insert(0, record);
    _persistRow('attendance_records', record.effectiveId, record.toMap());
    notifyListeners();
  }

  void submitAttendancePermit({
    required String memberName,
    required String division,
    required String reason,
  }) {
    final sid = activeAttendanceSession.id;
    final already = attendanceRecords.any(
      (r) => r.sessionId == sid && r.memberName == memberName,
    );
    if (already) return;
    attendancePermit += 1;
    final record = AttendanceRecord(
      sessionId: sid,
      memberName: memberName,
      division: division,
      time: 'Izin',
      status: 'Izin',
      reason: reason,
    );
    attendanceRecords.insert(0, record);
    _persistRow('attendance_records', record.effectiveId, record.toMap());
    _logActivity('Mengajukan izin rapat', '$memberName: $reason');
    notifyListeners();
  }

  // --- Inventaris & Logistik ---
  void addInventoryItem(InventoryItem item) {
    inventory.insert(0, item);
    _persistRow('items', item.code, item.toMap());
    _logActivity('Menambah aset inventaris', '${item.code} • ${item.name}');
    notifyListeners();
  }

  void updateInventoryCondition(String code, String condition) {
    final idx = inventory.indexWhere((i) => i.code == code);
    if (idx == -1) return;
    final locked = condition == 'Rusak berat' || condition == 'Hilang' || condition.contains('Rusak berat');
    inventory[idx] = inventory[idx].copyWith(condition: condition, isLocked: locked);
    _persistRow('items', code, inventory[idx].toMap());
    _logActivity('Memperbarui kondisi aset', '$code: $condition');
    notifyListeners();
  }

  void deleteInventoryItem(String code) {
    final item = inventory.where((i) => i.code == code).toList();
    if (item.isEmpty || item.first.borrowedUnits > 0) return;
    inventory.removeWhere((i) => i.code == code);
    _persistRow('items', code, {'code': code, 'org_id': currentOrgId}, isDeleted: true);
    _logActivity('Menghapus aset inventaris', item.first.name);
    notifyListeners();
  }

  void borrowAsset(
    String code,
    int units, {
    String? borrower,
    String? deadline,
    String? division,
    String? eventName,
  }) {
    final index = inventory.indexWhere((item) => item.code == code);
    if (index == -1) return;

    final item = inventory[index];
    if (item.isLocked ||
        item.condition == 'Rusak berat' ||
        item.condition == 'Hilang' ||
        units <= 0 ||
        units > item.availableUnits) {
      return;
    }

    inventory[index] = InventoryItem(
      code: item.code,
      name: item.name,
      category: item.category,
      totalUnits: item.totalUnits,
      availableUnits: item.availableUnits - units,
      borrowedUnits: item.borrowedUnits + units,
      condition: item.condition,
      borrower: borrower ?? item.borrower,
      deadline: deadline ?? item.deadline,
      location: item.location,
      isLocked: item.isLocked,
    );

    final loan = LoanRecord(
      id: 'LN-${DateTime.now().millisecondsSinceEpoch}',
      orgId: currentOrgId,
      itemCode: item.code,
      itemName: item.name,
      borrowerName: borrower ?? currentUser.name,
      division: division ?? currentUser.division,
      eventName: eventName,
      units: units,
      borrowDate: 'Hari ini',
      deadline: deadline ?? 'Besok, 17:00 WIB',
      status: 'Dipinjam',
    );
    loanRecords.insert(0, loan);

    _persistRow('items', item.code, inventory[index].toMap());
    _persistRow('loans', loan.id, loan.toMap());
    _logActivity('Meminjam aset inventaris', '${item.name} ($units unit)');
    notifyListeners();
  }

  void returnAsset(String code, {String returnCondition = 'Baik'}) {
    final index = inventory.indexWhere((item) => item.code == code);
    if (index == -1) return;

    final item = inventory[index];
    if (item.borrowedUnits == 0) return;

    final isBroken = returnCondition == 'Rusak berat' || returnCondition == 'Hilang';
    inventory[index] = InventoryItem(
      code: item.code,
      name: item.name,
      category: item.category,
      totalUnits: item.totalUnits,
      availableUnits: item.availableUnits + item.borrowedUnits,
      borrowedUnits: 0,
      condition: returnCondition,
      location: item.location,
      isLocked: isBroken || item.isLocked,
    );

    for (var i = 0; i < loanRecords.length; i++) {
      if (loanRecords[i].itemCode == code && loanRecords[i].status != 'Dikembalikan') {
        loanRecords[i] = loanRecords[i].copyWith(
          status: 'Dikembalikan',
          returnCondition: returnCondition,
          verifiedBy: currentUser.name,
        );
        _persistRow('loans', loanRecords[i].id, loanRecords[i].toMap());
      }
    }

    _persistRow('items', item.code, inventory[index].toMap());
    _logActivity('Verifikasi pengembalian aset', '${item.name} ($returnCondition)');
    notifyListeners();
  }

  // --- Proposals & LPJ ---
  void addProposal(ProposalItem proposal) {
    proposals.insert(0, proposal);
    _persistRow('proposals', proposal.id, proposal.toMap());
    _logActivity('Mengajukan ${proposal.docType}', proposal.title);
    notifyListeners();
  }

  void advanceProposalStage(String id) {
    final idx = proposals.indexWhere((p) => p.id == id);
    if (idx == -1) return;
    final p = proposals[idx];
    final nextStage = (p.stage + 1).clamp(1, 4);
    const stageLabels = ['Draf Divisi', 'Review BEM', 'Pengesahan Dekanat', 'Pencairan / Selesai'];
    proposals[idx] = p.copyWith(
      stage: nextStage,
      status: stageLabels[nextStage - 1],
    );
    _persistRow('proposals', id, proposals[idx].toMap());
    _logActivity('Memperbarui tahap ${p.docType}', '${p.title} -> ${proposals[idx].status}');
    notifyListeners();
  }

  void updateProposalFile(String id, String filename) {
    final idx = proposals.indexWhere((p) => p.id == id);
    if (idx == -1) return;
    proposals[idx] = proposals[idx].copyWith(fileUrl: filename);
    _persistRow('proposals', id, proposals[idx].toMap());
    _logActivity('Mengunggah revisi berkas', filename);
    notifyListeners();
  }

  void deleteProposal(String id) {
    proposals.removeWhere((p) => p.id == id);
    _persistRow('proposals', id, {'id': id, 'org_id': currentOrgId}, isDeleted: true);
    notifyListeners();
  }

  // --- Broadcasts & Notifications ---
  void sendBroadcast({
    required String title,
    required String content,
    required String target,
    required String priority,
    bool pushEnabled = true,
    bool waEnabled = false,
  }) {
    final item = BroadcastItem(
      id: 'BC-${DateTime.now().millisecondsSinceEpoch}',
      orgId: currentOrgId,
      title: title.trim(),
      content: content.trim(),
      target: target,
      priority: priority,
      senderName: currentUser.name,
      sentAtText: _nowTimeLabel(),
      pushEnabled: pushEnabled,
      waEnabled: waEnabled,
    );
    broadcasts.insert(0, item);
    notifications.insert(
      0,
      AppNotificationItem(
        id: 'NOTIF-${DateTime.now().millisecondsSinceEpoch}',
        title: item.title,
        body: '${item.target} • ${item.content}',
        category: 'broadcast',
        timeText: 'Baru saja',
      ),
    );
    _persistRow('broadcasts', item.id, item.toMap());
    _logActivity('Mengirim broadcast pengumuman', '${item.title} -> $target');
    notifyListeners();
  }

  void markAllNotificationsRead() {
    notifications = notifications.map((n) => n.copyWith(isRead: true)).toList();
    notifyListeners();
  }

  void setNotificationPrefs({bool? rapat, bool? kas}) {
    if (rapat != null) notifRapatEnabled = rapat;
    if (kas != null) notifKasEnabled = kas;
    notifyListeners();
  }

  void switchDemoUser(String roleType) {
    if (roleType == 'ketua') {
      currentUser = const UserProfile(
        id: 'demo-ketua',
        name: 'Dhede Febrian P.',
        nim: '256151011',
        email: '256151011@student.ac.id',
        phone: '081234567890',
        role: 'Ketua Pelaksana LDKM',
        division: 'Divisi PSDM',
        photoUrl: '',
        accessLevel: 'Admin / Ketua BEM (Akses Penuh)',
      );
    } else if (roleType == 'ketua_divisi') {
      currentUser = const UserProfile(
        id: 'demo-ketua-divisi',
        name: 'Ahmad Jaiz',
        nim: '256151026',
        email: '256151026@student.ac.id',
        phone: '081234567892',
        role: 'Ketua Divisi',
        division: 'Divisi Kominfo',
        photoUrl: '',
        accessLevel: 'Ketua Divisi (Event Divisi, Presensi & Aset)',
      );
    } else if (roleType == 'anggota') {
      currentUser = const UserProfile(
        id: 'demo-anggota',
        name: 'Fasha Luthfi Wimar',
        nim: '256151028',
        email: '256151028@student.ac.id',
        phone: '081234567893',
        role: 'Anggota',
        division: 'Divisi PSDM',
        photoUrl: '',
        accessLevel: 'Anggota (Daftar Event, Pindai QR, Bayar Iuran, Pinjam Aset)',
      );
    } else {
      currentUser = const UserProfile(
        id: 'demo-bendahara',
        name: 'Affan Maulana',
        nim: '256151002',
        email: '256151002@student.ac.id',
        phone: '081234567891',
        role: 'Bendahara Umum',
        division: 'Biro Keuangan BEM',
        photoUrl: '',
        accessLevel: 'Bendahara (Modul Kas, Iuran & LPJ)',
      );
    }
    if (_db.isAvailable) {
      unawaited(_db.setMeta('current_user', jsonEncode(currentUser.toMap())));
    }
    notifyListeners();
  }
}
