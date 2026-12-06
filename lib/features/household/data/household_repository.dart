import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firestore/paths.dart';
import '../../auth/data/auth_repository.dart';
import '../../categories/domain/category.dart';
import '../../profiles/domain/profile.dart';
import '../domain/household.dart';
import '../domain/invite.dart';

enum JoinError { notFound, expired, alreadyMember }

class JoinException implements Exception {
  const JoinException(this.error);
  final JoinError error;
}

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
    final batch = _db.batch()
      ..set(householdRef, {
        ...Household(
          id: hid,
          name: householdName,
          currency: currency,
          memberUids: [uid],
        ).toJson(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    _addMemberWithProfile(batch, hid, uid, profileName, 0);
    for (final c in defaultCategories) {
      batch.set(_db.collection(FsPaths.categories(hid)).doc(c.id), c.toJson());
    }
    await batch.commit();
  }

  /// Creates a fresh invite code for [household].
  Future<Invite> createInvite(Household household, String uid) async {
    final invite = Invite(
      code: Invite.generateCode(),
      householdId: household.id,
      householdName: household.name,
      createdByUid: uid,
      expiresAt: DateTime.now().add(Invite.validity),
    );
    await _db.collection(FsPaths.invites).doc(invite.code).set(invite.toJson());
    return invite;
  }

  Future<Invite> lookupInvite(String code) async {
    final snap = await _db.collection(FsPaths.invites).doc(code).get();
    if (!snap.exists) throw const JoinException(JoinError.notFound);
    final invite = Invite.fromJson(code, snap.data()!);
    if (!invite.isValidAt(DateTime.now())) {
      throw const JoinException(JoinError.expired);
    }
    return invite;
  }

  /// Adds the user to the invite's household with a new profile, and
  /// consumes the invite, atomically. Security rules check the invite.
  Future<void> join({
    required Invite invite,
    required String uid,
    required String profileName,
  }) async {
    final hid = invite.householdId;
    final batch = _db.batch()
      ..update(_db.doc(FsPaths.household(hid)), {
        'memberUids': FieldValue.arrayUnion([uid]),
        'joinCode': invite.code,
      })
      ..delete(_db.collection(FsPaths.invites).doc(invite.code));
    _addMemberWithProfile(batch, hid, uid, profileName, 1);
    await batch.commit();
  }

  void _addMemberWithProfile(
    WriteBatch batch,
    String hid,
    String uid,
    String profileName,
    int index,
  ) {
    final profileRef = _db.collection(FsPaths.profiles(hid)).doc();
    batch
      ..set(
        _db.collection(FsPaths.members(hid)).doc(uid),
        Member(uid: uid, lastProfileId: profileRef.id).toJson(),
      )
      ..set(
        profileRef,
        Profile(
          id: profileRef.id,
          name: profileName,
          avatar: Profile.avatarChoices[index % Profile.avatarChoices.length],
          color: Profile.colorChoices[index % Profile.colorChoices.length],
          ownerUid: uid,
        ).toJson(),
      );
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
