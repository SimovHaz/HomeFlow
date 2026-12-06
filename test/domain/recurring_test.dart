import 'package:flutter_test/flutter_test.dart';
import 'package:homeflow/features/recurring/domain/recurring_payment.dart';

RecurringPayment rp({
  required DateTime start,
  Frequency frequency = Frequency.monthly,
  DateTime? end,
}) => RecurringPayment(
  id: 'internet',
  name: 'Internet',
  accountId: 'joint',
  profileId: 'dad',
  startDate: start,
  frequency: frequency,
  nextDueDate: start,
  endDate: end,
  currentAmountMinor: 2999,
);

void main() {
  group('Frequency.occurrence', () {
    test('monthly keeps the anchor day, clamped to month end', () {
      final start = DateTime(2026, 1, 31);
      expect(
        [for (var n = 0; n < 4; n++) Frequency.monthly.occurrence(start, n)],
        [
          DateTime(2026, 1, 31),
          DateTime(2026, 2, 28),
          DateTime(2026, 3, 31),
          DateTime(2026, 4, 30),
        ],
      );
    });
    test('weekly and every-other-week', () {
      final start = DateTime(2026, 12, 28);
      expect(
        const Frequency(FrequencyUnit.week).occurrence(start, 1),
        DateTime(2027, 1, 4),
      );
      expect(
        const Frequency(FrequencyUnit.week, 2).occurrence(start, 1),
        DateTime(2027, 1, 11),
      );
    });
    test('yearly on Feb 29 falls back to Feb 28', () {
      expect(
        const Frequency(FrequencyUnit.year)
            .occurrence(DateTime(2028, 2, 29), 1),
        DateTime(2029, 2, 28),
      );
    });
  });

  test('occurrencesBetween honours range and end date', () {
    final p = rp(start: DateTime(2026, 1, 5), end: DateTime(2026, 4, 5));
    expect(p.occurrencesBetween(DateTime(2026, 2, 1), DateTime(2026, 12, 31)), [
      DateTime(2026, 2, 5),
      DateTime(2026, 3, 5),
      DateTime(2026, 4, 5),
    ]);
  });

  test('amountOn picks the version effective at that date', () {
    final versions = [
      RecurringVersion(
        id: 'v2',
        amountMinor: 3999,
        effectiveFrom: DateTime(2026, 3, 1),
      ),
      RecurringVersion(
        id: 'v1',
        amountMinor: 2999,
        effectiveFrom: DateTime(2026, 1, 1),
      ),
    ];
    expect(amountOn(DateTime(2025, 12, 1), versions), isNull);
    expect(amountOn(DateTime(2026, 1, 1), versions), 2999);
    expect(amountOn(DateTime(2026, 2, 1), versions), 2999);
    expect(amountOn(DateTime(2026, 3, 1), versions), 3999);
    expect(amountOn(DateTime(2026, 4, 1), versions), 3999);
  });

  test('occurrenceTxnId is deterministic per occurrence', () {
    expect(
      occurrenceTxnId('internet', DateTime(2026, 3, 5)),
      'rec_internet_20260305',
    );
    expect(
      occurrenceTxnId('internet', DateTime(2026, 3, 5, 14)),
      occurrenceTxnId('internet', DateTime(2026, 3, 5)),
    );
  });
}
