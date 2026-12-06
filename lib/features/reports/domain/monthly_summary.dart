import '../../transactions/domain/transaction.dart';

/// Aggregates for one month, computed from actual transactions only.
///
/// Transfers and withdrawals move money between pockets; they are never
/// counted as household expenses or income. Adjustments are excluded too.
class MonthlySummary {
  MonthlySummary._();

  int totalExpenses = 0;
  int totalIncoming = 0;
  final Map<String, int> takenByProfile = {};
  final Map<String, int> expensesByProfile = {};
  final Map<String?, int> expensesByCategory = {};
  final Map<PaymentMethod?, int> expensesByMethod = {};
  final Map<String, int> expensesByAccount = {};
  int scheduledExpenses = 0;
  int occasionalExpenses = 0;

  /// Net change per account over the month (all types, incl. transfers).
  final Map<String, int> balanceChangeByAccount = {};

  factory MonthlySummary.from(Iterable<Txn> txns) {
    final s = MonthlySummary._();
    void add<K>(Map<K, int> m, K k, int v) =>
        m.update(k, (x) => x + v, ifAbsent: () => v);

    for (final t in txns) {
      t.balanceDeltas.forEach(
        (acc, d) => add(s.balanceChangeByAccount, acc, d),
      );
      switch (t.type) {
        case TxType.expense:
          s.totalExpenses += t.amountMinor;
          add(s.expensesByProfile, t.profileId, t.amountMinor);
          add(s.expensesByCategory, t.categoryId, t.amountMinor);
          add(s.expensesByMethod, t.paymentMethod, t.amountMinor);
          add(s.expensesByAccount, t.accountId, t.amountMinor);
          if (t.source == TxSource.recurring) {
            s.scheduledExpenses += t.amountMinor;
          } else {
            s.occasionalExpenses += t.amountMinor;
          }
        case TxType.deposit:
          s.totalIncoming += t.amountMinor;
        case TxType.withdrawal:
          add(s.takenByProfile, t.profileId, t.amountMinor);
        case TxType.transfer:
        case TxType.adjustment:
          break;
      }
    }
    return s;
  }
}
