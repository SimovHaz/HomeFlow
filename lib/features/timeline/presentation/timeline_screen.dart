import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/household_scope.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/date_label.dart';
import '../../../core/widgets/labels.dart';
import '../../../core/widgets/profile_avatar.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../accounts/data/account_repository.dart';
import '../../categories/data/category_repository.dart';
import '../../household/data/household_repository.dart';
import '../../profiles/data/profile_repository.dart';
import '../../profiles/presentation/profile_switcher.dart';
import '../../recurring/data/recurring_repository.dart';
import '../../recurring/presentation/scheduled_entry_tile.dart';
import '../../transactions/data/transaction_repository.dart';
import '../../transactions/domain/timeline.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/presentation/quick_add_sheet.dart';
import '../../transactions/presentation/txn_tile.dart';

class TimelineFilterNotifier extends Notifier<TxFilter> {
  @override
  TxFilter build() => const TxFilter();

  void update(TxFilter Function(TxFilter) change) => state = change(state);
}

final timelineFilterProvider =
    NotifierProvider<TimelineFilterNotifier, TxFilter>(
      TimelineFilterNotifier.new,
    );

/// Transactions matching the timeline filter.
final filteredTxnsProvider = Provider<AsyncValue<List<Txn>>>((ref) {
  final filter = ref.watch(timelineFilterProvider);
  final source = filter.month == null
      ? ref.watch(recentTxnsProvider)
      : ref.watch(monthTxnsProvider(filter.month!));
  return source.whenData(
    (list) => [
      for (final t in list)
        if (filter.matches(t)) t,
    ],
  );
});

class TimelineScreen extends ConsumerWidget {
  const TimelineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final household = ref.watch(currentHouseholdProvider).value;
    final filter = ref.watch(timelineFilterProvider);
    final txns = ref.watch(filteredTxnsProvider);
    final currency = ref.watch(currencyProvider);
    final groups = groupByDay(txns.value ?? const []);

