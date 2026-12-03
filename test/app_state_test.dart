import 'package:flutter_test/flutter_test.dart';
import 'package:orvian/core/state/app_state.dart';

void main() {
  final state = AppState();

  test('recordAttendance increments once and ignores duplicates', () {
    final before = state.attendancePresent;
    state.recordAttendance('Test Anggota', 'Divisi Test');
    expect(state.attendancePresent, before + 1);
    state.recordAttendance('Test Anggota', 'Divisi Test');
    expect(state.attendancePresent, before + 1);
  });

  test('borrowAsset decrements stock and returnAsset restores it', () {
    final initial = state.inventory.firstWhere((item) => item.code == 'IN-04');
    state.borrowAsset('IN-04', 1, borrower: 'Pengurus Test');
    final borrowed = state.inventory.firstWhere((item) => item.code == 'IN-04');
    expect(borrowed.availableUnits, initial.availableUnits - 1);
    expect(borrowed.borrowedUnits, initial.borrowedUnits + 1);

    state.borrowAsset('IN-04', 99);
    expect(state.inventory.firstWhere((item) => item.code == 'IN-04').availableUnits,
        borrowed.availableUnits);

    state.returnAsset('IN-04');
    final returned = state.inventory.firstWhere((item) => item.code == 'IN-04');
    expect(returned.availableUnits, initial.availableUnits);
    expect(returned.borrowedUnits, initial.borrowedUnits);
  });

  test('dues payment transitions are reflected in state', () {
    state.markDuesPaid('Rizky Ramadhan');
    expect(
      state.duesList.firstWhere((member) => member.name == 'Rizky Ramadhan').status,
      'Lunas',
    );

    state.verifyDuesPayment('Nabila Putri');
    expect(
      state.duesList.firstWhere((member) => member.name == 'Nabila Putri').status,
      'Lunas',
    );
  });

  test('center event metrics are available for detail screen', () {
    final event = state.events.firstWhere((item) => item.id == 'EV-LDKM');
    expect(event.capacity, greaterThan(0));
    expect(event.registered, lessThanOrEqualTo(event.capacity));
    expect(event.budgetTarget, greaterThan(0));
  });
}
