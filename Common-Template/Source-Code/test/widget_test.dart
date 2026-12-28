import 'package:dea/app/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('DeaApp renders architecture bootstrap shell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const DeaApp());

    expect(find.text('DEA – Daily Expense Assistant'), findsOneWidget);
    expect(find.text('Weekly Spending Limit & Habit Tracker'), findsOneWidget);
  });
}