    return Scaffold(
      appBar: AppBar(
        title: Text(household?.name ?? l10n.navTimeline),
        actions: [
          IconButton(
            tooltip: l10n.scheduledPayments,
            icon: const Icon(Icons.event_repeat),
            onPressed: () => context.push(Routes.recurring),
          ),
          IconButton(
            tooltip: l10n.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(Routes.settings),
          ),
          const ProfileSwitcherButton(),
          const SizedBox(width: 8),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: AwaitingConfirmationCard()),
          if (filter.isEmpty) const SliverToBoxAdapter(child: _ComingUp()),
          const SliverToBoxAdapter(child: _FilterBar()),
          if (txns.isLoading && !txns.hasValue)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (txns.hasError)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: Text(l10n.somethingWentWrong(txns.error!))),
            )
          else if (groups.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _EmptyTimeline(filtered: !filter.isEmpty),
            )
          else
            SliverList.builder(
              itemCount: groups.length,
              itemBuilder: (context, i) {
                final g = groups[i];
                final spent = g.txns
                    .where((t) => t.type == TxType.expense)
                    .fold<int>(0, (s, t) => s + t.amountMinor);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        16,
                        16,
                        16,
                        4,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              relativeDayLabel(context, g.day),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (spent > 0)
                            Text(
                              l10n.spentAmount(Money.format(spent, currency)),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                    for (final t in g.txns) TxnTile(txn: t),
                  ],
                );
              },
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

/// The next few scheduled payments, as a compact horizontal strip.
class _ComingUp extends ConsumerWidget {
  const _ComingUp();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currency = ref.watch(currencyProvider);
    final today = DateTime.now();
    final items = [
      for (final u in ref.watch(upcomingProvider(7)))
        if (!u.isAwaitingConfirmation(today)) u,
    ];
    final categories = ref.watch(categoryMapProvider);
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 6),
          child: Text(
            l10n.comingUp,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final u = items[i];
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => context.push(Routes.recurringEdit(u.payment.id)),
                child: Container(
                  width: 150,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${categories[u.payment.categoryId]?.emoji ?? '📅'} '
                        '${u.payment.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge,
                      ),
                      const Spacer(),
                      Text(
                        Money.format(u.amountMinor, currency),
                        maxLines: 1,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        relativeDayLabel(context, u.dueDate),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _FilterBar extends ConsumerWidget {
  const _FilterBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final filter = ref.watch(timelineFilterProvider);
    final notifier = ref.read(timelineFilterProvider.notifier);
    final profiles = ref.watch(profilesProvider).value ?? const [];
    final accounts = ref.watch(allAccountsProvider).value ?? const [];
    final profile = profiles.where((p) => p.id == filter.profileId).firstOrNull;
    final account = accounts.where((a) => a.id == filter.accountId).firstOrNull;

    Future<T?> pick<T>(List<(T?, String, Widget?)> options) =>
        showModalBottomSheet<T?>(
          context: context,
          showDragHandle: true,
          builder: (context) => SafeArea(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (value, label, icon) in options)
                    ListTile(
                      minTileHeight: 56,
                      leading: icon,
                      title: Text(label),
                      onTap: () => Navigator.of(context).pop(value),
                    ),
                ],
              ),
            ),
          ),
        );

    Widget chip({
      required String label,
      required bool active,
      required VoidCallback onTap,
      required VoidCallback onClear,
      Widget? avatar,
    }) => Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: active
          ? InputChip(
              avatar: avatar,
              label: Text(label),
              selected: true,
              onPressed: onTap,
              onDeleted: onClear,
            )
          : ActionChip(
              avatar: avatar,
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(label),
                  const Icon(Icons.arrow_drop_down, size: 18),
                ],
              ),
              onPressed: onTap,
            ),
    );

    final now = DateTime.now();
    final months = [
      for (var i = 0; i < 12; i++) Dates.addMonths(Dates.monthStart(now), -i),
    ];

    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 4),
        children: [
          if (profiles.length > 1)
            chip(
              label: profile?.name ?? l10n.filterParent,
              active: profile != null,
              avatar: profile == null
                  ? null
                  : ProfileAvatar(profile: profile, radius: 10),
              onTap: () async {
                final id = await pick<String>([
                  for (final p in profiles)
                    (p.id, p.name, ProfileAvatar(profile: p)),
                ]);
                if (id != null) {
                  notifier.update((f) => f.copyWith(profileId: () => id));
                }
              },
              onClear: () =>
                  notifier.update((f) => f.copyWith(profileId: () => null)),
            ),
          chip(
            label: account?.name ?? l10n.filterAccount,
            active: account != null,
            onTap: () async {
              final id = await pick<String>([
                for (final a in accounts)
                  (a.id, a.name, Icon(accountKindIcon(a.kind))),
              ]);
              if (id != null) {
                notifier.update((f) => f.copyWith(accountId: () => id));
              }
            },
            onClear: () =>
                notifier.update((f) => f.copyWith(accountId: () => null)),
          ),
          chip(
            label: filter.type == null
                ? l10n.filterType
                : txTypeLabel(l10n, filter.type!),
            active: filter.type != null,
            onTap: () async {
              final t = await pick<TxType>([
                for (final t in quickAddTypes)
                  (t, txTypeLabel(l10n, t), Icon(txTypeIcon(t))),
              ]);
              if (t != null) notifier.update((f) => f.copyWith(type: () => t));
            },
            onClear: () => notifier.update((f) => f.copyWith(type: () => null)),
          ),
          chip(
            label: filter.month == null
                ? l10n.filterMonth
                : monthLabel(context, filter.month!),
            active: filter.month != null,
            onTap: () async {
              final m = await pick<DateTime>([
                for (final m in months) (m, monthLabel(context, m), null),
              ]);
              if (m != null) notifier.update((f) => f.copyWith(month: () => m));
            },
            onClear: () =>
                notifier.update((f) => f.copyWith(month: () => null)),
          ),
        ],
      ),
    );
  }
}

class _EmptyTimeline extends StatelessWidget {
  const _EmptyTimeline({required this.filtered});

  final bool filtered;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            filtered ? Icons.filter_alt_off_outlined : Icons.edit_note,
            size: 56,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(
            filtered ? l10n.noMatches : l10n.timelineEmpty,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
          if (!filtered) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: const Icon(Icons.add),
              label: Text(l10n.addFirstEntry),
              onPressed: () => showQuickAddSheet(context),
            ),
          ],
        ],
      ),
    );
  }
}
