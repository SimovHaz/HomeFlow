import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeflow/features/transactions/domain/transaction.dart';

Txn tx(
  TxType type,
  int amount, {
  String account = 'joint',
  String? to,
  String profile = 'dad',
}) => Txn(
  id: 't',
  type: type,
  amountMinor: amount,
  accountId: account,
  toAccountId: to,
  profileId: profile,
  occurredAt: DateTime(2026, 3, 1),
  createdByUid: 'u',
);

void main() {
  group('balanceDeltas', () {
    test('expense debits its account', () {
      expect(tx(TxType.expense, 500).balanceDeltas, {'joint': -500});
    });
    test('deposit credits its account', () {
      expect(tx(TxType.deposit, 500).balanceDeltas, {'joint': 500});
    });
    test('transfer moves money between accounts', () {
      expect(tx(TxType.transfer, 500, to: 'cash').balanceDeltas, {
        'joint': -500,
        'cash': 500,
      });
    });
    test('withdrawal into a wallet credits it, otherwise only debits', () {
      expect(tx(TxType.withdrawal, 500, to: 'dadCash').balanceDeltas, {
        'joint': -500,
        'dadCash': 500,
      });
      expect(tx(TxType.withdrawal, 500).balanceDeltas, {'joint': -500});
    });
    test('adjustment applies its signed amount', () {
      expect(tx(TxType.adjustment, -120).balanceDeltas, {'joint': -120});
    });
  });

  group('validate', () {
    test('accepts valid transactions', () {
      expect(tx(TxType.expense, 1).validate(), isNull);
      expect(tx(TxType.transfer, 1, to: 'cash').validate(), isNull);
    });
    test('rejects bad ones', () {
      expect(tx(TxType.expense, 0).validate(), isNotNull);
      expect(tx(TxType.transfer, 10).validate(), isNotNull);
      expect(tx(TxType.transfer, 10, to: 'joint').validate(), isNotNull);
      expect(tx(TxType.expense, 10, to: 'cash').validate(), isNotNull);
      expect(tx(TxType.adjustment, 0).validate(), isNotNull);
    });
  });

  test('round-trips through JSON', () {
    final t = Txn(
      id: 'x',
      type: TxType.expense,
      amountMinor: 4250,
      accountId: 'joint',
      profileId: 'mom',
      categoryId: 'kids',
      paymentMethod: PaymentMethod.card,
      note: 'Shoes',
      occurredAt: DateTime(2026, 12, 1, 9, 30),
      createdByUid: 'u',
      source: TxSource.recurring,
      recurringPaymentId: 'r1',
    );
    final json = t.toJson();
    expect(json['occurredAt'], isA<Timestamp>());
    final back = Txn.fromJson('x', json);
    expect(back.toJson(), json);
  });
}
