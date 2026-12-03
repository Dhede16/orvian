import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orvian/core/models/app_models.dart';
import 'package:orvian/core/state/app_state.dart';
import 'package:orvian/features/operasional/screens/loan_form_screen.dart';

void main() {
  testWidgets('submitting a loan reduces available stock', (tester) async {
    final state = AppState();
    const asset = InventoryItem(
      code: 'IN-LOAN-01',
      name: 'Proyektor Uji',
      category: 'Elektronik',
      totalUnits: 3,
      availableUnits: 3,
      condition: 'Baik',
      location: 'Gudang',
    );
    state.addInventoryItem(asset);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const LoanFormScreen(initialAsset: asset)),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final agreement = find.byType(CheckboxListTile).last;
    await tester.ensureVisible(agreement);
    await tester.tap(agreement);
    await tester.pumpAndSettle();

    final submit = find.text('Ajukan & Cetak Bukti Pinjam');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(
      state.inventory.firstWhere((item) => item.code == 'IN-LOAN-01').availableUnits,
      2,
    );
  });
}
