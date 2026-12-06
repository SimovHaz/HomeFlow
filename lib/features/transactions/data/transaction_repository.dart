import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firestore/paths.dart';
import '../../../core/household_scope.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/streams.dart';
import '../domain/transaction.dart';

/// Ledger writes. Every write updates account balances with
/// `FieldValue.increment` in the same batch, so balances and history never
/// disagree, even offline.
class TransactionRepository {
  TransactionRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String hid) =>
      _db.collection(FsPaths.transactions(hid));

  List<Txn> _read(QuerySnapshot<Map<String, dynamic>> s) => [
    for (final d in s.docs) Txn.fromJson(d.id, d.data()),
  ];

  Stream<List<Txn>> watchRecent(String hid, {int limit = 300}) =>
      _col(hid)
          .orderBy('occurredAt', descending: true)
          .limit(limit)
          .snapshots()
          .map(_read);

  /// Transactions with `from <= occurredAt < to`.
  Stream<List<Txn>> watchBetween(String hid, DateTime from, DateTime to) =>
      _col(hid)
          .where('occurredAt', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
          .where('occurredAt', isLessThan: Timestamp.fromDate(to))
          .orderBy('occurredAt', descending: true)
          .snapshots()
          .map(_read);

  /// Everything touching an account, as source or destination. Two equality
  /// queries (no composite index needed), merged and sorted here.
  Stream<List<Txn>> watchForAccount(String hid, String accountId) =>
      combineLatest2(
        _col(hid).where('accountId', isEqualTo: accountId).snapshots(),
        _col(hid).where('toAccountId', isEqualTo: accountId).snapshots(),
        (a, b) {
          final byId = <String, Txn>{
            for (final t in _read(a)) t.id: t,
            for (final t in _read(b)) t.id: t,
          };
          return byId.values.toList()
            ..sort((x, y) => y.occurredAt.compareTo(x.occurredAt));
        },
      );

  Stream<List<Txn>> watchForRecurring(String hid, String rid) => _col(hid)
      .where('recurringPaymentId', isEqualTo: rid)
      .snapshots()
      .map(
        (s) => _read(s)..sort((x, y) => y.occurredAt.compareTo(x.occurredAt)),
      );

  void _applyDeltas(WriteBatch b, String hid, Map<String, int> deltas, int k) {
    deltas.forEach((accountId, delta) {
      if (delta == 0 || accountId.isEmpty) return;
      b.update(_db.collection(FsPaths.accounts(hid)).doc(accountId), {
        'balanceMinor': FieldValue.increment(delta * k),
      });
    });
  }

  /// Records [txn] (a new id is generated when `txn.id` is empty) and returns
  /// the stored transaction. Doesn't wait for the server, so it's instant
  /// offline too.
  Txn add(String hid, Txn txn) {
    final error = txn.validate();
    if (error != null) throw ArgumentError(error);
    final ref = txn.id.isEmpty ? _col(hid).doc() : _col(hid).doc(txn.id);
    final stored = txn.copyWith(id: ref.id);
    final b = _db.batch()..set(ref, stored.toJson());
    _applyDeltas(b, hid, stored.balanceDeltas, 1);
    if (stored.needId != null) {
      b.update(_db.collection(FsPaths.needs(hid)).doc(stored.needId), {
        'transactionId': ref.id,
      });
    }
    _commit(b);
    return stored;
  }

  /// Replaces [before] with [after] (same id), moving balances accordingly.
  void replace(String hid, Txn before, Txn after) {
    final error = after.validate();
    if (error != null) throw ArgumentError(error);
    final b = _db.batch()
      ..set(_col(hid).doc(before.id), {
        ...after.toJson(),
        // Rules require it to edit a scheduled occurrence (see rules).
        'editedAt': FieldValue.serverTimestamp(),
      });
    _applyDeltas(b, hid, before.balanceDeltas, -1);
    _applyDeltas(b, hid, after.balanceDeltas, 1);
    _commit(b);
  }

  /// Deletes [txn] and reverses its effect on balances.
  void delete(String hid, Txn txn) {
    final b = _db.batch()..delete(_col(hid).doc(txn.id));
    _applyDeltas(b, hid, txn.balanceDeltas, -1);
    if (txn.needId != null) {
      b.update(_db.collection(FsPaths.needs(hid)).doc(txn.needId), {
        'transactionId': null,
      });
    }
    _commit(b);
  }

  /// Rewrites entries stored with the old "money taken" / "money added" types
  /// to the Spend / Receive / Move model. Balances don't change: the money
  /// moved the same way. Safe to run repeatedly; returns how many it fixed.
  Future<int> migrateLegacyTypes(String hid) async {
    final s = await _col(hid)
        .where('type', whereIn: ['deposit', 'withdrawal'])
        .get();
    if (s.docs.isEmpty) return 0;
    var b = _db.batch();
    var n = 0;
    for (final d in s.docs) {
      final t = Txn.fromJson(d.id, d.data());
      b.update(d.reference, {
        'type': t.type.name,
        'categoryId': t.categoryId,
        'toAccountId': t.toAccountId,
      });
      if (++n % 400 == 0) {
        await b.commit();
        b = _db.batch();
      }
    }
    await b.commit();
    return n;
  }

  /// Offline, a batch's future only completes once synced, so we don't await
  /// it: the local cache (and UI) update immediately either way.
  void _commit(WriteBatch b) => b.commit().ignore();
}

final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => TransactionRepository(ref.watch(firestoreProvider)),
);

/// The latest entries, for the timeline when no month is selected.
final recentTxnsProvider = StreamProvider<List<Txn>>((ref) {
  final hid = ref.watch(householdIdProvider);
  if (hid == null) return Stream.value(const []);
  return ref.watch(transactionRepositoryProvider).watchRecent(hid);
});

/// All entries of one month (key: first day of the month).
final monthTxnsProvider = StreamProvider.family<List<Txn>, DateTime>((
  ref,
  month,
) {
  final hid = ref.watch(householdIdProvider);
  if (hid == null) return Stream.value(const []);
  return ref
      .watch(transactionRepositoryProvider)
      .watchBetween(hid, Dates.monthStart(month), Dates.nextMonthStart(month));
});

/// Entries from [months] months before [month] up to the end of [month].
final txnRangeProvider =
    StreamProvider.family<List<Txn>, ({DateTime month, int months})>((
      ref,
      key,
    ) {
      final hid = ref.watch(householdIdProvider);
      if (hid == null) return Stream.value(const []);
      return ref
          .watch(transactionRepositoryProvider)
          .watchBetween(
            hid,
            Dates.addMonths(Dates.monthStart(key.month), -key.months),
            Dates.nextMonthStart(key.month),
          );
    });

final accountTxnsProvider = StreamProvider.family<List<Txn>, String>((
  ref,
  accountId,
) {
  final hid = ref.watch(householdIdProvider);
  if (hid == null) return Stream.value(const []);
  return ref
      .watch(transactionRepositoryProvider)
      .watchForAccount(hid, accountId);
});

final recurringTxnsProvider = StreamProvider.family<List<Txn>, String>((
  ref,
  rid,
) {
  final hid = ref.watch(householdIdProvider);
  if (hid == null) return Stream.value(const []);
  return ref.watch(transactionRepositoryProvider).watchForRecurring(hid, rid);
});
