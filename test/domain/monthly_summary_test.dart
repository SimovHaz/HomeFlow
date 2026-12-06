import 'package:flutter_test/flutter_test.dart';
import 'package:homeflow/features/reports/domain/monthly_summary.dart';
import 'package:homeflow/features/transactions/domain/transaction.dart';

void main() {
  Txn t(
    TxType type,
    int amount, {
    String account = 'joint',
    String? to,
    String profile = 'dad',
    String? category,
    PaymentMethod? method,
    TxSource source = TxSource.manual,
  }) => Txn(
    id: '',
    type: type,
    amountMinor: amount,
    accountId: account,
    toAccountId: to,
    profileId: profile,
    categoryId: category,
    paymentMethod: method,
    occurredAt: DateTime(2026, 3, 1),
    createdByUid: 'u',
    source: source,
  );

  test('transfers and withdrawals are not counted as expenses', () {
    final s = MonthlySummary.from([
      t(TxType.deposit, 300000),
      t(TxType.withdrawal, 10000, to: 'dadCash'),
      t(
        TxType.expense,
        2500,
        account: 'dadCash',
        category: 'groceries',
        method: PaymentMethod.cash,
      ),
      t(TxType.transfer, 50000, to: 'savings', profile: 'mom'),
      t(
        TxType.expense,
        3999,
        category: 'subscriptions',
        method: PaymentMethod.bankTransfer,
        source: TxSource.recurring,
        profile: 'mom',
      ),
      t(TxType.adjustment, -100),
    ]);

    expect(s.totalExpenses, 2500 + 3999);
    expect(s.totalIncoming, 300000);
    expect(s.takenByProfile, {'dad': 10000});
    expect(s.expensesByProfile, {'dad': 2500, 'mom': 3999});
    expect(s.expensesByCategory, {'groceries': 2500, 'subscriptions': 3999});
    expect(s.expensesByMethod, {
      PaymentMethod.cash: 2500,
      PaymentMethod.bankTransfer: 3999,
    });
    expect(s.scheduledExpenses, 3999);
    expect(s.occasionalExpenses, 2500);
    expect(s.balanceChangeByAccount, {
      'joint': 300000 - 10000 - 50000 - 3999 - 100,
      'dadCash': 10000 - 2500,
      'savings': 50000,
    });
  });
}
