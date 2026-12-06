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
    test('income credits its account', () {
      expect(tx(TxType.income, 500).balanceDeltas, {'joint': 500});
    });
    test('transfer moves money between accounts', () {
      expect(tx(TxType.transfer, 500, to: 'cash').balanceDeltas, {
        'joint': -500,
        'cash': 500,
      });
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
      expect(tx(TxType.income, 10, to: 'cash').validate(), isNotNull);
      expect(tx(TxType.adjustment, 0).validate(), isNotNull);
    });
  });

  group('legacy entries', () {
    Txn read(Map<String, dynamic> extra) => Txn.fromJson('x', {
      'amountMinor': 500,
      'accountId': 'joint',
      'profileId': 'dad',
      'createdByUid': 'u',
      ...extra,
    });

    test('money added becomes income in Other income', () {
      final t = read({'type': 'deposit'});
      expect(t.type, TxType.income);
      expect(t.categoryId, otherIncomeCategoryId);
      expect(t.balanceDeltas, {'joint': 500});
    });
    test('money taken into an account becomes a move', () {
      final t = read({'type': 'withdrawal', 'toAccountId': 'dadCash'});
      expect(t.type, TxType.transfer);
      expect(t.toAccountId, 'dadCash');
      expect(t.balanceDeltas, {'joint': -500, 'dadCash': 500});
    });
    test('money taken out of the accounts becomes a spend in Other', () {
      final t = read({'type': 'withdrawal'});
      expect(t.type, TxType.expense);
      expect(t.categoryId, otherCategoryId);
      expect(t.balanceDeltas, {'joint': -500});
    });
    test('a stored category wins over the default one', () {
      expect(
        read({'type': 'deposit', 'categoryId': 'salary'}).categoryId,
        'salary',
      );
    });
  });

  test('a refund is income in the Refund category', () {
    final t = Txn(
      id: 'r',
      type: TxType.income,
      amountMinor: 1500,
      accountId: 'joint',
      profileId: 'mom',
      categoryId: refundCategoryId,
      refundForCategoryId: 'kids',
      occurredAt: DateTime(2026, 3, 2),
      createdByUid: 'u',
    );
    expect(t.isRefund, isTrue);
    expect(Txn.fromJson('r', t.toJson()).refundForCategoryId, 'kids');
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
