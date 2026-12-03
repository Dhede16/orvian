import 'package:flutter_test/flutter_test.dart';
import 'package:orvian/main.dart';

void main() {
  testWidgets('demo ketua login leads to dashboard and all four tabs render with empty fallback', (tester) async {
    await tester.pumpWidget(const OrvianApp());
    await tester.pumpAndSettle();

    expect(find.text('Sistem Manajemen Organisasi Mahasiswa'), findsOneWidget);

    await tester.tap(find.text('Kode Undangan'));
    await tester.pumpAndSettle();
    expect(find.text('Kode Undangan Organisasi'), findsOneWidget);
    await tester.tap(find.text('Masuk Akun'));
    await tester.pumpAndSettle();

    final demoKetua = find.text('Demo Ketua');
    await tester.ensureVisible(demoKetua);
    await tester.pumpAndSettle();
    await tester.tap(demoKetua);
    await tester.pumpAndSettle();

    expect(find.text('UKM OLAHRAGA'), findsOneWidget);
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
