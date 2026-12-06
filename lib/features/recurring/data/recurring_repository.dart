import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firestore/json.dart';
import '../../../core/firestore/paths.dart';
import '../../../core/household_scope.dart';
import '../../../core/utils/dates.dart';
import '../../transactions/domain/transaction.dart';
import '../domain/recurring_payment.dart';
import '../domain/recurring_planner.dart';

class RecurringRepository {
  RecurringRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String hid) =>
      _db.collection(FsPaths.recurring(hid));

  CollectionReference<Map<String, dynamic>> _versions(String hid, String rid) =>
      _db.collection(FsPaths.recurringVersions(hid, rid));

  Stream<List<RecurringPayment>> watchAll(String hid) =>
      _col(hid).snapshots().map(
        (s) =>
            [for (final d in s.docs) RecurringPayment.fromJson(d.id, d.data())]
              ..sort((a, b) => a.nextDueDate.compareTo(b.nextDueDate)),
      );

  Stream<List<RecurringVersion>> watchVersions(String hid, String rid) =>
      _versions(hid, rid).snapshots().map(
        (s) =>
            [for (final d in s.docs) RecurringVersion.fromJson(d.id, d.data())]
              ..sort((a, b) => a.effectiveFrom.compareTo(b.effectiveFrom)),
      );

  Future<List<RecurringVersion>> _loadVersions(String hid, String rid) async {
    final s = await _versions(hid, rid).get();
    return [for (final d in s.docs) RecurringVersion.fromJson(d.id, d.data())];
  }

  /// Creates a payment and its first amount version. The schedule starts at
  /// the first date on or after today, so a start date in the past doesn't
  /// back-fill months of history.
  Future<void> create(
    String hid,
    RecurringPayment draft, {
    required DateTime today,
  }) async {
    final ref = _col(hid).doc();
    final next =
        draft.firstOccurrenceOnOrAfter(today) ?? Dates.day(draft.startDate);
    final payment = draft.copyWith(nextDueDate: next);
    final b = _db.batch()
      ..set(ref, {
        ...payment.toJson(),
        'createdAt': FieldValue.serverTimestamp(),
      })
      ..set(
        _versions(hid, ref.id).doc(),
        RecurringVersion(
          id: '',
          amountMinor: draft.currentAmountMinor,
          effectiveFrom: Dates.day(draft.startDate),
        ).toJson(),
      );
    await b.commit();
  }

  /// Saves the configuration (not the amount: see [changeAmount]). When the
  /// schedule changes, the next due date is recomputed from today, or from a
  /// still-unconfirmed due date. Already recorded dates are never repeated
  /// (their transaction ids exist).
  Future<void> update(
    String hid,
    RecurringPayment before,
    RecurringPayment after, {
    required DateTime today,
  }) async {
    var next = after.nextDueDate;
    final scheduleChanged =
        before.startDate != after.startDate ||
        before.frequency.unit != after.frequency.unit ||
        before.frequency.interval != after.frequency.interval ||
        before.endDate != after.endDate;
    if (scheduleChanged) {
      final from = before.nextDueDate.isBefore(today)
          ? before.nextDueDate
          : today;
      next = after.firstOccurrenceOnOrAfter(from) ?? after.nextDueDate;
    }
    final json = after.copyWith(nextDueDate: next).toJson()
      ..remove('currentAmountMinor');
    if (scheduleChanged &&
        after.status == RecurringStatus.ended &&
        after.firstOccurrenceOnOrAfter(next) != null) {
      json['status'] = RecurringStatus.active.name;
    }
    await _col(hid).doc(after.id).update(json);
  }

  /// Appends an amount version effective from [effectiveFrom]. Earlier
  /// transactions keep their snapshot amounts.
  Future<void> changeAmount(
    String hid,
    RecurringPayment p, {
    required int amountMinor,
    required DateTime effectiveFrom,
    required DateTime today,
  }) async {
    final b = _db.batch()
      ..set(
        _versions(hid, p.id).doc(),
        RecurringVersion(
          id: '',
          amountMinor: amountMinor,
          effectiveFrom: Dates.day(effectiveFrom),
        ).toJson(),
      );
    if (!effectiveFrom.isAfter(today)) {
      b.update(_col(hid).doc(p.id), {'currentAmountMinor': amountMinor});
    }
    await b.commit();
  }

  Future<void> pause(String hid, RecurringPayment p) =>
      _col(hid).doc(p.id).update({'status': RecurringStatus.paused.name});

  /// Resumes from today: payments due while paused are not recorded.
  Future<void> resume(String hid, RecurringPayment p, DateTime today) {
    final next = p.firstOccurrenceOnOrAfter(today);
    return _col(hid).doc(p.id).update({
      'status': next == null
          ? RecurringStatus.ended.name
          : RecurringStatus.active.name,
      if (next != null) 'nextDueDate': writeDate(next),
    });
  }

  /// Stops future payments. Past transactions stay in the ledger.
  Future<void> cancel(String hid, RecurringPayment p) =>
      _col(hid).doc(p.id).update({'status': RecurringStatus.cancelled.name});

  /// Deletes the configuration only (history stays). Versions are left in
  /// place: they're tiny and rules make them append-only.
  Future<void> delete(String hid, RecurringPayment p) =>
      _col(hid).doc(p.id).delete();

  /// Records due occurrences of [p] up to [today] in one Firestore
  /// transaction that re-checks `nextDueDate` and skips existing occurrence
  /// ids, so two phones running this at once can't double-record.
  ///
  /// [onlyNext]: record just the first due occurrence (manual confirmation).
  /// [record]: false to skip the occurrence without recording it.
  /// [confirmed]: with [onlyNext], the entry as the parent confirmed it
  /// (real amount, date, account, note). Its id must be the planned one.
  /// Returns how many transactions were written.
  Future<int> processDue(
    String hid,
    RecurringPayment p, {
    required DateTime today,
    required String uid,
    bool onlyNext = false,
    bool record = true,
    Txn? confirmed,
  }) async {
    final versions = await _loadVersions(hid, p.id);
    final ref = _col(hid).doc(p.id);
    return _db.runTransaction<int>((tx) async {
      final snap = await tx.get(ref);
      final data = snap.data();
      if (data == null) return 0;
      final current = RecurringPayment.fromJson(p.id, data);
      if (current.status != RecurringStatus.active) return 0;
      if (!Dates.sameDay(current.nextDueDate, p.nextDueDate)) return 0;

      final plan = planDueOccurrences(
        payment: current,
        versions: versions,
        today: today,
        createdByUid: uid,
      );
      var occurrences = plan.occurrences;
      var next = plan.nextDueDate;
      var finished = plan.finished;
      if (onlyNext) {
        if (occurrences.isEmpty) return 0;
        occurrences = occurrences.take(1).toList();
        final after = current.occurrenceAfter(occurrences.first.dueDate);
        next = after ?? occurrences.first.dueDate;
        finished = after == null;
      }

      // Firestore transactions need all reads before writes.
      final txnCol = _db.collection(FsPaths.transactions(hid));
      final fresh = <PlannedOccurrence>[];
      for (final o in occurrences) {
        final existing = await tx.get(txnCol.doc(o.txn.id));
        if (!existing.exists) fresh.add(o);
      }

      if (record) {
        for (final o in fresh) {
          final txn = confirmed != null && onlyNext && confirmed.id == o.txn.id
              ? confirmed
              : o.txn;
          tx.set(txnCol.doc(txn.id), txn.toJson());
          txn.balanceDeltas.forEach((aid, d) {
            tx.update(_db.collection(FsPaths.accounts(hid)).doc(aid), {
              'balanceMinor': FieldValue.increment(d),
            });
          });
        }
      }
      tx.update(ref, {
        'nextDueDate': writeDate(next),
        if (finished) 'status': RecurringStatus.ended.name,
      });
      return record ? fresh.length : 0;
    });
  }

  /// Runs [processDue] for every active auto-recorded payment that is due.
  /// Errors (e.g. offline) are swallowed: it simply runs again next time.
  Future<int> runAutoRecord(
    String hid,
    List<RecurringPayment> payments, {
    required DateTime today,
    required String uid,
  }) async {
    var total = 0;
    for (final p in payments) {
      if (p.status != RecurringStatus.active || !p.autoRecord) continue;
      if (p.nextDueDate.isAfter(Dates.day(today))) continue;
      try {
        total += await processDue(hid, p, today: today, uid: uid);
      } catch (e) {
        debugPrint('Recurring ${p.id} not processed: $e');
      }
    }
    return total;
  }
}

