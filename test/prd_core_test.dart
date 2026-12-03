import 'package:flutter_test/flutter_test.dart';
import 'package:orvian/core/database/local_database.dart';
import 'package:orvian/core/models/app_models.dart';
import 'package:orvian/core/services/pdf_report_service.dart';
import 'package:orvian/core/services/rbac_service.dart';
import 'package:orvian/core/state/app_state.dart';

void main() {
  test('RbacService enforces PRD role matrix', () {
    expect(RbacService.canRecordCash('Bendahara Umum'), isTrue);
    expect(RbacService.canRecordCash('Admin / Ketua BEM'), isFalse);
    expect(RbacService.canRecordCash('Ketua Divisi'), isFalse);
    expect(RbacService.canRecordCash('Anggota'), isFalse);

    expect(RbacService.canManageOrg('Ketua Pelaksana LDKM'), isTrue);
    expect(RbacService.canManageOrg('Bendahara Umum'), isFalse);

    expect(RbacService.canApproveReimburse('Admin / Ketua BEM'), isTrue);
    expect(RbacService.canApproveReimburse('Bendahara'), isTrue);
    expect(RbacService.canApproveReimburse('Anggota'), isFalse);

    expect(RbacService.canOpenAttendance('Ketua Divisi'), isTrue);
    expect(RbacService.canOpenAttendance('Anggota'), isFalse);
  });

  test('LocalDatabase persists and reloads rows via SQLite FFI', () async {
    final db = LocalDatabase();
    await db.init(inMemory: true);
    expect(db.isAvailable, isTrue);

    await db.upsertRow(
      'events',
      'EV-TEST-SQLITE',
      const EventItem(
        id: 'EV-TEST-SQLITE',
        title: 'Uji Sinkronisasi SQLite',
        category: 'Divisi PSDM',
        dateText: '01 Des 2025',
        location: 'Aula FT',
        capacity: 50,
        registered: 10,
        budgetTarget: 1000000,
        budgetRealized: 0,
        isPriority: false,
        status: 'Mendatang',
      ).toMap(),
      syncStatus: 'pending',
    );

    final pending = await db.getPendingRows('events');
    expect(pending.any((e) => e['id'] == 'EV-TEST-SQLITE'), isTrue);

    await db.markSynced('events', 'EV-TEST-SQLITE');
    final afterSync = await db.getPendingRows('events');
    expect(afterSync.any((e) => e['id'] == 'EV-TEST-SQLITE'), isFalse);

    await db.clearAll();
    final afterClear = await db.getActiveRows('events');
    expect(afterClear, isEmpty);
  });

  test('AppState supports reversal transaction, reimburse approval, and session auto-alpha', () {
    final state = AppState();
    final initialKas = state.totalKas;

    // 1. Reversal transaction restores kas balance without deleting original
    final tx = TransactionItem(
      id: 'TX-TEST-REV',
      title: 'Belanja Uji',
      type: 'out',
      amount: 100000,
      category: 'Konsumsi',
      date: 'Hari ini',
      account: 'Kas Tunai',
    );
    state.addTransaction(tx);
    expect(state.totalKas, initialKas - 100000);
    state.reverseTransaction(tx);
    expect(state.totalKas, initialKas);

    // 2. Reimbursement approval creates linked transaction
    state.submitReimbursement(title: 'Nota Uji', amount: 50000, account: 'Bank Mandiri');
    final rmbId = state.reimbursements.first.id;
    state.approveReimbursement(rmbId);
    expect(state.reimbursements.first.status, 'Disetujui');
    expect(state.totalKas, initialKas - 50000);

    // 3. Closing session marks absent members Alpha
    state.addMember(name: 'Anggota Alpha Uji', nim: '256151099', division: 'Divisi PSDM', role: 'Anggota');
    state.openAttendanceSession(title: 'Rapat Uji', room: 'Ruang Uji');
    final sid = state.activeAttendanceSession!.id;
    state.closeAttendanceSession(sid);
    expect(state.attendanceAlpha, greaterThan(0));
  });

  test('PdfReportService generates non-empty valid PDF bytes', () async {
    final bytes = await PdfReportService.buildCashReportPdf(
      orgName: 'BEM FT 2025',
      periodLabel: 'November 2025',
      totalKas: 14850000,
      mandiriBalance: 12300000,
      cashBalance: 2550000,
      transactions: AppState().transactions,
    );
    expect(bytes.length, greaterThan(500));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}
