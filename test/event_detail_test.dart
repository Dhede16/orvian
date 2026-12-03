import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orvian/core/models/app_models.dart';
import 'package:orvian/features/event/screens/event_detail_screen.dart';

void main() {
  testWidgets('event detail renders dynamic participant and budget metrics', (tester) async {
    const event = EventItem(
      id: 'EV-TEST-1',
      title: 'LDKM Uji',
      category: 'Divisi PSDM',
      dateText: '22 Nov 2025',
      location: 'Aula FT',
      capacity: 100,
      registered: 40,
      budgetTarget: 10000000,
      budgetRealized: 5000000,
      isPriority: true,
      status: 'Mendatang',
    );

    await tester.pumpWidget(const MaterialApp(home: EventDetailScreen(event: event)));
    await tester.pumpAndSettle();

    expect(find.text('Peserta Terdaftar'), findsOneWidget);
    expect(find.textContaining('Kuota terisi'), findsOneWidget);
    expect(find.textContaining('target'), findsOneWidget);
  });
}
