import 'package:flutter_test/flutter_test.dart';
import 'package:homeflow/features/transactions/domain/entry_defaults.dart';
import 'package:homeflow/features/transactions/domain/transaction.dart';

void main() {
  Txn expense(
    int amount, {
    String account = 'card',
    String cat = 'groceries',
  }) => Txn(
    id: 'x',
    type: TxType.expense,
    amountMinor: amount,
    accountId: account,
    profileId: 'p',
    categoryId: cat,
    paymentMethod: PaymentMethod.card,
    occurredAt: DateTime(2026),
    createdByUid: 'u',
  );

  test('remembers account, method, category per type', () {
    final d = EntryDefaults.empty.remember(expense(1250, cat: 'kids'));
    expect(d.accountByType['expense'], 'card');
    expect(d.method, PaymentMethod.card);
    expect(d.categoryId, 'kids');
  });

  test('frequent amounts exclude presets and one-offs', () {
    var d = EntryDefaults.empty;
    for (final a in [1250, 1250, 1250, 2000, 2000, 2000, 799, 799, 333]) {
      d = d.remember(expense(a));
    }
    expect(d.frequentAmounts(), [1250, 799]);
  });

  test('survives a round trip through storage', () {
    final d = EntryDefaults.empty
        .remember(expense(1250))
        .remember(expense(1250));
    final back = EntryDefaults.decode(d.encode());
    expect(back.frequentAmounts(), [1250]);
    expect(back.accountByType, d.accountByType);
    expect(EntryDefaults.decode('garbage').categoryId, isNull);
  });
}
