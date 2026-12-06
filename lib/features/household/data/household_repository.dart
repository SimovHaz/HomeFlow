import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../auth/data/auth_repository.dart';
import '../domain/household.dart';

class HouseholdRepository {
  HouseholdRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, Object?>> get _households =>
      _db.collection('households');

  /// The first household the user belongs to, or null.
  /// GUESS: one household per user for now.
  Stream<Household?> watchHouseholdFor(String uid) => _households
      .where('memberIds', arrayContains: uid)
      .limit(1)
      .snapshots()
      .map((s) => s.docs.isEmpty ? null : Household.fromDoc(s.docs.first));

  Future<void> create({
    required String name,
    required Member owner,
    String currency = 'EUR',
  }) {
    final doc = _households.doc();
    return doc.set({
      ...Household(id: doc.id, name: name, currency: currency, members: [owner])
          .toJson(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // TODO: inviting the second parent (invite code / link) — product decision.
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
