import 'package:intl/intl.dart';

/// Amounts are stored as integer minor units (cents) to avoid float drift.
abstract final class Money {
  static String format(int amountMinor, String currencyCode) {
    final f = NumberFormat.simpleCurrency(name: currencyCode);
    // Whole amounts read better without ",00" in a timeline.
    if (amountMinor % 100 == 0) {
      return NumberFormat.simpleCurrency(
        name: currencyCode,
        decimalDigits: 0,
      ).format(amountMinor ~/ 100);
    }
    return f.format(amountMinor / 100);
  }

  /// Like [format] but always with a leading sign ("+" or "−").
  static String formatSigned(int amountMinor, String currencyCode) {
    final s = format(amountMinor.abs(), currencyCode);
    if (amountMinor == 0) return s;
    return amountMinor > 0 ? '+$s' : '−$s';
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

  /// Like [parseMinor] but allows a leading "-" and zero.
  static int? parseSignedMinor(String input) {
    final t = input.trim();
    final negative = t.startsWith('-') || t.startsWith('−');
    final body = negative ? t.substring(1) : t;
    if (body.trim() == '0' || body.trim() == '0,00' || body.trim() == '0.00') {
      return 0;
    }
    final v = parseMinor(body);
    if (v == null) return null;
    return negative ? -v : v;
  }

  /// Minor units to an editable string, e.g. 1250 → "12,50", 2000 → "20".
  static String toInput(int amountMinor, {String decimalSeparator = ','}) {
    final whole = amountMinor ~/ 100;
    final cents = amountMinor % 100;
    if (cents == 0) return '$whole';
    return '$whole$decimalSeparator${cents.toString().padLeft(2, '0')}';
  }
}
