import '../../transactions/domain/transaction.dart';

/// Aggregates for one month, computed from actual transactions only.
///
/// Moves between accounts are never counted as spending or income, and
/// balance fixes are excluded too. Refunds (income in the Refund category)
/// reduce spending in the category they're for, instead of counting as
/// income.
class MonthlySummary {
  MonthlySummary._();

  /// Spending net of refunds.
  int totalExpenses = 0;

  /// Income, refunds excluded.
  int totalIncoming = 0;
  int totalRefunds = 0;

  /// Money a parent moved out of a shared (or the other parent's) account
  /// into one of their own accounts, e.g. cash from the joint account.
  final Map<String, int> takenByProfile = {};
  final Map<String, int> expensesByProfile = {};
  final Map<String?, int> expensesByCategory = {};
  final Map<String?, int> incomeByCategory = {};
  final Map<String, int> incomeByProfile = {};
  final Map<PaymentMethod?, int> expensesByMethod = {};
  final Map<String, int> expensesByAccount = {};
  int scheduledExpenses = 0;
  int occasionalExpenses = 0;

  /// Net change per account over the month (all types, incl. moves).
  final Map<String, int> balanceChangeByAccount = {};

  /// What's left: income minus spending.
  int get net => totalIncoming - totalExpenses;

  /// [accountOwners]: account id to owning profile id (null when shared),
  /// used to work out money taken by each parent.
  factory MonthlySummary.from(
    Iterable<Txn> txns, {
    Map<String, String?> accountOwners = const {},
  }) {
    final s = MonthlySummary._();
    void add<K>(Map<K, int> m, K k, int v) {
      final r = (m[k] ?? 0) + v;
      if (r == 0) {
        m.remove(k);
      } else {
        m[k] = r;
      }
    }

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
        case TxType.income when t.isRefund:
          s.totalRefunds += t.amountMinor;
          s.totalExpenses -= t.amountMinor;
          s.occasionalExpenses -= t.amountMinor;
          add(s.expensesByProfile, t.profileId, -t.amountMinor);
          add(
            s.expensesByCategory,
            t.refundForCategoryId ?? refundCategoryId,
            -t.amountMinor,
          );
        case TxType.income:
          s.totalIncoming += t.amountMinor;
          add(s.incomeByCategory, t.categoryId, t.amountMinor);
          add(s.incomeByProfile, t.profileId, t.amountMinor);
        case TxType.transfer:
          final to = t.toAccountId;
          final taker = to == null ? null : accountOwners[to];
          if (taker != null && accountOwners[t.accountId] != taker) {
            add(s.takenByProfile, taker, t.amountMinor);
          }
        case TxType.adjustment:
          break;
      }
    }
    return s;
  }
}
