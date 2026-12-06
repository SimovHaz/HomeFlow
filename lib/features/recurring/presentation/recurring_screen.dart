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
    final upcomingTotal = upcoming.fold<int>(0, (s, u) => s + u.amountMinor);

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
                        Money.format(upcomingTotal, currency),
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
                        Money.format(u.amountMinor, currency),
                        style: theme.textTheme.bodyLarge,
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
        child: Text(cat?.emoji ?? '📅', style: const TextStyle(fontSize: 20)),
      ),
      title: Text(payment.name),
      subtitle: Text(
        [
          frequencyLabel(l10n, payment.frequency),
          if (active) l10n.nextOn(shortDate(context, payment.nextDueDate)),
          if (!active) recurringStatusLabel(l10n, payment.status),
          ?account?.name,
          if (!payment.autoRecord) l10n.manualShort,
        ].join(' · '),
        maxLines: 2,
      ),
      trailing: Text(
        Money.format(amount, currency),
        textDirection: TextDirection.ltr,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: active ? null : theme.colorScheme.outline,
        ),
      ),
      onTap: () => context.push(Routes.recurringEdit(payment.id)),
    );
  }
}
