import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/household_scope.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/date_label.dart';
import '../../../core/widgets/labels.dart';
import '../../../core/widgets/profile_avatar.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../accounts/data/account_repository.dart';
import '../../categories/data/category_repository.dart';
import '../../profiles/data/profile_repository.dart';
import '../../profiles/presentation/profile_switcher.dart';
import '../../recurring/data/recurring_repository.dart';
import '../../transactions/data/transaction_repository.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/presentation/txn_tile.dart';
import '../domain/monthly_summary.dart';

/// How many months the trend chart shows (selected month included).
const _trendMonths = 6;

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  DateTime _month = Dates.monthStart(DateTime.now());
  String? _expandedCategory = '';

  bool get _isCurrentMonth => Dates.sameMonth(_month, DateTime.now());

  void _shift(int n) => setState(() {
    _month = Dates.addMonths(_month, n);
    _expandedCategory = '';
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currency = ref.watch(currencyProvider);
    final range = ref.watch(
      txnRangeProvider((month: _month, months: _trendMonths - 1)),
    );
    final all = range.value ?? const <Txn>[];
    final thisMonth = [
      for (final t in all)
        if (Dates.sameMonth(t.occurredAt, _month)) t,
    ];
    final prevMonth = Dates.addMonths(_month, -1);
    final owners = {
      for (final a in ref.watch(accountMapProvider).values)
        a.id: a.ownerProfileId,
    };
    final s = MonthlySummary.from(thisMonth, accountOwners: owners);
    final prev = MonthlySummary.from([
      for (final t in all)
        if (Dates.sameMonth(t.occurredAt, prevMonth)) t,
    ], accountOwners: owners);
    final trend = [
      for (var i = _trendMonths - 1; i >= 0; i--)
        (
          Dates.addMonths(_month, -i),
          MonthlySummary.from([
            for (final t in all)
              if (Dates.sameMonth(t.occurredAt, Dates.addMonths(_month, -i))) t,
          ]).totalExpenses,
        ),
    ];

    String fmt(int v) => Money.format(v, currency);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navReports),
        actions: const [ProfileSwitcherButton(), SizedBox(width: 8)],
      ),
      body: Column(
        children: [
          // Month selector
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _shift(-1),
                ),
                Expanded(
                  child: Text(
                    monthLabel(context, _month),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: _isCurrentMonth ? null : () => _shift(1),
                ),
              ],
            ),
          ),
          Expanded(
            child: range.isLoading && !range.hasValue
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.only(bottom: 32),
                    children: [
                      _SummaryCard(summary: s, previous: prev),
                      SectionHeader(l10n.spendingTrend),
                      _TrendChart(
                        data: trend,
                        selected: _month,
                        onSelect: (m) => setState(() => _month = m),
                      ),
                      if (thisMonth.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(32),
                          child: Center(child: Text(l10n.noDataThisMonth)),
                        )
                      else ...[
                        if (s.expensesByCategory.isNotEmpty) ...[
                          SectionHeader(l10n.byCategory),
                          ..._categoryBars(context, s, prev, thisMonth, fmt),
                        ],
                        ..._parentSection(context, s, fmt),
                        ..._incomeBars(context, s, thisMonth, fmt),
                        if (s.totalExpenses > 0) ...[
                          SectionHeader(l10n.cashVsCard),
                          _StackedBar(
                            parts: [
                              for (final m in [
                                PaymentMethod.cash,
                                PaymentMethod.card,
                                PaymentMethod.bankTransfer,
                                null,
                              ])
                                if ((s.expensesByMethod[m] ?? 0) > 0)
                                  (
                                    m == null
                                        ? l10n.unspecified
                                        : methodLabel(l10n, m),
                                    s.expensesByMethod[m]!,
                                    _methodColor(theme, m),
                                  ),
                            ],
                            format: fmt,
                          ),
                          SectionHeader(l10n.scheduledVsOccasional),
                          _StackedBar(
                            parts: [
                              if (s.scheduledExpenses > 0)
                                (
                                  l10n.scheduled,
                                  s.scheduledExpenses,
                                  theme.colorScheme.tertiary,
                                ),
                              if (s.occasionalExpenses > 0)
                                (
                                  l10n.occasional,
                                  s.occasionalExpenses,
                                  theme.colorScheme.primary,
                                ),
                            ],
                            format: fmt,
                          ),
                          SectionHeader(l10n.byAccount),
                          ..._accountBars(context, s, fmt),
                        ],
                        if (s.balanceChangeByAccount.isNotEmpty) ...[
                          SectionHeader(l10n.balanceChanges),
                          ..._balanceChanges(context, s),
                        ],
                      ],
                      if (_isCurrentMonth) ..._upcoming(context, fmt),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Color _methodColor(ThemeData theme, PaymentMethod? m) => switch (m) {
    PaymentMethod.cash => const Color(0xFF43A047),
    PaymentMethod.card => theme.colorScheme.primary,
    PaymentMethod.bankTransfer => const Color(0xFF5C6BC0),
    null => theme.colorScheme.outline,
  };

  List<Widget> _categoryBars(
    BuildContext context,
    MonthlySummary s,
    MonthlySummary prev,
    List<Txn> txns,
    String Function(int) fmt,
  ) {
    final l10n = AppLocalizations.of(context);
    final cats = ref.watch(categoryMapProvider);
    final entries =
        s.expensesByCategory.entries.where((e) => e.value > 0).toList()
          ..sort((a, b) => b.value.compareTo(a.value));
    if (entries.isEmpty) return [];
    final max = entries.first.value;
    return [
      for (final e in entries) ...[
        _BarRow(
          leading: Text(
            cats[e.key]?.emoji ?? '🏷️',
            style: const TextStyle(fontSize: 20),
          ),
          label: cats[e.key] == null
              ? l10n.uncategorized
              : categoryLabel(l10n, cats[e.key]!),
          value: e.value,
          max: max,
          color: Color(cats[e.key]?.color ?? 0xFF9E9E9E),
          valueText: fmt(e.value),
          caption: _deltaText(l10n, e.value, prev.expensesByCategory[e.key]),
          expanded: _expandedCategory == e.key,
          onTap: () => setState(
            () => _expandedCategory = _expandedCategory == e.key ? '' : e.key,
          ),
        ),
        if (_expandedCategory == e.key)
          for (final t in txns)
            if ((t.type == TxType.expense && t.categoryId == e.key) ||
                (t.isRefund &&
                    (t.refundForCategoryId ?? refundCategoryId) == e.key))
              TxnTile(txn: t),
      ],
    ];
  }

  List<Widget> _incomeBars(
    BuildContext context,
    MonthlySummary s,
    List<Txn> txns,
    String Function(int) fmt,
  ) {
    final l10n = AppLocalizations.of(context);
    final cats = ref.watch(categoryMapProvider);
    final entries =
        s.incomeByCategory.entries.where((e) => e.value > 0).toList()
          ..sort((a, b) => b.value.compareTo(a.value));
    if (entries.isEmpty) return [];
    final max = entries.first.value;
    return [
      SectionHeader(l10n.incomeByCategory),
      for (final e in entries) ...[
        _BarRow(
          leading: Text(
            cats[e.key]?.emoji ?? '➕',
            style: const TextStyle(fontSize: 20),
          ),
          label: cats[e.key] == null
              ? l10n.uncategorized
              : categoryLabel(l10n, cats[e.key]!),
          value: e.value,
          max: max,
          color: Color(cats[e.key]?.color ?? 0xFF9E9E9E),
          valueText: fmt(e.value),
          expanded: _expandedCategory == 'in:${e.key}',
          onTap: () => setState(
            () => _expandedCategory = _expandedCategory == 'in:${e.key}'
                ? ''
                : 'in:${e.key}',
          ),
        ),
        if (_expandedCategory == 'in:${e.key}')
          for (final t in txns)
            if (t.type == TxType.income && !t.isRefund && t.categoryId == e.key)
              TxnTile(txn: t),
      ],
    ];
  }

  String? _deltaText(AppLocalizations l10n, int now, int? before) {
    if (before == null || before == 0) return null;
    final pct = ((now - before) * 100 / before).round();
    if (pct == 0) return l10n.sameAsLastMonth;
    return l10n.vsLastMonth(pct > 0 ? '+$pct' : '$pct');
  }

  List<Widget> _parentSection(
    BuildContext context,
    MonthlySummary s,
    String Function(int) fmt,
  ) {
    final l10n = AppLocalizations.of(context);
    final profiles = ref.watch(profilesProvider).value ?? const [];
    if (s.expensesByProfile.isEmpty && s.takenByProfile.isEmpty) return [];
    final max = [
      ...s.expensesByProfile.values,
      ...s.takenByProfile.values,
    ].fold<int>(1, (m, v) => v > m ? v : m);
    return [
      SectionHeader(l10n.byParent),
      for (final p in profiles)
        if (s.expensesByProfile.containsKey(p.id) ||
            s.takenByProfile.containsKey(p.id)) ...[
          _BarRow(
            leading: ProfileAvatar(profile: p, radius: 14),
            label: l10n.parentSpent(p.name),
            value: s.expensesByProfile[p.id] ?? 0,
            max: max,
            color: Color(p.color),
            valueText: fmt(s.expensesByProfile[p.id] ?? 0),
          ),
          if ((s.takenByProfile[p.id] ?? 0) > 0)
            _BarRow(
              leading: const SizedBox(width: 28),
              label: l10n.parentTook(p.name),
              value: s.takenByProfile[p.id]!,
              max: max,
              color: Color(p.color).withValues(alpha: 0.45),
              valueText: fmt(s.takenByProfile[p.id]!),
            ),
        ],
    ];
  }

  List<Widget> _accountBars(
    BuildContext context,
    MonthlySummary s,
    String Function(int) fmt,
  ) {
    final accounts = ref.watch(accountMapProvider);
    final theme = Theme.of(context);
    final entries = s.expensesByAccount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (entries.isEmpty) return [];
    return [
      for (final e in entries)
        _BarRow(
          leading: Icon(
            accounts[e.key] == null
                ? Icons.help_outline
                : accountKindIcon(accounts[e.key]!.kind),
          ),
          label: accounts[e.key]?.name ?? '?',
          value: e.value,
          max: entries.first.value,
          color: theme.colorScheme.secondary,
          valueText: fmt(e.value),
        ),
    ];
  }

  List<Widget> _balanceChanges(BuildContext context, MonthlySummary s) {
    final accounts = ref.watch(accountMapProvider);
    final currency = ref.watch(currencyProvider);
    final colors = Theme.of(context).extension<MoneyColors>()!;
    final entries =
        s.balanceChangeByAccount.entries.where((e) => e.value != 0).toList()
          ..sort((a, b) => a.value.compareTo(b.value));
    return [
      for (final e in entries)
        ListTile(
          dense: true,
          leading: Icon(
            accounts[e.key] == null
                ? Icons.help_outline
                : accountKindIcon(accounts[e.key]!.kind),
          ),
          title: Text(accounts[e.key]?.name ?? '?'),
          trailing: Text(
            Money.formatSigned(e.value, currency),
            textDirection: TextDirection.ltr,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: e.value > 0 ? colors.incoming : colors.outgoing,
            ),
          ),
        ),
    ];
  }

  List<Widget> _upcoming(BuildContext context, String Function(int) fmt) {
    final l10n = AppLocalizations.of(context);
    final today = Dates.day(DateTime.now());
    final payments = ref.watch(recurringPaymentsProvider).value ?? const [];
    final versions = {
      for (final p in payments)
        p.id: ref.watch(recurringVersionsProvider(p.id)).value ?? const [],
    };
    final items = upcomingPayments(
      payments,
      versions,
      today,
      Dates.nextMonthStart(today),
    );
    if (items.isEmpty) return [];
    final total = items.fold<int>(0, (s, u) => s + u.amountMinor);
    return [
      SectionHeader(
        l10n.upcomingThisMonth,
        trailing: Padding(
          padding: const EdgeInsetsDirectional.only(end: 8),
          child: Text(fmt(total)),
        ),
      ),
      for (final u in items)
        ListTile(
          dense: true,
          leading: SizedBox(
            width: 64,
            child: Text(shortDate(context, u.dueDate)),
          ),
          title: Text(u.payment.name),
          trailing: Text(fmt(u.amountMinor)),
        ),
    ];
  }
}

