import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orvian/core/state/app_state.dart';
import 'package:orvian/features/event/screens/create_event_screen.dart';

void main() {
  testWidgets('create event rejects an empty title', (tester) async {
    final state = AppState();
    final before = state.events.length;

    await tester.pumpWidget(const MaterialApp(home: CreateEventScreen()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '');
    final submit = find.widgetWithText(ElevatedButton, 'Buat event');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(state.events.length, before);
    expect(find.text('Judul event wajib diisi.'), findsOneWidget);
  });
}
