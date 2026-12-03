import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orvian/core/models/app_models.dart';
import 'package:orvian/core/state/app_state.dart';
import 'package:orvian/features/operasional/screens/loan_form_screen.dart';

void main() {
  testWidgets('a missing preselected asset is not replaced silently', (tester) async {
    final state = AppState();
    const availableAsset = InventoryItem(
      code: 'IN-LOAN-02',
      name: 'Kamera Uji',
      category: 'Elektronik',
      totalUnits: 1,
      availableUnits: 1,
      condition: 'Baik',
      location: 'Gudang',
    );
    const missingAsset = InventoryItem(
      code: 'IN-LOAN-MISSING',
      name: 'Aset yang sudah dihapus',
      category: 'Elektronik',
      totalUnits: 1,
      availableUnits: 1,
      condition: 'Baik',
      location: 'Gudang',
    );
    state.addInventoryItem(availableAsset);

    await tester.pumpWidget(
      const MaterialApp(home: LoanFormScreen(initialAsset: missingAsset)),
    );

    expect(find.text('Aset tidak ditemukan'), findsOneWidget);
  });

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

    await tester.enterText(find.byType(TextField).first, 'Pengurus Uji');
    final agreement = find.byType(CheckboxListTile).last;
    await tester.ensureVisible(agreement);
    await tester.tap(agreement);
    await tester.pumpAndSettle();

    final submit = find.text('Ajukan peminjaman');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(
      state.inventory.firstWhere((item) => item.code == 'IN-LOAN-01').availableUnits,
      2,
    );
  });
}
