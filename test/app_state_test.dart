import 'package:flutter_test/flutter_test.dart';
import 'package:orvian/core/models/app_models.dart';
import 'package:orvian/core/state/app_state.dart';

void main() {
  test('AppState starts empty when no database is connected', () {
    final state = AppState();
    expect(state.events, isEmpty);
    expect(state.transactions, isEmpty);
    expect(state.inventory, isEmpty);
    expect(state.duesList, isEmpty);
    expect(state.totalKas, 0);
  });

  test('recordAttendance increments once and ignores duplicates', () {
    final state = AppState();
    state.openAttendanceSession(title: 'Rapat Uji', room: 'Ruang 1');
    final before = state.attendancePresent;
    state.recordAttendance('Test Anggota', 'Divisi Test');
    expect(state.attendancePresent, before + 1);
    state.recordAttendance('Test Anggota', 'Divisi Test');
    expect(state.attendancePresent, before + 1);
  });

  test('borrowAsset decrements stock and returnAsset restores it', () {
    final state = AppState();
    state.addInventoryItem(
      const InventoryItem(
        code: 'IN-TEST-04',
        name: 'Speaker Uji',
        category: 'Sound System',
        totalUnits: 2,
        availableUnits: 2,
        condition: 'Baik',
        location: 'Gudang',
      ),
    );

    expect(state.borrowAsset('IN-TEST-04', 1, borrower: 'Pengurus Test'), isTrue);
    final borrowed = state.inventory.firstWhere((item) => item.code == 'IN-TEST-04');
    expect(borrowed.availableUnits, 1);
    expect(borrowed.borrowedUnits, 1);

    expect(state.borrowAsset('IN-TEST-04', 99), isFalse);
    expect(state.inventory.firstWhere((item) => item.code == 'IN-TEST-04').availableUnits, 1);

    state.returnAsset('IN-TEST-04');
    final returned = state.inventory.firstWhere((item) => item.code == 'IN-TEST-04');
    expect(returned.availableUnits, 2);
    expect(returned.borrowedUnits, 0);
  });

  test('dues payment transitions are reflected in state', () {
    final state = AppState();
    state.duesList = [
      const MemberDues(
        id: 'dues-rizky',
        name: 'Rizky Ramadhan',
        division: 'Divisi Minat & Bakat',
        unpaidMonths: 2,
        amount: 50000,
        status: 'Menunggak',
      ),
      const MemberDues(
        id: 'dues-nabila',
        name: 'Nabila Putri',
        division: 'Divisi Kominfo',
        unpaidMonths: 1,
        amount: 25000,
        status: 'Verifikasi Struk',
      ),
    ];

    state.markDuesPaid('Rizky Ramadhan');
    expect(state.duesList.firstWhere((m) => m.name == 'Rizky Ramadhan').status, 'Lunas');

    state.verifyDuesPayment('Nabila Putri');
    expect(state.duesList.firstWhere((m) => m.name == 'Nabila Putri').status, 'Lunas');
  });

  test('broadcast notification is created only when enabled', () {
    final state = AppState();
    final before = state.notifications.length;

    state.sendBroadcast(
      title: 'Info',
      content: 'Pesan',
      target: 'Semua Anggota',
      priority: 'Umum',
      pushEnabled: false,
    );
    expect(state.notifications.length, before);

    state.sendBroadcast(
      title: 'Info',
      content: 'Pesan',
      target: 'Semua Anggota',
      priority: 'Umum',
      pushEnabled: true,
    );
    expect(state.notifications.length, before + 1);
  });

  test('transaction totals include recorded income and expense', () {
    final state = AppState();
    final incomeBefore = state.totalIncome;
    final expenseBefore = state.totalExpense;

    state.addTransaction(
      const TransactionItem(
        id: 'TX-TEST-IN',
        title: 'Pemasukan uji',
        type: 'in',
        amount: 125000,
        category: 'Uji',
        date: 'Hari ini',
        account: 'Bank Mandiri',
      ),
    );
    state.addTransaction(
      const TransactionItem(
        id: 'TX-TEST-OUT',
        title: 'Pengeluaran uji',
        type: 'out',
        amount: 25000,
        category: 'Uji',
        date: 'Hari ini',
        account: 'Bank Mandiri',
      ),
    );

    expect(state.totalIncome, incomeBefore + 125000);
    expect(state.totalExpense, expenseBefore + 25000);
  });
}
