import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/household_scope.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/date_label.dart';
import '../../../core/widgets/labels.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../accounts/data/account_repository.dart';
import '../../categories/data/category_repository.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/presentation/txn_tile.dart';
import '../data/recurring_repository.dart';
import '../domain/recurring_payment.dart';
import 'scheduled_entry_tile.dart';

class RecurringScreen extends ConsumerWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currency = ref.watch(currencyProvider);
    final async = ref.watch(recurringPaymentsProvider);
    final payments = async.value ?? const <RecurringPayment>[];
    final upcoming = ref.watch(upcomingProvider(30));
    // Money in minus money out; moves between accounts don't count.
    final upcomingTotal = upcoming.fold<int>(
      0,
      (s, u) => s + signedScheduledAmount(u.payment.type, u.amountMinor),
    );

    List<RecurringPayment> withStatus(Set<RecurringStatus> s) => [
      for (final p in payments)
        if (s.contains(p.status)) p,
    ];
    final active = withStatus({RecurringStatus.active});
    final paused = withStatus({RecurringStatus.paused});
    final stopped = withStatus({
      RecurringStatus.cancelled,
      RecurringStatus.ended,
    });

    return Scaffold(
      appBar: AppBar(title: Text(l10n.scheduledPayments)),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: Text(l10n.addScheduled),
        onPressed: () => context.push(Routes.recurringNew),
      ),
      body: async.isLoading && !async.hasValue
          ? const Center(child: CircularProgressIndicator())
          : payments.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.event_repeat,
                      size: 56,
                      color: theme.colorScheme.outline,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.noScheduledHint,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                const AwaitingConfirmationCard(),
                if (upcoming.isNotEmpty) ...[
                  SectionHeader(
                    l10n.next30Days,
                    trailing: Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: Text(
                        Money.formatSigned(upcomingTotal, currency),
                        textDirection: TextDirection.ltr,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                  ),
                  for (final u in upcoming.take(8))
                    ListTile(
                      dense: true,
                      leading: SizedBox(
                        width: 64,
                        child: Text(
                          shortDate(context, u.dueDate),
                          style: theme.textTheme.labelLarge,
                        ),
                      ),
                      title: Text(u.payment.name),
                      trailing: Text(
                        scheduledAmountText(
                          u.payment.type,
                          u.amountMinor,
                          currency,
                        ),
                        textDirection: TextDirection.ltr,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: scheduledColor(context, u.payment.type),
                        ),
                      ),
                      onTap: () =>
                          context.push(Routes.recurringEdit(u.payment.id)),
                    ),
                ],
                if (active.isNotEmpty) ...[
                  SectionHeader(l10n.statusActive),
                  for (final p in active) RecurringTile(payment: p),
                ],
                if (paused.isNotEmpty) ...[
                  SectionHeader(l10n.statusPaused),
                  for (final p in paused) RecurringTile(payment: p),
                ],
                if (stopped.isNotEmpty) ...[
                  SectionHeader(l10n.stoppedSection),
                  for (final p in stopped) RecurringTile(payment: p),
                ],
              ],
            ),
    );
  }
}

class RecurringTile extends ConsumerWidget {
  const RecurringTile({super.key, required this.payment});

  final RecurringPayment payment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currency = ref.watch(currencyProvider);
    final cat = ref.watch(categoryMapProvider)[payment.categoryId];
    final account = ref.watch(accountMapProvider)[payment.accountId];
    final versions =
        ref.watch(recurringVersionsProvider(payment.id)).value ?? const [];
    final amount =
        amountOn(payment.nextDueDate, versions) ?? payment.currentAmountMinor;
    final active = payment.status == RecurringStatus.active;
    return ListTile(
      minTileHeight: 68,
      leading: CircleAvatar(
        backgroundColor: cat == null
            ? theme.colorScheme.secondaryContainer
            : Color(cat.color).withValues(alpha: 0.18),
        child: payment.type == TxType.transfer || cat == null
            ? Icon(txTypeIcon(payment.type), size: 20)
            : Text(cat.emoji, style: const TextStyle(fontSize: 20)),
      ),
      title: Text(payment.name),
      subtitle: Text(
        [
          frequencyLabel(l10n, payment.frequency),
          if (active) l10n.nextOn(shortDate(context, payment.nextDueDate)),
          if (!active) recurringStatusLabel(l10n, payment.status),
          if (payment.type == TxType.transfer)
            '${account?.name ?? '?'} → '
                '${ref.watch(accountMapProvider)[payment.toAccountId]?.name ?? '?'}'
          else
            ?account?.name,
          if (!payment.autoRecord) l10n.manualShort,
        ].join(' · '),
        maxLines: 2,
      ),
      trailing: Text(
        scheduledAmountText(payment.type, amount, currency),
        textDirection: TextDirection.ltr,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: active
              ? scheduledColor(context, payment.type)
              : theme.colorScheme.outline,
        ),
      ),
      onTap: () => context.push(Routes.recurringEdit(payment.id)),
    );
  }
}

/// +amount for money in, -amount for money out, 0 for moves.
int signedScheduledAmount(TxType type, int amount) => switch (type) {
  TxType.income => amount,
  TxType.expense => -amount,
  _ => 0,
};

String scheduledAmountText(TxType type, int amount, String currency) =>
    type == TxType.transfer
    ? Money.format(amount, currency)
    : Money.formatSigned(signedScheduledAmount(type, amount), currency);

Color? scheduledColor(BuildContext context, TxType type) => switch (type) {
  TxType.income => flowColor(context, MoneyFlow.incoming),
  TxType.transfer => flowColor(context, MoneyFlow.internal),
  _ => null,
};
