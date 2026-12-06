import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/household_scope.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/date_label.dart';
import '../../../core/widgets/labels.dart';
import '../../../core/widgets/text_controller_scope.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../../profiles/data/active_profile.dart';
import '../../profiles/data/profile_repository.dart';
import '../../transactions/data/transaction_repository.dart';
import '../../transactions/domain/timeline.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/presentation/quick_add_sheet.dart';
import '../../transactions/presentation/txn_tile.dart';
import '../data/account_repository.dart';
import '../domain/account.dart';
import 'account_editor_sheet.dart';

class AccountDetailScreen extends ConsumerWidget {
  const AccountDetailScreen({super.key, required this.accountId});

  final String accountId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final account = ref.watch(accountMapProvider)[accountId];
    final currency = ref.watch(currencyProvider);
    final txns = ref.watch(accountTxnsProvider(accountId));
    if (account == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final owner = (ref.watch(profilesProvider).value ?? const [])
        .where((p) => p.id == account.ownerProfileId)
        .firstOrNull;
    final groups = groupByDay(txns.value ?? const []);

    return Scaffold(
      appBar: AppBar(
        title: Text(account.name),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) => switch (v) {
              'edit' => showAccountEditorSheet(context, account: account),
              'adjust' => _adjust(context, ref, account),
              'archive' => _archive(context, ref, account),
              _ => null,
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'edit', child: Text(l10n.editAccount)),
              PopupMenuItem(value: 'adjust', child: Text(l10n.adjustBalance)),
              PopupMenuItem(
                value: 'archive',
                child: Text(account.archived ? l10n.unarchive : l10n.archive),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          const SizedBox(height: 8),
          Center(
            child: Text(
              Money.format(account.balanceMinor, currency),
              textDirection: TextDirection.ltr,
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: account.balanceMinor < 0
                    ? theme.colorScheme.error
                    : null,
              ),
            ),
          ),
          Center(
            child: Text(
              '${accountKindLabel(l10n, account.kind)} · '
              '${owner?.name ?? l10n.sharedAccount}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (!account.archived)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  _Action(
                    icon: txTypeIcon(TxType.income),
                    label: l10n.txIncome,
                    onTap: () => showQuickAddSheet(
                      context,
                      type: TxType.income,
                      accountId: account.id,
                    ),
                  ),
                  _Action(
                    icon: txTypeIcon(TxType.expense),
                    label: l10n.txExpense,
                    onTap: () => showQuickAddSheet(
                      context,
                      type: TxType.expense,
                      accountId: account.id,
                    ),
                  ),
                  _Action(
                    icon: Icons.swap_horiz,
                    label: l10n.txTransfer,
                    onTap: () => showQuickAddSheet(
                      context,
                      type: TxType.transfer,
                      accountId: account.id,
                    ),
                  ),
                  _Action(
                    icon: Icons.tune,
                    label: l10n.adjustShort,
                    onTap: () => _adjust(context, ref, account),
                  ),
                ],
              ),
            ),
          SectionHeader(l10n.history),
          if (txns.isLoading && !txns.hasValue)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (txns.hasValue && groups.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(child: Text(l10n.nothingYet)),
            ),
          for (final g in groups) ...[
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 4),
              child: Text(
                relativeDayLabel(context, g.day),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            for (final t in g.txns) TxnTile(txn: t),
          ],
        ],
      ),
    );
  }

  Future<void> _archive(
    BuildContext context,
    WidgetRef ref,
    Account account,
  ) async {
    final hid = ref.read(householdIdProvider);
    if (hid == null) return;
    await ref
        .read(accountRepositoryProvider)
        .setArchived(hid, account.id, !account.archived);
  }

  /// Asks for the real balance and records the difference as an adjustment.
  Future<void> _adjust(
    BuildContext context,
    WidgetRef ref,
    Account account,
  ) async {
    final l10n = AppLocalizations.of(context);
    final currency = ref.read(currencyProvider);
    final value = await showDialog<int>(
      context: context,
      builder: (context) => TextControllerScope(
        initialText: Money.toInput(account.balanceMinor.abs())
            .replaceFirst(RegExp('^'), account.balanceMinor < 0 ? '-' : ''),
        builder: (context, controller) => AlertDialog(
          title: Text(l10n.adjustBalance),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.adjustBalanceHelp),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.actualBalance,
                  suffixText: currency,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(context)
                      .pop(Money.parseSignedMinor(controller.text)),
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
    final delta = value == null ? 0 : value - account.balanceMinor;
    if (delta == 0) return;
    final hid = ref.read(householdIdProvider);
    final uid = ref.read(authRepositoryProvider).currentUser?.uid;
    final profileId = ref.read(activeProfileProvider)?.id;
    if (hid == null || uid == null || profileId == null) return;
    ref
        .read(transactionRepositoryProvider)
        .add(
          hid,
          Txn(
            id: '',
            type: TxType.adjustment,
            amountMinor: delta,
            accountId: account.id,
            profileId: profileId,
            occurredAt: DateTime.now(),
            createdByUid: uid,
          ),
        );
    HapticFeedback.mediumImpact();
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: scheme.secondaryContainer,
                foregroundColor: scheme.onSecondaryContainer,
                child: Icon(icon),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
