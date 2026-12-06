import '../../../core/firestore/json.dart';
import '../../transactions/domain/transaction.dart';

enum FrequencyUnit { week, month, year }

class Frequency {
  const Frequency(this.unit, [this.interval = 1]) : assert(interval > 0);

  final FrequencyUnit unit;
  final int interval;

  static const monthly = Frequency(FrequencyUnit.month);

  /// The [n]th occurrence (0-based) of a schedule starting on [start].
  /// Monthly/yearly schedules keep the start day, clamped to the month's end
  /// (Jan 31 → Feb 28 → Mar 31), so they never drift.
  DateTime occurrence(DateTime start, int n) {
    final s = DateTime(start.year, start.month, start.day);
    switch (unit) {
      case FrequencyUnit.week:
        return DateTime(s.year, s.month, s.day + 7 * interval * n);
      case FrequencyUnit.month:
        return _clamped(s.year, s.month + interval * n, s.day);
      case FrequencyUnit.year:
        return _clamped(s.year + interval * n, s.month, s.day);
    }
  }

  static DateTime _clamped(int year, int month, int day) {
    final lastDay = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, day > lastDay ? lastDay : day);
  }

  Json toJson() => {'unit': unit.name, 'interval': interval};

  factory Frequency.fromJson(Json? json) => Frequency(
    readEnum(FrequencyUnit.values, json?['unit'], FrequencyUnit.month),
    readInt(json?['interval'], 1),
  );
}

/// `ended` = the schedule passed its end date.
enum RecurringStatus { active, paused, cancelled, ended }

/// `households/{hid}/recurringPayments/{id}`: the configuration of a
/// scheduled entry. Any kind: a bill (expense), a salary (income) or a
/// regular move between accounts (transfer).
///
/// The amount is not stored here as the source of truth; it lives in
/// [RecurringVersion]s. [currentAmountMinor] is a denormalised copy for lists.
class RecurringPayment {
  const RecurringPayment({
    required this.id,
    required this.name,
    required this.accountId,
    required this.profileId,
    required this.startDate,
    required this.frequency,
    required this.nextDueDate,
    required this.currentAmountMinor,
    this.type = TxType.expense,
    this.toAccountId,
    this.categoryId,
    this.endDate,
    this.autoRecord = true,
    this.status = RecurringStatus.active,
  });

  final String id;
  final String name;

  /// [TxType.expense], [TxType.income] or [TxType.transfer].
  final TxType type;
  final String? categoryId;
  final String accountId;

  /// Destination of a scheduled move.
  final String? toAccountId;

  /// Responsible parent.
  final String profileId;
  final DateTime startDate;
  final Frequency frequency;
  final DateTime nextDueDate;
  final DateTime? endDate;

  /// true ("fixed amount"): the app records the transaction on (or after)
  /// the due date.
  /// false ("amount varies"): it shows up as "to confirm" with the expected
  /// amount, and a parent confirms it with the real amount.
  final bool autoRecord;
  final RecurringStatus status;
  final int currentAmountMinor;

  /// Due dates in [from, to] (inclusive), honouring [endDate].
  Iterable<DateTime> occurrencesBetween(DateTime from, DateTime to) sync* {
    for (var n = 0; ; n++) {
      final d = frequency.occurrence(startDate, n);
      if (d.isAfter(to) || (endDate != null && d.isAfter(endDate!))) return;
      if (!d.isBefore(from)) yield d;
    }
  }

  /// First scheduled date on or after [date], or null past [endDate].
  DateTime? firstOccurrenceOnOrAfter(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    for (var n = 0; ; n++) {
      final d = frequency.occurrence(startDate, n);
      if (endDate != null && d.isAfter(endDate!)) return null;
      if (!d.isBefore(day)) return d;
    }
  }

  /// First scheduled date strictly after [date], or null past [endDate].
  DateTime? occurrenceAfter(DateTime date) =>
      firstOccurrenceOnOrAfter(DateTime(date.year, date.month, date.day + 1));