class _SummaryCard extends ConsumerWidget {
  const _SummaryCard({required this.summary, required this.previous});

  final MonthlySummary summary;
  final MonthlySummary previous;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currency = ref.watch(currencyProvider);
    final colors = theme.extension<MoneyColors>()!;
    final before = previous.totalExpenses;
    final now = summary.totalExpenses;
    final diff = now - before;
    final taken = summary.takenByProfile.values.fold<int>(0, (a, b) => a + b);

    Widget stat(String label, int value, Color? color) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelMedium),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              Money.format(value, currency),
              textDirection: TextDirection.ltr,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.totalSpent, style: theme.textTheme.labelLarge),
            Text(
              Money.format(now, currency),
              textDirection: TextDirection.ltr,
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (before > 0)
              Row(
                children: [
                  Icon(
                    diff > 0 ? Icons.trending_up : Icons.trending_down,
                    size: 18,
                    color: diff > 0 ? colors.outgoing : colors.incoming,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      diff == 0
                          ? l10n.sameAsLastMonth
                          : l10n.comparedToLastMonth(
                              Money.formatSigned(diff, currency),
                              Money.format(before, currency),
                            ),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                stat(
                  l10n.totalIncoming,
                  summary.totalIncoming,
                  colors.incoming,
                ),
                stat(l10n.totalTaken, taken, null),
                stat(
                  l10n.net,
                  summary.net,
                  summary.net >= 0 ? colors.incoming : colors.outgoing,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Six-month spending bars. Tap a bar to jump to that month.
class _TrendChart extends ConsumerWidget {
  const _TrendChart({
    required this.data,
    required this.selected,
    required this.onSelect,
  });

  final List<(DateTime, int)> data;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currency = ref.watch(currencyProvider);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final max = data.fold<int>(1, (m, e) => e.$2 > m ? e.$2 : m);
    return SizedBox(
      height: 150,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final (month, value) in data)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelect(month),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (Dates.sameMonth(month, selected))
                          FittedBox(
                            child: Text(
                              Money.format(value, currency),
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        const SizedBox(height: 4),
                        TweenAnimationBuilder<double>(
                          tween: Tween(end: value / max),
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOutCubic,
                          builder: (context, f, _) => Container(
                            height: 4 + 90 * f,
                            decoration: BoxDecoration(
                              color: Dates.sameMonth(month, selected)
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.primary.withValues(
                                      alpha: 0.3,
                                    ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _monthShort(month, locale),
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _monthShort(DateTime m, String locale) =>
      DateFormat.MMM(locale).format(m);
}

/// A labelled horizontal bar.
class _BarRow extends StatelessWidget {
  const _BarRow({
    required this.leading,
    required this.label,
    required this.value,
    required this.max,
    required this.color,
    required this.valueText,
    this.caption,
    this.onTap,
    this.expanded = false,
  });

  final Widget leading;
  final String label;
  final int value;
  final int max;
  final Color color;
  final String valueText;
  final String? caption;
  final VoidCallback? onTap;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            SizedBox(width: 32, child: Center(child: leading)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      Text(
                        valueText,
                        textDirection: TextDirection.ltr,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (onTap != null)
                        Icon(
                          expanded ? Icons.expand_less : Icons.expand_more,
                          size: 18,
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: max == 0 ? 0 : value / max),
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutCubic,
                      builder: (context, f, _) => LinearProgressIndicator(
                        value: f,
                        minHeight: 8,
                        color: color,
                        backgroundColor: color.withValues(alpha: 0.12),
                      ),
                    ),
                  ),
                  if (caption != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        caption!,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One bar split into parts, with a legend.
class _StackedBar extends StatelessWidget {
  const _StackedBar({required this.parts, required this.format});

  final List<(String, int, Color)> parts;
  final String Function(int) format;

  @override
  Widget build(BuildContext context) {
    final total = parts.fold<int>(0, (s, p) => s + p.$2);
    if (total == 0) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 14,
              child: Row(
                children: [
                  for (final (_, v, c) in parts)
                    Expanded(
                      flex: v,
                      child: Container(color: c),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              for (final (label, v, c) in parts)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$label ${format(v)} · ${(v * 100 / total).round()}%',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
