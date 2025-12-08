import 'package:flutter_test/flutter_test.dart';
import 'package:thai_tax_easy/main.dart';

void main() {
  testWidgets('App should display cover screen initially', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const HowToTaxApp());

    // Verify that the cover screen is displayed
    expect(find.text('ภาษีเรื่องง่าย'), findsOneWidget);
    expect(find.text('ใครๆก็เข้าใจ'), findsOneWidget);
    expect(find.text('เริ่มคำนวณภาษี'), findsOneWidget);
  });
}
