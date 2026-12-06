import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firestore/json.dart';
import '../../../core/firestore/paths.dart';
import '../../../core/household_scope.dart';
import '../domain/need_item.dart';

class NeedsRepository {
  NeedsRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String hid) =>
      _db.collection(FsPaths.needs(hid));

  Stream<List<NeedItem>> watchAll(String hid) => _col(hid).snapshots().map((s) {
    final items = [for (final d in s.docs) NeedItem.fromJson(d.id, d.data())];
    final created = {
      for (final d in s.docs) d.id: readDate(d.data()['createdAt']),
    };
    items.sort((a, b) {
      final ca = created[a.id] ?? DateTime(9999);
      final cb = created[b.id] ?? DateTime(9999);
      return cb.compareTo(ca);
    });
    return items;
  });

  void add(String hid, NeedItem item) {
    _col(hid)
        .add({...item.toJson(), 'createdAt': FieldValue.serverTimestamp()})
        .ignore();
  }

  void update(String hid, NeedItem item) {
    _col(hid).doc(item.id).update(item.toJson()).ignore();
  }

  void setPurchased(
    String hid,
    NeedItem item, {
    required bool purchased,
    String? profileId,
  }) {
    _col(hid).doc(item.id).update({
      // Client time so it shows as purchased offline too.
      'purchasedAt': purchased ? writeDate(DateTime.now()) : null,
      'purchasedByProfileId': purchased ? profileId : null,
    }).ignore();
  }

  void delete(String hid, String id) => _col(hid).doc(id).delete().ignore();

  void clearPurchased(String hid, Iterable<NeedItem> items) {
    final b = _db.batch();
    for (final i in items) {
      if (i.purchased) b.delete(_col(hid).doc(i.id));
    }
    b.commit().ignore();
  }
}

final needsRepositoryProvider = Provider<NeedsRepository>(
  (ref) => NeedsRepository(ref.watch(firestoreProvider)),
);

final needsProvider = StreamProvider<List<NeedItem>>((ref) {
  final hid = ref.watch(householdIdProvider);
  if (hid == null) return Stream.value(const []);
  return ref.watch(needsRepositoryProvider).watchAll(hid);
});
