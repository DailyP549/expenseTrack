import 'package:dea/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('DeaBootstrapApp renders initial Material 3 shell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const DeaBootstrapApp());

    expect(find.text('DEA – Daily Expense Assistant'), findsOneWidget);
    expect(find.text('DEA – Weekly Spending Limit'), findsOneWidget);
  });
}
