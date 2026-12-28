import 'package:dea/core/constants/app_constants.dart';
import 'package:intl/intl.dart';

/// Utilities for exact INR formatting and paise conversion.
///
/// Storing monetary amounts as integer paise avoids IEEE-754 floating point
/// accumulation drift across weekly/monthly summations.
class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _inrWithDecimals = NumberFormat.currency(
    locale: AppConstants.currencyLocale,
    symbol: AppConstants.currencySymbol,
    decimalDigits: 2,
  );

  static final NumberFormat _inrWhole = NumberFormat.currency(
    locale: AppConstants.currencyLocale,
    symbol: AppConstants.currencySymbol,
    decimalDigits: 0,
  );

  /// Formats integer [paise] into Indian-grouped INR string (e.g. `₹1,24,500` or `₹1,250.50`).
  static String formatPaise(
    int paise, {
    bool showZeroDecimals = false,
    bool includeSign = false,
  }) {
    final isNegative = paise < 0;
    final absPaise = paise.abs();
    final rupees = absPaise / 100.0;
    final hasFraction = absPaise % 100 != 0;

    final formatted = (hasFraction || showZeroDecimals)
        ? _inrWithDecimals.format(rupees)
        : _inrWhole.format(rupees);

    if (isNegative) {
      return '-$formatted';
    }
    if (includeSign && paise > 0) {
      return '+$formatted';
    }
    return formatted;
  }

  /// Formats rupees [amount] into INR string.
  static String formatRupees(double amount, {bool showZeroDecimals = false}) {
    return formatPaise(
      (amount * 100).round(),
      showZeroDecimals: showZeroDecimals,
    );
  }

  /// Formats integer [paise] compactly for chart axes & summary badges (e.g. `₹1.2K`, `₹1.5L`).
  static String formatCompactPaise(int paise) {
    final isNegative = paise < 0;
    final rupees = paise.abs() / 100.0;
    final prefix = isNegative ? '-₹' : '₹';

    if (rupees >= 10000000) {
      return '$prefix${_trimTrailingZero((rupees / 10000000).toStringAsFixed(1))}Cr';
    }
    if (rupees >= 100000) {
      return '$prefix${_trimTrailingZero((rupees / 100000).toStringAsFixed(1))}L';
    }
    if (rupees >= 1000) {
      return '$prefix${_trimTrailingZero((rupees / 1000).toStringAsFixed(1))}K';
    }
    return formatPaise(paise);
  }

  /// Parses user rupee input (such as `"1,250.50"` or `"₹500"`) into integer paise.
  /// Returns `null` if invalid or non-numeric.
  static int? tryParseToPaise(String raw) {
    final cleaned = raw
        .trim()
        .replaceAll(AppConstants.currencySymbol, '')
        .replaceAll(',', '')
        .replaceAll(' ', '');

    if (cleaned.isEmpty) {
      return null;
    }

    final validPattern = RegExp(r'^-?\d+(\.\d{1,2})?$');
    if (!validPattern.hasMatch(cleaned)) {
      return null;
    }

    final value = double.tryParse(cleaned);
    if (value == null || !value.isFinite) {
      return null;
    }

    final parts = cleaned.split('.');
    final isNeg = parts[0].startsWith('-');
    final wholeDigits = isNeg ? parts[0].substring(1) : parts[0];
    final whole = int.tryParse(wholeDigits);
    if (whole == null) {
      return null;
    }

    var frac = 0;
    if (parts.length == 2) {
      final padded = parts[1].padRight(2, '0');
      frac = int.tryParse(padded) ?? 0;
    }

    final total = whole * 100 + frac;
    return isNeg ? -total : total;
  }

  /// Formats integer [paise] into plain decimal rupees for edit fields and CSV exports.
  static String toEditableRupeesString(int paise) {
    final absPaise = paise.abs();
    final whole = absPaise ~/ 100;
    final rem = absPaise % 100;
    final sign = paise < 0 ? '-' : '';
    if (rem == 0) {
      return '$sign$whole';
    }
    return '$sign$whole.${rem.toString().padLeft(2, '0')}';
  }

  static String _trimTrailingZero(String value) {
    return value.endsWith('.0') ? value.substring(0, value.length - 2) : value;
  }
}
