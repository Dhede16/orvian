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
    accessLevel: 'Admin / Ketua UKM OLAHRAGA (Akses Penuh Event & Operasional)',
  );

  String currentOrgId = 'org-bemft-2025';
  String currentOrg = 'Belum Terhubung';
  String currentPeriod = '-';
  String currentInviteCode = '-';
  bool isOnline = true;
  String lastSync = 'Belum pernah sinkron';
  String syncStatusLabel = 'Belum tersinkronisasi';
  bool notifRapatEnabled = true;
  bool notifKasEnabled = true;

  List<OrganizationInfo> organizations = [];
  List<DivisionInfo> divisions = [];
  List<OrgMember> members = [];

  // Kas Summary (real totals computed from transactions/accounts)
  int totalKas = 0;
  int mandiriBalance = 0;
  int cashBalance = 0;
  int totalIncome = 0;
  int totalExpense = 0;
  int duesMonthlyAmount = 25000;
  String duesPeriod = '-';

  List<TransactionItem> transactions = [];
  List<ReimbursementItem> reimbursements = [];
  List<EventItem> events = [];
  List<EventParticipant> eventParticipants = [];
  List<EventRundownItem> eventRundowns = [];
  List<ProposalItem> proposals = [];
  List<InventoryItem> inventory = [];
  List<LoanRecord> loanRecords = [];
  List<AttendanceSession> attendanceSessions = [];

  int attendancePresent = 0;
  int attendancePermit = 0;
  int attendanceAlpha = 0;
  int attendanceTotal = 0;

  List<AttendanceRecord> attendanceRecords = [];
  List<MemberDues> duesList = [];
  List<BroadcastItem> broadcasts = [];
  List<ActivityLogItem> activityLogs = [];
  List<AppNotificationItem> notifications = [];

  int get unreadNotificationCount => notifications.where((n) => !n.isRead).length;

  AttendanceSession? get activeAttendanceSession {
    for (final s in attendanceSessions) {
      if (s.status == 'Sedang Berlangsung') return s;
    }
    return null;
  }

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
        syncStatusLabel = online
            ? (pendingSyncCount == 0 && lastSync != 'Belum pernah sinkron'
                ? 'Sudah tersinkronisasi'
                : 'Belum tersinkronisasi')
            : 'Offline • Belum tersinkronisasi';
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
    }

    final savedSync = await _db.getMeta('last_sync');
    if (savedSync != null && savedSync.isNotEmpty) lastSync = savedSync;

    await _reloadFromDb();
  }

  Future<void> _reloadFromDb() async {
    if (!_db.isAvailable) return;
    final orgRows = await _db.getActiveRows('organizations');
    if (orgRows.isNotEmpty) {
      organizations = orgRows.map(OrganizationInfo.fromMap).toList();
      currentOrgId = organizations.first.id;
      currentOrg = organizations.first.name;
      currentPeriod = organizations.first.period;
      currentInviteCode = organizations.first.inviteCode;
    }
    final evRows = await _db.getActiveRows('events');
    events = evRows.map(EventItem.fromMap).toList();
    final txRows = await _db.getActiveRows('transactions');
    transactions = txRows.map(TransactionItem.fromMap).toList();
    _recalculateKasTotals();
    final invRows = await _db.getActiveRows('items');
    inventory = invRows.map(InventoryItem.fromMap).toList();
    final loanRows = await _db.getActiveRows('loans');
    loanRecords = loanRows.map(LoanRecord.fromMap).toList();
    final duesRows = await _db.getActiveRows('dues_payments');
    duesList = duesRows.map(MemberDues.fromMap).toList();
    final rmbRows = await _db.getActiveRows('reimbursements');
    reimbursements = rmbRows.map(ReimbursementItem.fromMap).toList();
    final propRows = await _db.getActiveRows('proposals');
    proposals = propRows.map(ProposalItem.fromMap).toList();
    final sesRows = await _db.getActiveRows('attendance_sessions');
    attendanceSessions = sesRows.map(AttendanceSession.fromMap).toList();
    final attRows = await _db.getActiveRows('attendance_records');
    attendanceRecords = attRows.map(AttendanceRecord.fromMap).toList();
    final activeSes = activeAttendanceSession;
    if (activeSes != null) {
      attendanceTotal = activeSes.totalMembers;
      attendancePresent = attendanceRecords.where((r) => r.sessionId == activeSes.id && r.status == 'Hadir').length;
      attendancePermit = attendanceRecords.where((r) => r.sessionId == activeSes.id && r.status == 'Izin').length;
      attendanceAlpha = attendanceRecords.where((r) => r.sessionId == activeSes.id && r.status == 'Alpha').length;
    }
    final bcRows = await _db.getActiveRows('broadcasts');
    broadcasts = bcRows.map(BroadcastItem.fromMap).toList();
    final memRows = await _db.getActiveRows('members');
    members = memRows.map(OrgMember.fromMap).toList();
    final divRows = await _db.getActiveRows('divisions');
    divisions = divRows.map(DivisionInfo.fromMap).toList();
    final logRows = await _db.getActiveRows('activity_logs');
    activityLogs = logRows.map(ActivityLogItem.fromMap).toList();

    pendingSyncCount = await _db.countPendingAll();
    notifyListeners();
  }

  void _recalculateKasTotals() {
    int mandiri = 0;
    int cash = 0;
    int income = 0;
    int expense = 0;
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
    totalIncome = income;
    totalExpense = expense;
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
        ? (pendingSyncCount > 0 ? 'Belum tersinkronisasi ($pendingSyncCount)' : 'Sudah tersinkronisasi')
        : 'Belum tersinkronisasi';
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
      totalIncome += item.amount;
      if (item.account.contains('Mandiri')) {
        mandiriBalance += item.amount;
      } else {
        cashBalance += item.amount;
      }
    } else {
      totalKas -= item.amount;
      totalExpense += item.amount;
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
    final active = activeAttendanceSession;
    final sid = sessionId ?? active?.id;
    if (sid == null) return;
    final alreadyPresent = attendanceRecords.any(
      (record) => record.sessionId == sid && record.memberName == name && record.status == 'Hadir',
    );
    if (alreadyPresent || (attendanceTotal > 0 && attendancePresent >= attendanceTotal)) return;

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
    final active = activeAttendanceSession;
    if (active == null) return;
    final sid = active.id;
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

  bool borrowAsset(
    String code,
    int units, {
    String? borrower,
    String? deadline,
    String? division,
    String? eventName,
  }) {
    final index = inventory.indexWhere((item) => item.code == code);
    if (index == -1) return false;

    final item = inventory[index];
    if (item.isLocked ||
        item.condition == 'Rusak berat' ||
        item.condition == 'Hilang' ||
        units <= 0 ||
        units > item.availableUnits) {
      return false;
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
    return true;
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
    const stageLabels = ['Draf Divisi', 'Review Pengurus', 'Pengesahan Dekanat', 'Pencairan / Selesai'];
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
    if (pushEnabled) {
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
    }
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
    currentOrgId = 'org-ukm-olahraga';
    currentOrg = 'UKM OLAHRAGA';
    currentPeriod = '2025/2026';
    currentInviteCode = 'UKMOLAHRAGA25';
    if (!organizations.any((o) => o.id == currentOrgId)) {
      organizations = [
        const OrganizationInfo(
          id: 'org-ukm-olahraga',
          name: 'UKM OLAHRAGA',
          period: '2025/2026',
          inviteCode: 'UKMOLAHRAGA25',
        ),
        ...organizations,
      ];
    }

    if (roleType == 'ketua') {
      currentUser = const UserProfile(
        id: 'demo-ketua',
        name: 'Dhede Febrian P.',
        nim: '256151011',
        email: '256151011@student.ac.id',
        phone: '081234567890',
        role: 'Ketua UKM Olahraga',
        division: 'Divisi Olahraga & Prestasi',
        photoUrl: '',
        accessLevel: 'Admin / Ketua UKM (Akses Penuh)',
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
        division: 'Divisi Olahraga & Prestasi',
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
        division: 'Biro Keuangan UKM',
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
