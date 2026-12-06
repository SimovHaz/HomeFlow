import 'package:flutter_test/flutter_test.dart';
import 'package:homeflow/features/recurring/data/recurring_repository.dart';
import 'package:homeflow/features/recurring/domain/recurring_payment.dart';

void main() {
  final internet = RecurringPayment(
    id: 'net',
    name: 'Internet',
    accountId: 'joint',
    profileId: 'p',
    startDate: DateTime(2026, 1, 10),
    frequency: Frequency.monthly,
    nextDueDate: DateTime(2026, 2, 10),
    currentAmountMinor: 3999,
    autoRecord: false,
  );
  final versions = {
    'net': [
      RecurringVersion(
        id: 'a',
        amountMinor: 2999,
        effectiveFrom: DateTime(2026, 1, 1),
      ),
      RecurringVersion(
        id: 'b',
        amountMinor: 3999,
        effectiveFrom: DateTime(2026, 3, 1),
      ),
    ],
  };

  test('uses the amount in effect on each due date', () {
    final u = upcomingPayments(
      [internet],
      versions,
      DateTime(2026, 2, 1),
      DateTime(2026, 4, 1),
    );
    expect(u.map((e) => e.dueDate), [
      DateTime(2026, 2, 10),
      DateTime(2026, 3, 10),
    ]);
    expect(u.map((e) => e.amountMinor), [2999, 3999]);
  });

  test('overdue manual payments are awaiting confirmation', () {
    final u = upcomingPayments(
      [internet],
      versions,
      DateTime(2026, 2, 20),
      DateTime(2026, 2, 21),
    );
    expect(u.single.dueDate, DateTime(2026, 2, 10));
    expect(u.single.isAwaitingConfirmation(DateTime(2026, 2, 20)), isTrue);
  });

  test('paused payments are not upcoming', () {
    expect(
      upcomingPayments(
        [internet.copyWith(status: RecurringStatus.paused)],
        versions,
        DateTime(2026, 2, 1),
        DateTime(2026, 4, 1),
      ),
      isEmpty,
    );
  });

  test('first occurrence on or after a date respects the end date', () {
    final p = internet.copyWith(endDate: () => DateTime(2026, 3, 31));
    expect(
      p.firstOccurrenceOnOrAfter(DateTime(2026, 2, 11)),
      DateTime(2026, 3, 10),
    );
    expect(p.occurrenceAfter(DateTime(2026, 3, 10)), isNull);
  });
}
