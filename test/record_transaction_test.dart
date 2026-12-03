import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:orvian/core/state/app_state.dart';
import 'package:orvian/features/kas/screens/record_transaction_screen.dart';

void main() {
  testWidgets('empty transaction amount is rejected', (tester) async {
    final state = AppState();
    final before = state.transactions.length;

    await tester.pumpWidget(const MaterialApp(home: RecordTransactionScreen()));
    await tester.pumpAndSettle();

    final submit = find.text('Simpan & Bukukan Transaksi');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(state.transactions.length, before);
    expect(find.text('Masukkan nominal lebih dari Rp 0.'), findsOneWidget);
  });
}