  RecurringPayment copyWith({
    String? name,
    TxType? type,
    String? Function()? toAccountId,
    String? Function()? categoryId,
    String? accountId,
    String? profileId,
    DateTime? startDate,
    Frequency? frequency,
    DateTime? nextDueDate,
    DateTime? Function()? endDate,
    bool? autoRecord,
    RecurringStatus? status,
    int? currentAmountMinor,
  }) => RecurringPayment(
    id: id,
    name: name ?? this.name,
    type: type ?? this.type,
    toAccountId: toAccountId != null ? toAccountId() : this.toAccountId,
    categoryId: categoryId != null ? categoryId() : this.categoryId,
    accountId: accountId ?? this.accountId,
    profileId: profileId ?? this.profileId,
    startDate: startDate ?? this.startDate,
    frequency: frequency ?? this.frequency,
    nextDueDate: nextDueDate ?? this.nextDueDate,
    endDate: endDate != null ? endDate() : this.endDate,
    autoRecord: autoRecord ?? this.autoRecord,
    status: status ?? this.status,
    currentAmountMinor: currentAmountMinor ?? this.currentAmountMinor,
  );

  Json toJson() => {
    'name': name,
    'type': type.name,
    'categoryId': categoryId,
    'accountId': accountId,
    'toAccountId': toAccountId,
    'profileId': profileId,
    'startDate': writeDate(startDate),
    'frequency': frequency.toJson(),
    'nextDueDate': writeDate(nextDueDate),
    'endDate': writeDate(endDate),
    'autoRecord': autoRecord,
    'status': status.name,
    'currentAmountMinor': currentAmountMinor,
  };

  factory RecurringPayment.fromJson(String id, Json json) => RecurringPayment(
    id: id,
    name: json['name'] as String? ?? '',
    type: readEnum(
      const [TxType.expense, TxType.income, TxType.transfer],
      json['type'],
      TxType.expense,
    ),
    categoryId: json['categoryId'] as String?,
    accountId: json['accountId'] as String? ?? '',
    toAccountId: json['toAccountId'] as String?,
    profileId: json['profileId'] as String? ?? '',
    startDate: readDate(json['startDate']) ?? DateTime(1970),
    frequency: Frequency.fromJson(json['frequency'] as Json?),
    nextDueDate: readDate(json['nextDueDate']) ?? DateTime(1970),
    endDate: readDate(json['endDate']),
    autoRecord: json['autoRecord'] as bool? ?? true,
    status: readEnum(
      RecurringStatus.values,
      json['status'],
      RecurringStatus.active,
    ),
    currentAmountMinor: readInt(json['currentAmountMinor']),
  );
}

/// `recurringPayments/{rid}/versions/{id}`: an amount effective from a date.
/// Append-only, so the history of price changes is kept.
class RecurringVersion {
  const RecurringVersion({
    required this.id,
    required this.amountMinor,
    required this.effectiveFrom,
  });

  final String id;
  final int amountMinor;
  final DateTime effectiveFrom;

  Json toJson() => {
    'amountMinor': amountMinor,
    'effectiveFrom': writeDate(effectiveFrom),
  };

  factory RecurringVersion.fromJson(String id, Json json) => RecurringVersion(
    id: id,
    amountMinor: readInt(json['amountMinor']),
    effectiveFrom: readDate(json['effectiveFrom']) ?? DateTime(1970),
  );
}

/// The amount due on [date]: the latest version effective on or before it.
/// Returns null if no version applies yet.
int? amountOn(DateTime date, Iterable<RecurringVersion> versions) {
  RecurringVersion? best;
  for (final v in versions) {
    if (v.effectiveFrom.isAfter(date)) continue;
    if (best == null || v.effectiveFrom.isAfter(best.effectiveFrom)) best = v;
  }
  return best?.amountMinor;
}

/// Deterministic transaction id for one occurrence. Writing with `create`
/// semantics on this id makes generation idempotent: a retried or concurrent
/// run can't record the same occurrence twice.
String occurrenceTxnId(String recurringPaymentId, DateTime dueDate) {
  String two(int v) => v.toString().padLeft(2, '0');
  return 'rec_${recurringPaymentId}_'
      '${dueDate.year}${two(dueDate.month)}${two(dueDate.day)}';
}
