import 'package:dea/core/constants/app_constants.dart';
import 'package:intl/intl.dart';

/// Represents a normalized 7-day budget week [start, endExclusive).
class WeekPeriod {
  const WeekPeriod({
    required this.start,
    required this.endInclusive,
    required this.endExclusive,
    required this.weekKey,
  });

  /// Midnight on the first day of the week (default Monday 00:00:00).
  final DateTime start;

  /// Midnight on the final day of the week (default Sunday 00:00:00).
  final DateTime endInclusive;

  /// Midnight on the day after [endInclusive] (next Monday 00:00:00).
  final DateTime endExclusive;

  /// Canonical ISO key `YYYY-MM-DD` of [start]. Safe across month and year transitions.
  final String weekKey;

  bool contains(DateTime dateTime) {
    return !dateTime.isBefore(start) && dateTime.isBefore(endExclusive);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is WeekPeriod && other.weekKey == weekKey && other.start == start;
  }

  @override
  int get hashCode => Object.hash(weekKey, start);

  @override
  String toString() => 'WeekPeriod($weekKey)';
}

/// Calendar-safe date and Monday-to-Sunday weekly boundary calculations.
///
/// Uses `DateTime(year, month, day + delta)` rather than `Duration(days: delta)`
/// so calendar boundaries stay exact across month-end, year-end, leap-year,
/// and daylight-saving transitions.
class WeekDateUtils {
  WeekDateUtils._();

  static final DateFormat _dayMonthFormat = DateFormat('d MMM');
  static final DateFormat _dayMonthYearFormat = DateFormat('d MMM yyyy');
  static final DateFormat _dayOnlyFormat = DateFormat('d');

  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static DateTime endOfDayExclusive(DateTime date) {
    return DateTime(date.year, date.month, date.day + 1);
  }

  static DateTime startOfMonth(DateTime date) {
    return DateTime(date.year, date.month, 1);
  }

  static DateTime endOfMonthExclusive(DateTime date) {
    return DateTime(date.year, date.month + 1, 1);
  }

  static String isoDateKey(DateTime date) {
    final d = startOfDay(date);
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  /// Parses `YYYY-MM-DD` strictly into local midnight [DateTime], or returns null.
  static DateTime? tryParseIsoDateKey(String raw) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(raw.trim());
    if (match == null) {
      return null;
    }
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final parsed = DateTime(year, month, day);
    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      return null;
    }
    return parsed;
  }

  /// Computes the [WeekPeriod] containing [date], defaulting to Monday–Sunday.
  static WeekPeriod weekPeriodFor(
    DateTime date, {
    int weekStartDay = AppConstants.defaultWeekStartDay,
  }) {
    final normalizedStart =
        (weekStartDay >= DateTime.monday && weekStartDay <= DateTime.sunday)
        ? weekStartDay
        : AppConstants.defaultWeekStartDay;

    final dayMidnight = startOfDay(date);
    final delta = (dayMidnight.weekday - normalizedStart + 7) % 7;
    final start = DateTime(
      dayMidnight.year,
      dayMidnight.month,
      dayMidnight.day - delta,
    );
    final endInclusive = DateTime(start.year, start.month, start.day + 6);
    final endExclusive = DateTime(start.year, start.month, start.day + 7);

    return WeekPeriod(
      start: start,
      endInclusive: endInclusive,
      endExclusive: endExclusive,
      weekKey: isoDateKey(start),
    );
  }

  static WeekPeriod previousWeek(
    WeekPeriod period, {
    int weekStartDay = AppConstants.defaultWeekStartDay,
  }) {
    final prevDay = DateTime(
      period.start.year,
      period.start.month,
      period.start.day - 1,
    );
    return weekPeriodFor(prevDay, weekStartDay: weekStartDay);
  }

  static WeekPeriod nextWeek(
    WeekPeriod period, {
    int weekStartDay = AppConstants.defaultWeekStartDay,
  }) {
    return weekPeriodFor(period.endExclusive, weekStartDay: weekStartDay);
  }

  /// Returns all 7 days [0..6] at midnight within [period].
  static List<DateTime> daysOfWeek(WeekPeriod period) {
    return List<DateTime>.generate(
      7,
      (index) => DateTime(
        period.start.year,
        period.start.month,
        period.start.day + index,
      ),
    );
  }

  /// Lists [WeekPeriod] entries chronologically (newest first) covering [earliest]..[latest].
  static List<WeekPeriod> weeksDescending({
    required DateTime earliest,
    required DateTime latest,
    int weekStartDay = AppConstants.defaultWeekStartDay,
  }) {
    final firstPeriod = weekPeriodFor(earliest, weekStartDay: weekStartDay);
    var cursor = weekPeriodFor(latest, weekStartDay: weekStartDay);
    if (cursor.start.isBefore(firstPeriod.start)) {
      return [cursor];
    }

    final result = <WeekPeriod>[];
    while (!cursor.start.isBefore(firstPeriod.start)) {
      result.add(cursor);
      cursor = previousWeek(cursor, weekStartDay: weekStartDay);
    }
    return result;
  }

  /// Returns elapsed days (1..7) and remaining days (0..6 or 1..7 inclusive of today).
  static ({int elapsedDays, int remainingDaysIncludingToday}) weekProgressDays(
    WeekPeriod period,
    DateTime referenceDate,
  ) {
    final refDay = startOfDay(referenceDate);
    if (refDay.isBefore(period.start)) {
      return (elapsedDays: 0, remainingDaysIncludingToday: 7);
    }
    if (!refDay.isBefore(period.endExclusive)) {
      return (elapsedDays: 7, remainingDaysIncludingToday: 0);
    }

    final daysSinceStart = calendarDayDifference(period.start, refDay);
    final elapsed = (daysSinceStart + 1).clamp(1, 7);
    final remaining = (7 - daysSinceStart).clamp(1, 7);
    return (elapsedDays: elapsed, remainingDaysIncludingToday: remaining);
  }

  /// Exact integer calendar-day difference without DST rounding issues.
  static int calendarDayDifference(DateTime from, DateTime to) {
    final a = DateTime.utc(from.year, from.month, from.day);
    final b = DateTime.utc(to.year, to.month, to.day);
    return b.difference(a).inDays;
  }

  /// Human-readable range label handling same-month, cross-month, and cross-year spans.
  static String formatWeekRange(WeekPeriod period) {
    final s = period.start;
    final e = period.endInclusive;
    if (s.year != e.year) {
      return '${_dayMonthYearFormat.format(s)} – ${_dayMonthYearFormat.format(e)}';
    }
    if (s.month != e.month) {
      return '${_dayMonthFormat.format(s)} – ${_dayMonthYearFormat.format(e)}';
    }
    return '${_dayOnlyFormat.format(s)} – ${_dayMonthYearFormat.format(e)}';
  }
}
