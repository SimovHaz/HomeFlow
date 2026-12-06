import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/firebase/firebase_providers.dart';
import '../core/firestore/paths.dart';
import '../core/household_scope.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/profiles/data/profile_repository.dart';
import '../features/recurring/data/recurring_repository.dart';
import '../features/transactions/data/entry_defaults_store.dart';
import '../features/transactions/data/transaction_repository.dart';

/// Work the app does on open and on resume, since there's no server (Spark
/// plan): record due scheduled payments, and small data repairs.
class BackgroundJobs extends ConsumerStatefulWidget {
  const BackgroundJobs({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<BackgroundJobs> createState() => _BackgroundJobsState();
}

class _BackgroundJobsState extends ConsumerState<BackgroundJobs>
    with WidgetsBindingObserver {
  DateTime? _lastRun;
  bool _running = false;
  bool _ownerChecked = false;
  bool _migrated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Warm up the quick-add defaults so the sheet opens pre-filled.
    ref.read(entryDefaultsProvider);
    // Run once the scheduled payments have loaded, and again when they change
    // (throttled), e.g. after the other parent adds one.
    ref.listenManual(recurringPaymentsProvider, (_, next) {
      if (next.hasValue) _run();
    }, fireImmediately: true);
    ref.listenManual(profilesProvider, (_, next) {
      if (next.hasValue) _claimOwnProfile();
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _run(force: true);
  }

  Future<void> _run({bool force = false}) async {
    final hid = ref.read(householdIdProvider);
    final uid = ref.read(authRepositoryProvider).currentUser?.uid;
    final payments = ref.read(recurringPaymentsProvider).value;
    if (hid == null || uid == null || payments == null || _running) return;
    final now = DateTime.now();
    if (!force &&
        _lastRun != null &&
        now.difference(_lastRun!) < const Duration(minutes: 1)) {
      return;
    }
    _running = true;
    _lastRun = now;
    try {
      if (!_migrated) {
        await ref
            .read(transactionRepositoryProvider)
            .migrateLegacyTypes(hid)
            .then<void>((_) => _migrated = true)
            .catchError((Object e) => debugPrint('Legacy not migrated: $e'));
      }
      await ref
          .read(recurringRepositoryProvider)
          .runAutoRecord(hid, payments, today: now, uid: uid);
    } finally {
      _running = false;
    }
  }

  /// Profiles created before `ownerUid` was saved: claim the profile this
  /// member was created with, if nobody owns it.
  Future<void> _claimOwnProfile() async {
    if (_ownerChecked) return;
    final hid = ref.read(householdIdProvider);
    final uid = ref.read(authRepositoryProvider).currentUser?.uid;
    final profiles = ref.read(profilesProvider).value;
    if (hid == null || uid == null || profiles == null || profiles.isEmpty) {
      return;
    }
    _ownerChecked = true;
    if (profiles.any((p) => p.ownerUid == uid)) return;
    final db = ref.read(firestoreProvider);
    final member = await db.collection(FsPaths.members(hid)).doc(uid).get();
    final pid = member.data()?['lastProfileId'] as String?;
    final target = profiles.where((p) => p.id == pid).firstOrNull;
    if (target == null || target.ownerUid != null) return;
    // Only if no other member's profile could be this one.
    final unowned = profiles.where((p) => p.ownerUid == null).length;
    final owned = profiles.length - unowned;
    final household = await db.doc(FsPaths.household(hid)).get();
    final members =
        (household.data()?['memberUids'] as List?)?.length ?? profiles.length;
    if (owned >= members) return;
    await db
        .collection(FsPaths.profiles(hid))
        .doc(target.id)
        .update({'ownerUid': uid})
        .catchError((Object _) {});
  }

  @override
  Widget build(BuildContext context) {
    // Keeps the defaults loaded for the whole session.
    ref.watch(entryDefaultsProvider);
    return widget.child;
  }
}
