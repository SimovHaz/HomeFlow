import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/household_scope.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/labels.dart';
import '../../../core/widgets/profile_avatar.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../accounts/data/account_repository.dart';
import '../../categories/data/category_repository.dart';
import '../../profiles/data/profile_repository.dart';
import '../../profiles/domain/profile.dart';
import '../data/transaction_repository.dart';
import '../domain/transaction.dart';
import 'quick_add_sheet.dart';

Color flowColor(BuildContext context, MoneyFlow f) {
  final c = Theme.of(context).extension<MoneyColors>()!;
  return switch (f) {
    MoneyFlow.incoming => c.incoming,
    MoneyFlow.outgoing => c.outgoing,
    MoneyFlow.internal => c.internal,
  };
}

/// Signed amount as the household sees it: "−€12", "+€50", "€100" (internal).
String txnAmountText(Txn t, String currency) => switch (t.flow) {
  MoneyFlow.incoming => Money.formatSigned(t.amountMinor.abs(), currency),
  MoneyFlow.outgoing => Money.formatSigned(-t.amountMinor.abs(), currency),
  MoneyFlow.internal => Money.format(t.amountMinor, currency),
};

/// Title for a transaction: its note, else its category, else its type.
String txnTitle(AppLocalizations l10n, Txn t, WidgetRef ref) {
  if (t.note.trim().isNotEmpty) return t.note.trim();
  final cat = ref.watch(categoryMapProvider)[t.categoryId];
  if (cat != null && t.type != TxType.transfer) {
    return categoryLabel(l10n, cat);
  }
  return txTypeLabel(l10n, t.type);
}

/// One timeline row: icon, title, "who · account · method", and the amount.
class TxnTile extends ConsumerWidget {
  const TxnTile({super.key, required this.txn, this.showTime = true});

  final Txn txn;
  final bool showTime;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currency = ref.watch(currencyProvider);
    final accounts = ref.watch(accountMapProvider);
    final cat = ref.watch(categoryMapProvider)[txn.categoryId];
    final profile = (ref.watch(profilesProvider).value ?? const <Profile>[])
        .where((p) => p.id == txn.profileId)
        .firstOrNull;
    final color = flowColor(context, txn.flow);

    final from = accounts[txn.accountId]?.name ?? '?';
    final to = txn.toAccountId == null ? null : accounts[txn.toAccountId]?.name;
    final accountText = to == null ? from : '$from → $to';
    final parts = <String>[
      accountText,
      if (txn.paymentMethod != null && txn.type == TxType.expense)
        methodLabel(l10n, txn.paymentMethod!),
      if (txn.source == TxSource.recurring) l10n.scheduled,
    ];

    final leading = txn.type != TxType.transfer && cat != null
        ? CircleAvatar(
            radius: 22,
            backgroundColor: Color(cat.color).withValues(alpha: 0.18),
            child: Text(cat.emoji, style: const TextStyle(fontSize: 20)),
          )
        : CircleAvatar(
            radius: 22,
            backgroundColor: color.withValues(alpha: 0.15),
            foregroundColor: color,
            child: Icon(txTypeIcon(txn.type), size: 22),
          );

    return InkWell(
      onTap: () => showTxnDetails(context, txn),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                leading,
                if (profile != null)
                  PositionedDirectional(
                    end: -4,
                    bottom: -4,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: theme.colorScheme.surface,
                          width: 2,
                        ),
                      ),
                      child: ProfileAvatar(profile: profile, radius: 9),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    txnTitle(l10n, txn, ref),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    parts.join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  txnAmountText(txn, currency),
                  textDirection: TextDirection.ltr,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (showTime)
                  Text(
                    DateFormat.Hm().format(txn.occurredAt),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Details with edit / delete.
Future<void> showTxnDetails(BuildContext context, Txn txn) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => _TxnDetails(txn: txn),
    );

class _TxnDetails extends ConsumerWidget {
  const _TxnDetails({required this.txn});

  final Txn txn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currency = ref.watch(currencyProvider);
    final accounts = ref.watch(accountMapProvider);
    final cat = ref.watch(categoryMapProvider)[txn.categoryId];
    final refundFor = ref.watch(categoryMapProvider)[txn.refundForCategoryId];
    final profile = (ref.watch(profilesProvider).value ?? const <Profile>[])
        .where((p) => p.id == txn.profileId)
        .firstOrNull;
    final locale = Localizations.localeOf(context).toLanguageTag();

    Widget row(IconData icon, String label, String value) => ListTile(
      dense: true,
      leading: Icon(icon),
      title: Text(label),
      trailing: Text(value, style: theme.textTheme.bodyLarge),
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              txnAmountText(txn, currency),
              textDirection: TextDirection.ltr,
              style: theme.textTheme.displaySmall?.copyWith(
                color: flowColor(context, txn.flow),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(txnTitle(l10n, txn, ref), style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            row(
              txTypeIcon(txn.type),
              l10n.typeLabel,
              txTypeLabel(l10n, txn.type),
            ),
            if (profile != null)
              row(Icons.person_outline, l10n.parentLabel, profile.name),
            row(
              Icons.account_balance_wallet_outlined,
              l10n.accountLabel,
              accounts[txn.accountId]?.name ?? '?',
            ),
            if (txn.toAccountId != null)
              row(
                Icons.east,
                l10n.toAccountLabel,
                accounts[txn.toAccountId]?.name ?? '?',
              ),
            if (cat != null)
              row(
                Icons.label_outline,
                l10n.categoryLabel,
                '${cat.emoji} ${categoryLabel(l10n, cat)}',
              ),
            if (txn.isRefund && refundFor != null)
              row(
                Icons.undo,
                l10n.refundFor,
                '${refundFor.emoji} ${categoryLabel(l10n, refundFor)}',
              ),
            if (txn.paymentMethod != null)
              row(
                methodIcon(txn.paymentMethod!),
                l10n.methodLabel,
                methodLabel(l10n, txn.paymentMethod!),
              ),
            row(
              Icons.schedule,
              l10n.dateLabel,
              DateFormat.yMMMd(locale).add_Hm().format(txn.occurredAt),
            ),
            if (txn.source == TxSource.recurring)
              ListTile(
                dense: true,
                leading: const Icon(Icons.event_repeat),
                title: Text(l10n.recordedFromSchedule),
              ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        foregroundColor: theme.colorScheme.error,
                      ),
                      icon: const Icon(Icons.delete_outline),
                      label: Text(l10n.delete),
                      onPressed: () => _delete(context, ref),
                    ),
                  ),
                  ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        icon: const Icon(Icons.edit_outlined),
                        label: Text(l10n.edit),
                        onPressed: () {
                          Navigator.of(context).pop();
                          showQuickAddSheet(context, editing: txn);
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteTxnTitle),
        content: Text(l10n.deleteTxnBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final hid = ref.read(householdIdProvider);
    if (hid == null) return;
    ref.read(transactionRepositoryProvider).delete(hid, txn);
    HapticFeedback.mediumImpact();
    if (context.mounted) Navigator.of(context).pop();
  }
}
