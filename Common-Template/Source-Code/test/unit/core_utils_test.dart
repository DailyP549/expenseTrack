import 'package:dea/core/utils/app_validators.dart';
import 'package:dea/core/utils/currency_formatter.dart';
import 'package:dea/core/utils/week_date_utils.dart';
import 'package:test/test.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formats Indian rupees with en_IN grouping and paise', () {
      expect(CurrencyFormatter.formatPaise(0), '₹0');
      expect(CurrencyFormatter.formatPaise(50000), '₹500');
      expect(CurrencyFormatter.formatPaise(125050), '₹1,250.50');
      expect(CurrencyFormatter.formatPaise(12450000), '₹1,24,500');
      expect(CurrencyFormatter.formatPaise(-25000), '-₹250');
    });

    test('formats compact INR figures', () {
      expect(CurrencyFormatter.formatCompactPaise(150000), '₹1.5K');
      expect(CurrencyFormatter.formatCompactPaise(25000000), '₹2.5L');
    });

    test('parses valid and rejects invalid rupee input', () {
      expect(CurrencyFormatter.tryParseToPaise('₹1,250.50'), 125050);
      expect(CurrencyFormatter.tryParseToPaise('500'), 50000);
      expect(CurrencyFormatter.tryParseToPaise('99.9'), 9990);
      expect(CurrencyFormatter.tryParseToPaise('10.123'), isNull);
      expect(CurrencyFormatter.tryParseToPaise('abc'), isNull);
      expect(CurrencyFormatter.tryParseToPaise(''), isNull);
    });
  });

  group('WeekDateUtils', () {
    test('computes Monday-to-Sunday boundaries across year change', () {
      // Thu Dec 31, 2026 belongs to Mon Dec 28, 2026 – Sun Jan 3, 2027.
      final period = WeekDateUtils.weekPeriodFor(DateTime(2026, 12, 31, 23, 59));
      expect(period.start, DateTime(2026, 12, 28));
      expect(period.endInclusive, DateTime(2027, 1, 3));
      expect(period.endExclusive, DateTime(2027, 1, 4));
      expect(period.weekKey, '2026-12-28');
      expect(
        WeekDateUtils.formatWeekRange(period),
        '28 Dec 2026 – 3 Jan 2027',
      );
    });

    test('handles Sunday 23:59:59 vs next Monday 00:00:00 strictly', () {
      final sundayLate = DateTime(2026, 12, 27, 23, 59, 59);
      final mondayEarly = DateTime(2026, 12, 28, 0, 0, 0);

      final sunWeek = WeekDateUtils.weekPeriodFor(sundayLate);
      final monWeek = WeekDateUtils.weekPeriodFor(mondayEarly);

      expect(sunWeek.weekKey, '2026-12-21');
      expect(monWeek.weekKey, '2026-12-28');
      expect(sunWeek.contains(sundayLate), isTrue);
      expect(sunWeek.contains(mondayEarly), isFalse);
      expect(monWeek.contains(mondayEarly), isTrue);
    });

    test('computes elapsed and remaining days in week accurately', () {
      final period = WeekDateUtils.weekPeriodFor(DateTime(2026, 12, 28));
      final mondayProgress = WeekDateUtils.weekProgressDays(
        period,
        DateTime(2026, 12, 28),
      );
      expect(mondayProgress.elapsedDays, 1);
      expect(mondayProgress.remainingDaysIncludingToday, 7);

      final sundayProgress = WeekDateUtils.weekProgressDays(
        period,
        DateTime(2027, 1, 3),
      );
      expect(sundayProgress.elapsedDays, 7);
      expect(sundayProgress.remainingDaysIncludingToday, 1);
    });
  });

  group('AppValidators', () {
    test('rejects invalid, zero, and negative amounts and budgets', () {
      expect(AppValidators.validateExpenseAmount(''), isNotNull);
      expect(AppValidators.validateExpenseAmount('-50'), isNotNull);
      expect(AppValidators.validateExpenseAmount('0'), isNotNull);
      expect(AppValidators.validateExpenseAmount('125.75'), isNull);

      expect(AppValidators.validateWeeklyBudget('-1000'), isNotNull);
      expect(AppValidators.validateWeeklyBudget('0'), isNotNull);
      expect(AppValidators.validateWeeklyBudget('5000'), isNull);

      expect(
        AppValidators.validateDailyBudget('6000', weeklyLimitPaise: 500000),
        isNotNull,
      );
      expect(
        AppValidators.validateDailyBudget('700', weeklyLimitPaise: 500000),
        isNull,
      );
    });
  });
}
