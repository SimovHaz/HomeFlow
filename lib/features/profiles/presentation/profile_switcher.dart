import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/profile_avatar.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../../household/data/household_repository.dart';
import '../data/active_profile.dart';
import '../data/profile_repository.dart';
import '../domain/profile.dart';
import 'pin_sheet.dart';

/// App-bar avatar showing who's active; tap to switch parent.
class ProfileSwitcherButton extends ConsumerWidget {
  const ProfileSwitcherButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeProfileProvider);
    if (active == null) return const SizedBox.shrink();
    return IconButton(
      tooltip: AppLocalizations.of(context).switchProfile,
      onPressed: () => _showSwitcher(context, ref),
      icon: ProfileAvatar(profile: active, radius: 16),
    );
  }

  Future<void> _showSwitcher(BuildContext context, WidgetRef ref) async {
    final picked = await showModalBottomSheet<Profile>(
      context: context,
      showDragHandle: true,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final profiles = ref.watch(profilesProvider).value ?? const [];
          final active = ref.watch(activeProfileProvider);
          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final p in profiles)
                  ListTile(
                    minTileHeight: 64,
                    leading: ProfileAvatar(profile: p),
                    title: Text(p.name),
                    trailing: p.id == active?.id
                        ? const Icon(Icons.check)
                        : p.hasPin
                        ? const Icon(Icons.lock_outline)
                        : null,
                    onTap: () => Navigator.of(context).pop(p),
                  ),
              ],
            ),
          );
        },
      ),
    );
    if (picked == null || !context.mounted) return;
    await switchToProfile(context, ref, picked);
  }
}

/// Switches the active profile, asking for the PIN when the target is
/// protected and isn't the signed-in user's own profile.
Future<void> switchToProfile(
  BuildContext context,
  WidgetRef ref,
  Profile target,
) async {
  final uid = ref.read(authRepositoryProvider).currentUser?.uid;
  if (ref.read(activeProfileProvider)?.id == target.id) return;
  final needsPin = target.hasPin && target.ownerUid != uid;
  if (needsPin && !await showPinSheet(context, target)) return;
  ref.read(activeProfileIdProvider.notifier).select(target.id);
  final hid = ref.read(currentHouseholdProvider).value?.id;
  if (hid != null && uid != null) {
    await ref
        .read(profileRepositoryProvider)
        .rememberLastProfile(hid, uid, target.id);
  }
}
