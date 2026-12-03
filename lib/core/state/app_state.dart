import 'package:flutter/material.dart';
import '../models/app_models.dart';

class AppState extends ChangeNotifier {
  static final AppState _instance = AppState._internal();
  factory AppState() => _instance;
  AppState._internal();

  // Current User
  UserProfile currentUser = const UserProfile(
    name: 'Dhede Febrian P.',
    nim: '256151011',
    email: '256151011@student.ac.id',
    role: 'Ketua Pelaksana LDKM',
    division: 'Divisi PSDM',
    photoUrl: '',
    accessLevel: 'Pengurus / Panitia Inti (Akses Penuh Event & Operasional)',
  );

  String currentOrg = 'BEM FT 2025';
  String currentPeriod = '2025/2026';
  bool isOnline = true;
  String lastSync = '2 menit yang lalu';

  // Kas Summary
  int totalKas = 14850000;
  int mandiriBalance = 12300000;
  int cashBalance = 2550000;
  int monthlyIncome = 6200000;
  int monthlyExpense = 2150000;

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
    ),
    const TransactionItem(
      id: 'TX-02',
      title: 'Pembelian Banner & Spanduk',
      type: 'out',
      amount: 350000,
      category: 'Perlengkapan',
      date: '11 Nov',
      account: 'Kas Tunai',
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

  // Events
  List<EventItem> events = [
    const EventItem(
      id: 'EV-LDKM',
      title: 'Latihan Dasar Kepemimpinan (LDKM) 2025',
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
    ),
    const EventItem(
      id: 'EV-UIUX',
      title: 'Workshop UI/UX Design & Career Talk',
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
    ),
    const EventItem(
      id: 'EV-BAKSOS',
      title: 'Bakti Sosial & Desa Binaan',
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
    ),
    const EventItem(
      id: 'EV-FUTSAL',
      title: 'Turnamen Futsal Antar Angkatan',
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
      condition: 'Perlu Servis (Autofocus Lens Kit Macet)',
      location: 'Perbaikan Teknisi',
      isLocked: true,
    ),
  ];

  // Presensi live
  int attendancePresent = 42;
  int attendancePermit = 5;
  int attendanceAlpha = 3;
  int attendanceTotal = 50;

  List<AttendanceRecord> attendanceRecords = [
    const AttendanceRecord(
      memberName: 'Ahmad Naufal',
      division: 'Divisi Kastrat',
      time: '14:28 WIB',
      status: 'Hadir',
    ),
    const AttendanceRecord(
      memberName: 'Siti Rahmadani',
      division: 'Divisi Medkraf',
      time: '14:27 WIB',
      status: 'Hadir',
    ),
    const AttendanceRecord(
      memberName: 'Fikri Pratama',
      division: 'Divisi PSDM',
      time: '14:20 WIB',
      status: 'Hadir',
    ),
  ];

  // Dues / Iuran
  List<MemberDues> duesList = [
    const MemberDues(
      name: 'Rizky Ramadhan',
      division: 'Divisi Minat & Bakat',
      unpaidMonths: 2,
      amount: 50000,
      status: 'Menunggak',
    ),
    const MemberDues(
      name: 'Nabila Putri',
      division: 'Divisi Kominfo',
      unpaidMonths: 1,
      amount: 25000,
      status: 'Verifikasi Struk',
      proofFilename: 'struk_bca_nabila_nov.jpg',
    ),
    const MemberDues(
      name: 'Dimas Satria',
      division: 'Divisi PSDM',
      unpaidMonths: 1,
      amount: 25000,
      status: 'Menunggak',
    ),
    const MemberDues(
      name: 'Siti Rahma',
      division: 'Divisi Pengabdian Masyarakat',
      unpaidMonths: 0,
      amount: 25000,
      status: 'Lunas',
    ),
  ];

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
    notifyListeners();
  }

  void addEvent(EventItem item) {
    events.insert(0, item);
    notifyListeners();
  }

  void recordAttendance(String name, String division) {
    attendancePresent += 1;
    attendanceRecords.insert(
      0,
      AttendanceRecord(
        memberName: name,
        division: division,
        time: 'Baru saja',
        status: 'Hadir',
      ),
    );
    notifyListeners();
  }

  void switchDemoUser(String roleType) {
    if (roleType == 'ketua') {
      currentUser = const UserProfile(
        name: 'Dhede Febrian P.',
        nim: '256151011',
        email: '256151011@student.ac.id',
        role: 'Ketua Pelaksana LDKM',
        division: 'Divisi PSDM',
        photoUrl: '',
        accessLevel: 'Pengurus / Panitia Inti (Akses Penuh)',
      );
    } else {
      currentUser = const UserProfile(
        name: 'Affan Maulana',
        nim: '256151002',
        email: '256151002@student.ac.id',
        role: 'Bendahara Umum',
        division: 'Biro Keuangan BEM',
        photoUrl: '',
        accessLevel: 'Bendahara (Modul Kas, Iuran & LPJ)',
      );
    }
    notifyListeners();
  }
}

