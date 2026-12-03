import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orvian/core/state/app_state.dart';
import 'package:orvian/features/event/screens/event_detail_screen.dart';

void main() {
  testWidgets('event detail renders dynamic participant and budget metrics', (tester) async {
    final event = AppState().events.firstWhere((item) => item.id == 'EV-LDKM');

    await tester.pumpWidget(MaterialApp(home: EventDetailScreen(event: event)));
    await tester.pumpAndSettle();

    expect(find.text('Peserta Terdaftar'), findsOneWidget);
    expect(find.textContaining('Kuota terisi'), findsOneWidget);
    expect(find.textContaining('target'), findsOneWidget);
  });
}
