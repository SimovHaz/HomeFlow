import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/profile_avatar.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../household/data/household_repository.dart';
import '../data/active_profile.dart';
import '../data/profile_repository.dart';
import '../domain/profile.dart';
import 'pin_pad.dart';

/// Asks for [profile]'s PIN. Resolves to true once it's entered correctly.
Future<bool> showPinSheet(BuildContext context, Profile profile) async {
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => _PinSheet(profile: profile),
  );
  return ok ?? false;
}

class _PinSheet extends ConsumerStatefulWidget {
  const _PinSheet({required this.profile});

  final Profile profile;

  @override
  ConsumerState<_PinSheet> createState() => _PinSheetState();
}

class _PinSheetState extends ConsumerState<_PinSheet> {
  bool _checking = false;
  bool _wrong = false;
  Duration _locked = Duration.zero;

  @override
  void initState() {
    super.initState();
    _refreshLock();
  }

  Future<void> _refreshLock() async {
    final left = await ref
        .read(pinAttemptStoreProvider)
        .remainingLock(widget.profile.id, DateTime.now());
    if (mounted) setState(() => _locked = left);
  }

  Future<void> _check(String pin) async {
    final store = ref.read(pinAttemptStoreProvider);
    final hid = ref.read(currentHouseholdProvider).value!.id;
    setState(() => _checking = true);
    final ok = await ref
        .read(profileRepositoryProvider)
        .verifyPin(hid, widget.profile.id, pin);
    if (!mounted) return;
    if (ok) {
      await store.reset(widget.profile.id);
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.of(context).pop(true);
      return;
    }
    HapticFeedback.heavyImpact();
    await store.recordFailure(widget.profile.id, DateTime.now());
    await _refreshLock();
    if (mounted) {
      setState(() {
        _checking = false;
        _wrong = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locked = _locked > Duration.zero;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ProfileAvatar(profile: widget.profile, radius: 32),
          const SizedBox(height: 12),
          Text(
            l10n.enterPinFor(widget.profile.name),
            style: theme.textTheme.titleMedium,
          ),
          SizedBox(
            height: 28,
            child: Center(
              child: Text(
                locked
                    ? l10n.pinLocked(_locked.inSeconds + 1)
                    : _wrong
                    ? l10n.pinWrong
                    : '',
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          ),
          PinPad(
            length: widget.profile.pinLength ?? 4,
            enabled: !_checking && !locked,
            onCompleted: _check,
          ),
          if (locked)
            TextButton(onPressed: _refreshLock, child: Text(l10n.retry)),
        ],
      ),
    );
  }
}
