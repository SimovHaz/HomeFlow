import '../../../core/utils/dates.dart';
import 'transaction.dart';

/// Timeline filters. Null fields mean "all".
class TxFilter {
  const TxFilter({this.profileId, this.accountId, this.type, this.month});

  final String? profileId;
  final String? accountId;
  final TxType? type;

  /// First day of the month to show; null = most recent entries.
  final DateTime? month;

  bool get isEmpty =>
      profileId == null && accountId == null && type == null && month == null;

  TxFilter copyWith({
    String? Function()? profileId,
    String? Function()? accountId,
    TxType? Function()? type,
    DateTime? Function()? month,
  }) => TxFilter(
    profileId: profileId != null ? profileId() : this.profileId,
    accountId: accountId != null ? accountId() : this.accountId,
    type: type != null ? type() : this.type,
    month: month != null ? month() : this.month,
  );

  bool matches(Txn t) {
    if (profileId != null && t.profileId != profileId) return false;
    if (accountId != null &&
        t.accountId != accountId &&
        t.toAccountId != accountId) {
      return false;
    }
    if (type != null) {
      // Adjustments are shown with "money added" when filtering by type.
      final matchesType =
          t.type == type ||
          (type == TxType.deposit && t.type == TxType.adjustment);
      if (!matchesType) return false;
    }
    if (month != null && !Dates.sameMonth(t.occurredAt, month!)) return false;
    return true;
  }
}

class TxDayGroup {
  const TxDayGroup(this.day, this.txns);

  final DateTime day;
  final List<Txn> txns;
}

/// Groups transactions by calendar day, newest day first, newest first within
/// a day.
List<TxDayGroup> groupByDay(Iterable<Txn> txns) {
  final sorted = txns.toList()
    ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
  final groups = <TxDayGroup>[];
  for (final t in sorted) {
    final d = Dates.day(t.occurredAt);
    if (groups.isEmpty || groups.last.day != d) {
      groups.add(TxDayGroup(d, [t]));
    } else {
      groups.last.txns.add(t);
    }
  }
  return groups;
}
