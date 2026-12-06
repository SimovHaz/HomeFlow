import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/data/auth_repository.dart';
import '../domain/pin.dart';
import '../domain/profile.dart';
import 'profile_repository.dart';

/// Which parent is using the app right now on this phone.
///
/// Defaults to the profile owned by the signed-in user. Switching to someone
/// else's PIN-protected profile goes through the PIN pad first.
class ActiveProfileIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String profileId) => state = profileId;
}

final activeProfileIdProvider =
    NotifierProvider<ActiveProfileIdNotifier, String?>(
      ActiveProfileIdNotifier.new,
    );

/// The resolved active profile (falls back to the user's own profile).
final activeProfileProvider = Provider<Profile?>((ref) {
  final profiles = ref.watch(profilesProvider).value ?? const [];
  if (profiles.isEmpty) return null;
  final selected = ref.watch(activeProfileIdProvider);
  final uid = ref.watch(authStateProvider).value?.uid;
  return profiles.where((p) => p.id == selected).firstOrNull ??
      profiles.where((p) => p.ownerUid == uid).firstOrNull ??
      profiles.first;
});

/// Persists failed PIN attempts per profile on this device, so the back-off
/// survives an app restart.
class PinAttemptStore {
  PinAttemptStore(this._prefs);

  final SharedPreferencesAsync _prefs;

  String _countKey(String pid) => 'pin_failures_$pid';
  String _lastKey(String pid) => 'pin_last_failure_$pid';

  /// Time left before another attempt is allowed.
  Future<Duration> remainingLock(String profileId, DateTime now) async {
    final failures = await _prefs.getInt(_countKey(profileId)) ?? 0;
    final last = await _prefs.getInt(_lastKey(profileId));
    if (last == null) return Duration.zero;
    final unlockAt = DateTime.fromMillisecondsSinceEpoch(last)
        .add(PinLockout.waitAfter(failures));
    final left = unlockAt.difference(now);
    return left.isNegative ? Duration.zero : left;
  }

  Future<void> recordFailure(String profileId, DateTime now) async {
    final failures = await _prefs.getInt(_countKey(profileId)) ?? 0;
    await _prefs.setInt(_countKey(profileId), failures + 1);
    await _prefs.setInt(_lastKey(profileId), now.millisecondsSinceEpoch);
  }

  Future<void> reset(String profileId) async {
    await _prefs.remove(_countKey(profileId));
    await _prefs.remove(_lastKey(profileId));
  }
}

final pinAttemptStoreProvider = Provider<PinAttemptStore>(
  (ref) => PinAttemptStore(SharedPreferencesAsync()),
);
