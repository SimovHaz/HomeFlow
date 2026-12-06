import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firestore/paths.dart';
import '../../auth/data/auth_repository.dart';
import '../../categories/domain/category.dart';
import '../../profiles/domain/profile.dart';
import '../domain/household.dart';

class HouseholdRepository {
  HouseholdRepository(this._db);

  final FirebaseFirestore _db;

  /// The household this user belongs to, or null.
  /// Assumes one household per user.
  Stream<Household?> watchHouseholdFor(String uid) => _db
      .collection(FsPaths.households)
      .where('memberUids', arrayContains: uid)
      .limit(1)
      .snapshots()
      .map(
        (s) => s.docs.isEmpty
            ? null
            : Household.fromJson(s.docs.first.id, s.docs.first.data()),
      );

  /// Creates the household, its first member and profile, and seeds the
  /// default categories, in one atomic batch.
  Future<void> create({
    required String uid,
    required String householdName,
    required String profileName,
    String currency = 'EUR',
  }) async {
    final householdRef = _db.collection(FsPaths.households).doc();
    final hid = householdRef.id;
    final profileRef = _db.collection(FsPaths.profiles(hid)).doc();
    final batch = _db.batch()
      ..set(householdRef, {
        ...Household(
          id: hid,
          name: householdName,
          currency: currency,
          memberUids: [uid],
        ).toJson(),
        'createdAt': FieldValue.serverTimestamp(),
      })
      ..set(
        _db.collection(FsPaths.members(hid)).doc(uid),
        Member(uid: uid, lastProfileId: profileRef.id).toJson(),
      )
      ..set(
        profileRef,
        Profile(
          id: profileRef.id,
          name: profileName,
          avatar: '🙂',
          color: 0xFF2E7D6B,
        ).toJson(),
      );
    for (final c in defaultCategories) {
      batch.set(_db.collection(FsPaths.categories(hid)).doc(c.id), c.toJson());
    }
    await batch.commit();
  }
}

final householdRepositoryProvider = Provider<HouseholdRepository>(
  (ref) => HouseholdRepository(ref.watch(firestoreProvider)),
);

/// The signed-in user's household; null if they don't have one yet.
final currentHouseholdProvider = StreamProvider<Household?>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return Stream.value(null);
  return ref.watch(householdRepositoryProvider).watchHouseholdFor(uid);
});
