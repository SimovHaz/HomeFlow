import 'package:flutter_test/flutter_test.dart';
import 'package:homeflow/features/recurring/domain/recurring_payment.dart';
import 'package:homeflow/features/recurring/domain/recurring_planner.dart';
import 'package:homeflow/features/transactions/domain/transaction.dart';

void main() {
  final versions = [
    RecurringVersion(
      id: 'v1',
      amountMinor: 2999,
      effectiveFrom: DateTime(2026, 1, 1),
    ),
    RecurringVersion(
      id: 'v2',
      amountMinor: 3999,
      effectiveFrom: DateTime(2026, 3, 1),
    ),
  ];

  RecurringPayment internet({
    DateTime? next,
    DateTime? end,
    RecurringStatus status = RecurringStatus.active,
  }) => RecurringPayment(
    id: 'internet',
    name: 'Internet',
    accountId: 'joint',
    profileId: 'dad',
    categoryId: 'subscriptions',
    startDate: DateTime(2026, 1, 10),
    frequency: Frequency.monthly,
    nextDueDate: next ?? DateTime(2026, 1, 10),
    endDate: end,
    status: status,
    currentAmountMinor: 3999,
  );

  RecurringPlan plan(RecurringPayment p, DateTime today) => planDueOccurrences(
    payment: p,
    versions: versions,
    today: today,
    createdByUid: 'u',
  );

  test('catches up missed months with the amount of each period', () {
    final r = plan(internet(), DateTime(2026, 4, 15));
    expect(r.occurrences.map((o) => o.txn.amountMinor), [
      2999,
      2999,
      3999,
      3999,
    ]);
    expect(r.occurrences.map((o) => o.txn.id).toList(), [
      'rec_internet_20260110',
      'rec_internet_20260210',
      'rec_internet_20260310',
      'rec_internet_20260410',
    ]);
    expect(r.nextDueDate, DateTime(2026, 5, 10));
    final t = r.occurrences.first.txn;
    expect(t.source, TxSource.recurring);
    expect(t.type, TxType.expense);
    expect(t.validate(), isNull);
  });

  test('is a no-op when nothing is due', () {
    final r = plan(internet(next: DateTime(2026, 5, 10)), DateTime(2026, 5, 9));
    expect(r.isEmpty, isTrue);
    expect(r.nextDueDate, DateTime(2026, 5, 10));
  });

  test('running twice for the same day plans nothing new', () {
    final first = plan(internet(), DateTime(2026, 2, 10));
    final second = plan(
      internet(next: first.nextDueDate),
      DateTime(2026, 2, 10),
    );
    expect(first.occurrences.length, 2);
    expect(second.isEmpty, isTrue);
  });

  test('stops at the end date', () {
    final r = plan(internet(end: DateTime(2026, 2, 28)), DateTime(2026, 6, 1));
    expect(r.occurrences.length, 2);
    expect(r.finished, isTrue);
  });

  test('paused payments generate nothing', () {
    final r = plan(
      internet(status: RecurringStatus.paused),
      DateTime(2026, 6, 1),
    );
    expect(r.isEmpty, isTrue);
    expect(r.finished, isFalse);
  });
}
