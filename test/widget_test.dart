import 'package:flutter_test/flutter_test.dart';
import 'package:orvian/main.dart';

void main() {
  testWidgets('ORVIAN App smoke test - renders login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const OrvianApp());
    await tester.pumpAndSettle();

    // Verify ORVIAN title renders on login screen
    expect(find.text('ORVIAN'), findsOneWidget);
    expect(find.text('Masuk ke Dashboard'), findsOneWidget);
  });
}
