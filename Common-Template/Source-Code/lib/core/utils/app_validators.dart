import 'package:dea/core/constants/app_constants.dart';
import 'package:dea/core/utils/currency_formatter.dart';

/// Input validation helpers shared across expense, budget, category, and recurring forms.
class AppValidators {
  AppValidators._();

  static String? validateExpenseAmount(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return 'Enter an amount in INR';
    }
    final paise = CurrencyFormatter.tryParseToPaise(raw);
    if (paise == null) {
      return 'Enter a valid amount (up to 2 decimal places)';
    }
    if (paise <= 0) {
      return 'Amount must be greater than ₹0';
    }
    if (paise > AppConstants.maxAmountPaise) {
      return 'Amount cannot exceed ${CurrencyFormatter.formatPaise(AppConstants.maxAmountPaise)}';
    }
    return null;
  }

  static String? validateWeeklyBudget(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return 'Enter a weekly spending limit';
    }
    final paise = CurrencyFormatter.tryParseToPaise(raw);
    if (paise == null) {
      return 'Enter a valid INR limit (up to 2 decimals)';
    }
    if (paise <= 0) {
      return 'Weekly limit must be greater than ₹0';
    }
    if (paise > AppConstants.maxAmountPaise) {
      return 'Limit cannot exceed ${CurrencyFormatter.formatPaise(AppConstants.maxAmountPaise)}';
    }
    return null;
  }

  static String? validateDailyBudget(
    String? raw, {
    int? weeklyLimitPaise,
    bool allowEmpty = true,
  }) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return allowEmpty ? null : 'Enter a daily spending limit';
    }
    final paise = CurrencyFormatter.tryParseToPaise(trimmed);
    if (paise == null) {
      return 'Enter a valid daily limit (up to 2 decimals)';
    }
    if (paise <= 0) {
      return 'Daily limit must be greater than ₹0';
    }
    if (paise > AppConstants.maxAmountPaise) {
      return 'Daily limit cannot exceed ${CurrencyFormatter.formatPaise(AppConstants.maxAmountPaise)}';
    }
    if (weeklyLimitPaise != null &&
        weeklyLimitPaise > 0 &&
        paise > weeklyLimitPaise) {
      return 'Daily limit cannot exceed weekly limit (${CurrencyFormatter.formatPaise(weeklyLimitPaise)})';
    }
    return null;
  }

  static String? validateRequiredTitle(
    String? raw, {
    String fieldName = 'Title',
    int maxLength = 80,
  }) {
    final value = raw?.trim() ?? '';
    if (value.isEmpty) {
      return '$fieldName is required';
    }
    if (value.length > maxLength) {
      return '$fieldName must be at most $maxLength characters';
    }
    return null;
  }

  static String? validateOptionalNotes(String? raw, {int maxLength = 240}) {
    final value = raw?.trim() ?? '';
    if (value.length > maxLength) {
      return 'Notes must be at most $maxLength characters';
    }
    return null;
  }
}
