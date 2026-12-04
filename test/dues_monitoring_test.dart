import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:orvian/core/models/app_models.dart';
import 'package:orvian/core/state/app_state.dart';
import 'package:orvian/features/kas/screens/dues_monitoring_screen.dart';

void main() {
  testWidgets('bendahara can record a dues payment', (tester) async {
    await initializeDateFormatting('id_ID');
    final state = AppState();
    state.currentUser = state.currentUser.copyWith(role: 'Bendahara');
    state.duesList = [
      const MemberDues(
        name: 'Test Anggota',
        division: 'PSDM',
        unpaidMonths: 1,
        amount: 25000,
        status: 'Menunggak',
      ),
    ];

    await tester.pumpWidget(const MaterialApp(home: DuesMonitoringScreen()));
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Catat Bayar'));
    await tester.pump();

    expect(state.duesList.single.status, 'Lunas');
    expect(
      find.text('Pembayaran kas Test Anggota berhasil dibukukan!'),
      findsOneWidget,
    );
  });
}
