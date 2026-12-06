import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/widgets/profile_avatar.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../../household/data/household_repository.dart';
import '../../household/domain/invite.dart';
import '../../profiles/data/profile_repository.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final household = ref.watch(currentHouseholdProvider).value;
    final profiles = ref.watch(profilesProvider).value ?? const [];
    final user = ref.watch(authStateProvider).value;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        children: [
          if (household != null)
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: Text(household.name),
              subtitle: Text(household.currency),
            ),
          const Divider(),
          _Header(l10n.parents),
          for (final p in profiles)
            ListTile(
              minTileHeight: 64,
              leading: ProfileAvatar(profile: p),
              title: Text(p.name),
              subtitle: p.hasPin ? Text(l10n.pinIsSet) : null,
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Routes.editProfile(p.id)),
            ),
          if (household != null)
            ListTile(
              minTileHeight: 64,
              leading: const Icon(Icons.person_add_alt),
              title: Text(l10n.inviteParent),
              onTap: () => _invite(context, ref),
            ),
          const Divider(),
          if (user != null)
            ListTile(
              leading: const Icon(Icons.account_circle_outlined),
              title: Text(user.displayName ?? user.email ?? ''),
              subtitle: user.email == null ? null : Text(user.email!),
            ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(l10n.signOut),
            onTap: () => ref.read(authRepositoryProvider).signOut(),
          ),
        ],
      ),
    );
  }

  Future<void> _invite(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final household = ref.read(currentHouseholdProvider).value!;
    final uid = ref.read(authRepositoryProvider).currentUser!.uid;
    final Invite invite;
    try {
      invite = await ref
          .read(householdRepositoryProvider)
          .createInvite(household, uid);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.somethingWentWrong(e))));
      }
      return;
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.inviteParent),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.inviteInstructions),
            const SizedBox(height: 16),
            SelectableText(
              invite.code,
              style: Theme.of(context).textTheme.displaySmall
                  ?.copyWith(letterSpacing: 6),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.inviteExpires(
                DateFormat.MMMd().add_Hm().format(invite.expiresAt),
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Clipboard.setData(ClipboardData(text: invite.code)),
            child: Text(l10n.copy),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.done),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(color: Theme.of(context).colorScheme.primary),
    ),
  );
}
