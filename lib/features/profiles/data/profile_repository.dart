import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firestore/paths.dart';
import '../../household/data/household_repository.dart';
import '../domain/pin.dart';
import '../domain/profile.dart';

class ProfileRepository {
  ProfileRepository(this._db);

  final FirebaseFirestore _db;

  Stream<List<Profile>> watchAll(String hid) => _db
      .collection(FsPaths.profiles(hid))
      .snapshots()
      .map(
        (s) =>
            [for (final d in s.docs) Profile.fromJson(d.id, d.data())]
              ..sort((a, b) => a.name.compareTo(b.name)),
      );

  /// Saves name/avatar/colour. PIN fields go through [setPin]/[removePin].
  Future<void> update(String hid, Profile profile) =>
      _db.collection(FsPaths.profiles(hid)).doc(profile.id).update({
        'name': profile.name,
        'avatar': profile.avatar,
        'color': profile.color,
      });

  Future<void> setPin(String hid, String profileId, String pin) async {
    final secret = await PinHasher.create(pin);
    await (_db.batch()
          ..set(
            _db.collection(FsPaths.profileSecrets(hid)).doc(profileId),
            secret.toJson(),
          )
          ..update(_db.collection(FsPaths.profiles(hid)).doc(profileId), {
            'pinLength': pin.length,
          }))
        .commit();
  }

  Future<void> removePin(String hid, String profileId) async {
    await (_db.batch()
          ..delete(_db.collection(FsPaths.profileSecrets(hid)).doc(profileId))
          ..update(_db.collection(FsPaths.profiles(hid)).doc(profileId), {
            'pinLength': null,
          }))
        .commit();
  }

  Future<bool> verifyPin(String hid, String profileId, String pin) async {
    final snap = await _db
        .collection(FsPaths.profileSecrets(hid))
        .doc(profileId)
        .get();
    final data = snap.data();
    if (data == null) return true; // No PIN set.
    return PinHasher.verify(pin, PinSecret.fromJson(data));
  }

  Future<void> rememberLastProfile(String hid, String uid, String profileId) =>
      _db.collection(FsPaths.members(hid)).doc(uid).set({
        'lastProfileId': profileId,
      }, SetOptions(merge: true));
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(firestoreProvider)),
);

final profilesProvider = StreamProvider<List<Profile>>((ref) {
  final hid = ref.watch(currentHouseholdProvider).value?.id;
  if (hid == null) return Stream.value(const []);
  return ref.watch(profileRepositoryProvider).watchAll(hid);
});
