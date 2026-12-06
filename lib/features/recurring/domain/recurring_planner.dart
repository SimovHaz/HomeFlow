import '../../transactions/domain/transaction.dart';
import 'recurring_payment.dart';

/// One due occurrence of a recurring payment, ready to be recorded.
class PlannedOccurrence {
  const PlannedOccurrence({required this.dueDate, required this.txn});

  final DateTime dueDate;

  /// Snapshot transaction with a deterministic id ([occurrenceTxnId]).
  final Txn txn;
}

/// Result of planning: what to record and where `nextDueDate` moves to.
class RecurringPlan {
  const RecurringPlan({
    required this.occurrences,
    required this.nextDueDate,
    required this.finished,
  });

  final List<PlannedOccurrence> occurrences;
  final DateTime nextDueDate;

  /// True when the schedule passed its end date (no further occurrences).
  final bool finished;

  bool get isEmpty => occurrences.isEmpty;
}

/// Works out which occurrences of [payment] are due up to [today] and builds
/// their transactions.
///
/// There is no server (Spark plan, no Cloud Functions), so the app runs this
/// when it opens/resumes and writes the result in a Firestore *transaction*
/// that:
///   1. re-reads the recurring payment and aborts if `nextDueDate` changed
///      (another phone got there first),
///   2. skips any occurrence whose deterministic txn id already exists,
///   3. writes the txns, increments balances, and advances `nextDueDate`.
/// Firestore transactions need connectivity, so generation only runs online;
/// manual entry still works offline.
///
/// Manual-confirmation payments (`autoRecord == false`) use the same plan but
/// are shown as "to confirm" until a parent taps confirm.
RecurringPlan planDueOccurrences({
  required RecurringPayment payment,
  required Iterable<RecurringVersion> versions,
  required DateTime today,
  required String createdByUid,
}) {
  final day = DateTime(today.year, today.month, today.day);
  final occurrences = <PlannedOccurrence>[];

  if (payment.status != RecurringStatus.active) {
    return RecurringPlan(
      occurrences: const [],
      nextDueDate: payment.nextDueDate,
      finished: payment.status != RecurringStatus.paused,
    );
  }

  // Walk the schedule from the start so dates never drift.
  DateTime? next;
  for (var n = 0; ; n++) {
    final due = payment.frequency.occurrence(payment.startDate, n);
    if (payment.endDate != null && due.isAfter(payment.endDate!)) break;
    if (due.isBefore(payment.nextDueDate)) continue;
    if (due.isAfter(day)) {
      next = due;
      break;
    }
    final amount = amountOn(due, versions);
    if (amount == null || amount <= 0) continue;
    occurrences.add(
      PlannedOccurrence(
        dueDate: due,
        txn: Txn(
          id: occurrenceTxnId(payment.id, due),
          type: payment.type,
          amountMinor: amount,
          accountId: payment.accountId,
          toAccountId: payment.type == TxType.transfer
              ? payment.toAccountId
              : null,
          profileId: payment.profileId,
          categoryId: payment.type == TxType.transfer
              ? null
              : payment.categoryId,
          paymentMethod: payment.type == TxType.expense
              ? PaymentMethod.bankTransfer
              : null,
          note: payment.name,
          occurredAt: due,
          createdByUid: createdByUid,
          source: TxSource.recurring,
          recurringPaymentId: payment.id,
        ),
      ),
    );
  }

  return RecurringPlan(
    occurrences: occurrences,
    nextDueDate: next ?? payment.endDate ?? payment.nextDueDate,
    finished: next == null,
  );
}
