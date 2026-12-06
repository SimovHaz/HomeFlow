import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/household_scope.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/labels.dart';
import '../../../core/widgets/profile_avatar.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../profiles/data/profile_repository.dart';
import '../../profiles/presentation/profile_switcher.dart';
import '../../recurring/presentation/scheduled_entry_tile.dart';
import '../data/account_repository.dart';
import '../domain/account.dart';
import 'account_editor_sheet.dart';

class AccountsScreen extends ConsumerStatefulWidget {
  const AccountsScreen({super.key});

  @override
  ConsumerState<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends ConsumerState<AccountsScreen> {
  bool _showArchived = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final all = ref.watch(allAccountsProvider);
    final profiles = ref.watch(profilesProvider).value ?? const [];
    final currency = ref.watch(currencyProvider);
    final accounts = all.value ?? const <Account>[];
    final active = [
      for (final a in accounts)
        if (!a.archived) a,
    ];
    final archived = [
      for (final a in accounts)
        if (a.archived) a,
    ];
    final total = active.fold<int>(0, (s, a) => s + a.balanceMinor);

    final shared = [
      for (final a in active)
        if (a.isShared) a,
    ];
    final knownProfiles = {for (final p in profiles) p.id};

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navAccounts),
        actions: [
          IconButton(
            tooltip: l10n.addAccount,
            icon: const Icon(Icons.add),
            onPressed: () => showAccountEditorSheet(context),
          ),
          const ProfileSwitcherButton(),
          const SizedBox(width: 8),
        ],
      ),
      body: all.isLoading && !all.hasValue
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Card(
                    elevation: 0,
                    color: theme.colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.totalBalance,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            Money.format(total, currency),
                            textDirection: TextDirection.ltr,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: ScheduledEntryTile(),
                ),
                if (active.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Text(
                          l10n.noAccountsHint,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          icon: const Icon(Icons.add),
                          label: Text(l10n.addAccount),
                          onPressed: () => showAccountEditorSheet(context),
                        ),
                      ],
                    ),
                  ),
                if (shared.isNotEmpty) ...[
                  SectionHeader(l10n.sharedAccount),
                  for (final a in shared) AccountTile(account: a),
                ],
                for (final p in profiles)
                  if (active.any((a) => a.ownerProfileId == p.id)) ...[
                    SectionHeader(p.name),
                    for (final a in active)
                      if (a.ownerProfileId == p.id) AccountTile(account: a),
                  ],
                // Owner profile no longer exists.
                for (final a in active)
                  if (!a.isShared && !knownProfiles.contains(a.ownerProfileId))
                    AccountTile(account: a),
                if (archived.isNotEmpty) ...[
                  ListTile(
                    title: Text(l10n.archivedAccounts(archived.length)),
                    trailing: Icon(
                      _showArchived ? Icons.expand_less : Icons.expand_more,
                    ),
                    onTap: () => setState(() => _showArchived = !_showArchived),
                  ),
                  if (_showArchived)
                    for (final a in archived) AccountTile(account: a),
                ],
              ],
            ),
    );
  }
}

class AccountTile extends ConsumerWidget {
  const AccountTile({super.key, required this.account});

  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currency = ref.watch(currencyProvider);
    final owner = (ref.watch(profilesProvider).value ?? const [])
        .where((p) => p.id == account.ownerProfileId)
        .firstOrNull;
    final negative = account.balanceMinor < 0;
    return ListTile(
      minTileHeight: 68,
      leading: CircleAvatar(
        backgroundColor: owner == null
            ? theme.colorScheme.secondaryContainer
            : Color(owner.color).withValues(alpha: 0.25),
        child: Icon(accountKindIcon(account.kind)),
      ),
      title: Text(
        account.name,
        style: account.archived
            ? TextStyle(color: theme.colorScheme.outline)
            : null,
      ),
      subtitle: Row(
        children: [
          if (owner != null) ...[
            ProfileAvatar(profile: owner, radius: 8),
            const SizedBox(width: 6),
          ],
          Text(accountKindLabel(l10n, account.kind)),
        ],
      ),
      trailing: Text(
        Money.format(account.balanceMinor, currency),
        textDirection: TextDirection.ltr,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: negative ? theme.colorScheme.error : null,
        ),
      ),
      onTap: () => context.push(Routes.account(account.id)),
    );
  }
}
