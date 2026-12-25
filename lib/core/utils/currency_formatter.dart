import 'package:intl/intl.dart';

class CurrencyFormatter {
  /// Global default currency symbol synced with `currencySymbolProvider`.
  static String defaultSymbol = '₹';

  static String format(
    double amount, {
    String? symbol,
    bool showSign = false,
    bool compact = false,
    int decimalDigits = 2,
  }) {
    final activeSymbol = symbol ?? defaultSymbol;
    if (compact) {
      return formatCompact(amount, symbol: activeSymbol);
    }

    final absAmount = amount.abs();
    final locale = activeSymbol == '₹' ? 'en_IN' : 'en_US';
    final formatter = NumberFormat.currency(
      locale: locale,
      symbol: '',
      decimalDigits: decimalDigits,
    );

    String formattedNumber = formatter.format(absAmount).trim();

    // Trim trailing .00 for cleaner look when zero cents
    if (formattedNumber.endsWith('.00')) {
      formattedNumber = formattedNumber.substring(0, formattedNumber.length - 3);
    }

    if (showSign) {
      if (amount > 0) {
        return '+$activeSymbol$formattedNumber';
      } else if (amount < 0) {
        return '-$activeSymbol$formattedNumber';
      }
    }

    if (amount < 0) {
      return '-$activeSymbol$formattedNumber';
    }
    return '$activeSymbol$formattedNumber';
  }

  static String formatCompact(double amount, {String? symbol}) {
    final activeSymbol = symbol ?? defaultSymbol;
    final isNegative = amount < 0;
    final abs = amount.abs();
    final isInr = activeSymbol == '₹';

    String formatted;
    if (isInr && abs >= 10000000) {
      formatted = '${(abs / 10000000).toStringAsFixed(2)}Cr';
    } else if (isInr && abs >= 100000) {
      formatted = '${(abs / 100000).toStringAsFixed(2)}L';
    } else if (!isInr && abs >= 1000000000) {
      formatted = '${(abs / 1000000000).toStringAsFixed(2)}B';
    } else if (!isInr && abs >= 1000000) {
      formatted = '${(abs / 1000000).toStringAsFixed(2)}M';
    } else if (abs >= 1000) {
      formatted = '${(abs / 1000).toStringAsFixed(1)}k';
    } else {
      formatted = abs.toStringAsFixed(0);
    }
    return '${isNegative ? '-' : ''}$activeSymbol$formatted';
  }
}
