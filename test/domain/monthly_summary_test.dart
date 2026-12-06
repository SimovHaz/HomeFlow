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

  const owners = {'joint': null, 'savings': null, 'dadCash': 'dad'};

  test('moves are not counted as spending or income', () {
    final s = MonthlySummary.from(accountOwners: owners, [
      t(TxType.income, 300000, category: 'salary'),
      t(TxType.transfer, 10000, to: 'dadCash'),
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
    expect(s.incomeByCategory, {'salary': 300000});
    expect(s.net, 300000 - 2500 - 3999);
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

  test('refunds reduce spending in their category, not income', () {
    final s = MonthlySummary.from([
      t(TxType.expense, 8000, category: 'kids', profile: 'mom'),
      t(TxType.expense, 2000, category: 'groceries'),
      Txn(
        id: '',
        type: TxType.income,
        amountMinor: 3000,
        accountId: 'joint',
        profileId: 'mom',
        categoryId: refundCategoryId,
        refundForCategoryId: 'kids',
        occurredAt: DateTime(2026, 3, 2),
        createdByUid: 'u',
      ),
    ]);
    expect(s.totalExpenses, 7000);
    expect(s.totalIncoming, 0);
    expect(s.totalRefunds, 3000);
    expect(s.expensesByCategory, {'kids': 5000, 'groceries': 2000});
    expect(s.expensesByProfile, {'mom': 5000, 'dad': 2000});
  });

  test('money taken: a move from a shared or other account into your own', () {
    final s = MonthlySummary.from(
      accountOwners: {
        'joint': null,
        'dadBank': 'dad',
        'dadCash': 'dad',
        'momCash': 'mom',
      },
      [
        // Joint to Dad's wallet: taken by Dad.
        t(TxType.transfer, 5000, to: 'dadCash'),
        // Dad's own bank to his wallet: just his own money moving.
        t(TxType.transfer, 2000, account: 'dadBank', to: 'dadCash'),
        // Dad's bank to Mom's wallet: taken by Mom.
        t(TxType.transfer, 1000, account: 'dadBank', to: 'momCash'),
        // Into the joint account: nobody took anything.
        t(TxType.transfer, 700, account: 'dadBank', to: 'joint'),
      ],
    );
    expect(s.takenByProfile, {'dad': 5000, 'mom': 1000});
    expect(s.totalExpenses, 0);
  });
}
