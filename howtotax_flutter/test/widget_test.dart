import 'package:flutter_test/flutter_test.dart';
import 'package:howtotax_flutter/main.dart';

void main() {
  testWidgets('App should display cover screen initially', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const HowToTaxApp());

    // Verify that the cover screen is displayed
    expect(find.text('HOW'), findsOneWidget);
    expect(find.text('TO'), findsOneWidget);
    expect(find.text('TAX?'), findsOneWidget);
    expect(find.text('เริ่มเลย'), findsOneWidget);
  });
}
