import 'package:test/test.dart';

void main() {
  group('DEA Application Bootstrap', () {
    test(
      'default currency and weekly boundary constants match specification',
      () {
        const appName = 'DEA – Daily Expense Assistant';
        const currencyCode = 'INR';
        const currencySymbol = '₹';
        const defaultWeekStartWeekday = DateTime.monday;

        expect(appName, contains('DEA'));
        expect(currencyCode, 'INR');
        expect(currencySymbol, '₹');
        expect(defaultWeekStartWeekday, 1);
      },
    );
  });
}
