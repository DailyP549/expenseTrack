/// Application-wide constants for DEA – Daily Expense Assistant.
class AppConstants {
  const AppConstants._();

  static const String appName = 'DEA – Daily Expense Assistant';
  static const String shortAppName = 'DEA';
  static const String appTagline = 'Weekly Spending Limit & Habit Tracker';
  static const String appVersion = '1.0.0';

  static const String currencyCode = 'INR';
  static const String currencySymbol = '₹';
  static const String currencyLocale = 'en_IN';

  /// Default weekly cycle starts on Monday (1) and ends on Sunday (7).
  static const int defaultWeekStartDay = DateTime.monday;

  /// Maximum single expense / budget entry: ₹1,00,00,000 (1 Crore) in paise.
  static const int maxAmountPaise = 1000000000;

  /// Default budget alert thresholds in percent.
  static const int defaultWarningThresholdPercent = 80;
  static const int defaultCriticalThresholdPercent = 95;
  static const int exceededThresholdPercent = 100;

  static const String databaseFileName = 'dea_expenses.db';
}
