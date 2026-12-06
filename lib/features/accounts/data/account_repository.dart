import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firestore/paths.dart';
import '../../../core/household_scope.dart';
import '../domain/account.dart';

class AccountRepository {
  AccountRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String hid) =>
      _db.collection(FsPaths.accounts(hid));

  Stream<List<Account>> watchAll(String hid) => _col(hid).snapshots().map(
    (s) =>
        [for (final d in s.docs) Account.fromJson(d.id, d.data())]
          ..sort((a, b) {
            final o = a.sortOrder.compareTo(b.sortOrder);
            return o != 0 ? o : a.name.compareTo(b.name);
          }),
  );

  /// Creates an account. The opening balance is stored on the account (not as
  /// a ledger entry) so it doesn't show up in the timeline or reports.
  Future<String> create(
    String hid, {
    required String name,
    required AccountKind kind,
    required String? ownerProfileId,
    required int openingBalanceMinor,
    int sortOrder = 0,
  }) async {
    final ref = _col(hid).doc();
    await ref.set({
      ...Account(
        id: ref.id,
        name: name,
        kind: kind,
        ownerProfileId: ownerProfileId,
        balanceMinor: openingBalanceMinor,
        sortOrder: sortOrder,
      ).toJson(),
      'openingBalanceMinor': openingBalanceMinor,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  /// Creates an empty cash wallet for [ownerProfileId] without waiting for
  /// the server (works offline) and returns its id.
  String createWallet(
    String hid, {
    required String name,
    required String ownerProfileId,
  }) {
    final ref = _col(hid).doc();
    ref.set({
      ...Account(
        id: ref.id,
        name: name,
        kind: AccountKind.cash,
        ownerProfileId: ownerProfileId,
        balanceMinor: 0,
      ).toJson(),
      'openingBalanceMinor': 0,
      'createdAt': FieldValue.serverTimestamp(),
    }).ignore();
    return ref.id;
  }

  /// Saves name, kind and owner. The balance only changes through the ledger.
  Future<void> update(String hid, Account a) => _col(hid).doc(a.id).update({
    'name': a.name,
    'kind': a.kind.name,
    'ownerProfileId': a.ownerProfileId,
  });

  Future<void> setArchived(String hid, String id, bool archived) =>
      _col(hid).doc(id).update({'archived': archived});
}

final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => AccountRepository(ref.watch(firestoreProvider)),
);

/// All accounts, archived included (history still refers to them).
final allAccountsProvider = StreamProvider<List<Account>>((ref) {
  final hid = ref.watch(householdIdProvider);
  if (hid == null) return Stream.value(const []);
  return ref.watch(accountRepositoryProvider).watchAll(hid);
});

/// Accounts you can still record on.
final accountsProvider = Provider<List<Account>>(
  (ref) => [
    for (final a in ref.watch(allAccountsProvider).value ?? const <Account>[])
      if (!a.archived) a,
  ],
);

final accountMapProvider = Provider<Map<String, Account>>(
  (ref) => {
    for (final a in ref.watch(allAccountsProvider).value ?? const <Account>[])
      a.id: a,
  },
);
