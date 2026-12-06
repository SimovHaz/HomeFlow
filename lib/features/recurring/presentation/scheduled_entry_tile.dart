import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/household_scope.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/date_label.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../../categories/data/category_repository.dart';
import '../data/recurring_repository.dart';
import '../domain/recurring_payment.dart';

/// Card linking to scheduled payments, with what's next.
class ScheduledEntryTile extends ConsumerWidget {
  const ScheduledEntryTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final currency = ref.watch(currencyProvider);
    final payments = ref.watch(recurringPaymentsProvider).value ?? const [];
    final active = payments
        .where((p) => p.status == RecurringStatus.active)
        .length;
    final next = ref.watch(upcomingProvider(31)).firstOrNull;
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      child: ListTile(
        minTileHeight: 64,
        leading: const Icon(Icons.event_repeat),
        title: Text(l10n.scheduledPayments),
        subtitle: Text(
          next == null
              ? l10n.activeCount(active)
              : l10n.nextPayment(
                  next.payment.name,
                  Money.format(next.amountMinor, currency),
                  relativeDayLabel(context, next.dueDate),
                ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(Routes.recurring),
      ),
    );
  }
}

/// Shown at the top of the timeline when manual payments need a tap.
class AwaitingConfirmationCard extends ConsumerWidget {
  const AwaitingConfirmationCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currency = ref.watch(currencyProvider);
    final items = ref.watch(awaitingConfirmationProvider);
    final categories = ref.watch(categoryMapProvider);
    if (items.isEmpty) return const SizedBox.shrink();
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      elevation: 0,
      color: theme.colorScheme.tertiaryContainer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 0),
            child: Text(
              l10n.toConfirm,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onTertiaryContainer,
              ),
            ),
          ),
          for (final u in items)
            ListTile(
              leading: Text(
                categories[u.payment.categoryId]?.emoji ?? '📅',
                style: const TextStyle(fontSize: 24),
              ),
              title: Text(u.payment.name),
              subtitle: Text(
                '${Money.format(u.amountMinor, currency)} · '
                '${relativeDayLabel(context, u.dueDate)}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: l10n.skip,
                    icon: const Icon(Icons.close),
                    onPressed: () =>
                        confirmOccurrence(context, ref, u, record: false),
                  ),
                  IconButton.filled(
                    tooltip: l10n.confirm,
                    icon: const Icon(Icons.check),
                    onPressed: () => confirmOccurrence(context, ref, u),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Records (or skips) the next due occurrence of a manual payment.
Future<void> confirmOccurrence(
  BuildContext context,
  WidgetRef ref,
  UpcomingPayment u, {
  bool record = true,
}) async {
  final l10n = AppLocalizations.of(context);
  final hid = ref.read(householdIdProvider);
  final uid = ref.read(authRepositoryProvider).currentUser?.uid;
  if (hid == null || uid == null) return;
  HapticFeedback.mediumImpact();
  try {
    await ref
        .read(recurringRepositoryProvider)
        .processDue(
          hid,
          u.payment,
          today: DateTime.now(),
          uid: uid,
          onlyNext: true,
          record: record,
        );
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.needsConnection)));
    }
  }
}
