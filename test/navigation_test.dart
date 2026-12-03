import 'package:flutter_test/flutter_test.dart';
import 'package:orvian/main.dart';

void main() {
  testWidgets('login leads to dashboard and all four tabs render', (tester) async {
    await tester.pumpWidget(const OrvianApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kode Undangan'));
    await tester.pumpAndSettle();
    expect(find.text('Kode Undangan Organisasi'), findsOneWidget);
    await tester.tap(find.text('Masuk Akun'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Masuk ke Dashboard'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Masuk ke Dashboard'));
    await tester.pumpAndSettle();

    expect(find.text('TOTAL SALDO KAS AKTIF'), findsOneWidget);

    await tester.tap(find.text('Event'));
    await tester.pumpAndSettle();
    expect(find.text('Manajemen Event'), findsOneWidget);

    await tester.tap(find.text('Kas'));
    await tester.pumpAndSettle();
    expect(find.text('Laporan Kas'), findsOneWidget);

    await tester.tap(find.text('Operasional'));
    await tester.pumpAndSettle();
    expect(find.text('Presensi & Absensi'), findsWidgets);

    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();
    expect(find.text('TOTAL SALDO KAS AKTIF'), findsOneWidget);
  });
}
