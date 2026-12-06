/// Calendar helpers. All dates are local.
abstract final class Dates {
  static DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime monthStart(DateTime d) => DateTime(d.year, d.month);

  /// First instant of the month after [d]'s month.
  static DateTime nextMonthStart(DateTime d) => DateTime(d.year, d.month + 1);

  static DateTime addMonths(DateTime month, int n) =>
      DateTime(month.year, month.month + n);

  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool sameMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;
}
