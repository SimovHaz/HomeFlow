import 'package:intl/intl.dart';

/// Amounts are stored as integer minor units (cents) to avoid float drift.
abstract final class Money {
  static String format(int amountMinor, String currencyCode) {
    return NumberFormat.simpleCurrency(name: currencyCode)
        .format(amountMinor / 100);
  }

  /// Parses user input like "12", "12.5", "12,50" into minor units.
  /// Returns null for invalid or non-positive input.
  static int? parseMinor(String input) {
    final normalized = input.trim().replaceAll(' ', '').replaceAll(',', '.');
    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(normalized)) return null;
    final parts = normalized.split('.');
    final whole = int.parse(parts[0]);
    final fraction = parts.length > 1
        ? int.parse(parts[1].padRight(2, '0'))
        : 0;
    final minor = whole * 100 + fraction;
    return minor > 0 ? minor : null;
  }
}
