import 'package:flutter_test/flutter_test.dart';
import 'package:homeflow/features/transactions/domain/timeline.dart';
import 'package:homeflow/features/transactions/domain/transaction.dart';

Txn txn(
  String id,
  DateTime at, {
  TxType type = TxType.expense,
  String account = 'a1',
  String? to,
  String profile = 'p1',
}) => Txn(
  id: id,
  type: type,
  amountMinor: 1000,
  accountId: account,
  toAccountId: to,
  profileId: profile,
  occurredAt: at,
  createdByUid: 'u',
);

void main() {
  test('groups by day, newest first', () {
    final g = groupByDay([
      txn('a', DateTime(2026, 3, 1, 9)),
      txn('b', DateTime(2026, 3, 2, 8)),
      txn('c', DateTime(2026, 3, 1, 18)),
    ]);
    expect(g.map((x) => x.day), [DateTime(2026, 3, 2), DateTime(2026, 3, 1)]);
    expect(g[1].txns.map((t) => t.id), ['c', 'a']);
  });

  test('account filter matches source and destination', () {
    const f = TxFilter(accountId: 'a2');
    expect(f.matches(txn('x', DateTime(2026), account: 'a2')), isTrue);
    expect(
      f.matches(txn('y', DateTime(2026), type: TxType.transfer, to: 'a2')),
      isTrue,
    );
    expect(f.matches(txn('z', DateTime(2026))), isFalse);
  });

  test('type, parent and month filters', () {
    final f = TxFilter(
      type: TxType.expense,
      profileId: 'p2',
      month: DateTime(2026, 3),
    );
    expect(f.matches(txn('a', DateTime(2026, 3, 5), profile: 'p2')), isTrue);
    expect(f.matches(txn('b', DateTime(2026, 4, 5), profile: 'p2')), isFalse);
    expect(f.matches(txn('c', DateTime(2026, 3, 5))), isFalse);
    expect(
      f.matches(
        txn('d', DateTime(2026, 3, 5), profile: 'p2', type: TxType.deposit),
      ),
      isFalse,
    );
  });

  test('money flow: transfers and withdrawals into accounts are internal', () {
    expect(txn('a', DateTime(2026)).flow, MoneyFlow.outgoing);
    expect(
      txn('b', DateTime(2026), type: TxType.transfer, to: 'a2').flow,
      MoneyFlow.internal,
    );
    expect(
      txn('c', DateTime(2026), type: TxType.withdrawal, to: 'a2').flow,
      MoneyFlow.internal,
    );
    expect(
      txn('d', DateTime(2026), type: TxType.deposit).flow,
      MoneyFlow.incoming,
    );
  });
}