final recurringRepositoryProvider = Provider<RecurringRepository>(
  (ref) => RecurringRepository(ref.watch(firestoreProvider)),
);

final recurringPaymentsProvider = StreamProvider<List<RecurringPayment>>((ref) {
  final hid = ref.watch(householdIdProvider);
  if (hid == null) return Stream.value(const []);
  return ref.watch(recurringRepositoryProvider).watchAll(hid);
});

final recurringVersionsProvider =
    StreamProvider.family<List<RecurringVersion>, String>((ref, rid) {
      final hid = ref.watch(householdIdProvider);
      if (hid == null) return Stream.value(const []);
      return ref.watch(recurringRepositoryProvider).watchVersions(hid, rid);
    });

/// One expected payment in the coming days.
class UpcomingPayment {
  const UpcomingPayment({
    required this.payment,
    required this.dueDate,
    required this.amountMinor,
  });

  final RecurringPayment payment;
  final DateTime dueDate;
  final int amountMinor;

  /// Due already but waiting for a parent to confirm.
  bool isAwaitingConfirmation(DateTime today) =>
      !payment.autoRecord && !dueDate.isAfter(Dates.day(today));
}

/// Expected payments from [from] (inclusive) to [to] (exclusive), plus any
/// manual payments still waiting for confirmation. Uses the amount version
/// that applies on each date.
List<UpcomingPayment> upcomingPayments(
  List<RecurringPayment> payments,
  Map<String, List<RecurringVersion>> versions,
  DateTime from,
  DateTime to,
) {
  final out = <UpcomingPayment>[];
  for (final p in payments) {
    if (p.status != RecurringStatus.active) continue;
    final vs = versions[p.id] ?? const [];
    final start = p.nextDueDate.isBefore(from) ? p.nextDueDate : from;
    for (
      var d = p.firstOccurrenceOnOrAfter(start);
      d != null && d.isBefore(to);
      d = p.occurrenceAfter(d)
    ) {
      if (d.isBefore(p.nextDueDate)) continue;
      out.add(
        UpcomingPayment(
          payment: p,
          dueDate: d,
          amountMinor: amountOn(d, vs) ?? p.currentAmountMinor,
        ),
      );
    }
  }
  out.sort((a, b) => a.dueDate.compareTo(b.dueDate));
  return out;
}

/// Upcoming payments between today and [days] days from now.
final upcomingProvider = Provider.family<List<UpcomingPayment>, int>((
  ref,
  days,
) {
  final payments = ref.watch(recurringPaymentsProvider).value ?? const [];
  final versions = {
    for (final p in payments)
      if (p.status == RecurringStatus.active)
        p.id: ref.watch(recurringVersionsProvider(p.id)).value ?? const [],
  };
  final today = Dates.day(DateTime.now());
  return upcomingPayments(
    payments,
    versions,
    today,
    today.add(Duration(days: days + 1)),
  );
});

/// Manual-confirmation payments that are due.
final awaitingConfirmationProvider = Provider<List<UpcomingPayment>>((ref) {
  final today = DateTime.now();
  return [
    for (final u in ref.watch(upcomingProvider(0)))
      if (u.isAwaitingConfirmation(today)) u,
  ];
});
