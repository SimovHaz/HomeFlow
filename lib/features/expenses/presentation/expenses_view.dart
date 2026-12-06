import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/utils/money.dart';
import '../../household/domain/household.dart';
import '../data/expense_repository.dart';
import '../domain/expense.dart';

/// This month's per-parent totals and the list of expenses.
class ExpensesView extends ConsumerWidget {
  const ExpensesView({super.key, required this.household});

  final Household household;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expenses = ref.watch(currentMonthExpensesProvider);

    return Stack(
      children: [
        expenses.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Could not load expenses: $e')),
          data: (items) => _ExpensesList(household: household, items: items),
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: SafeArea(
            child: FloatingActionButton.extended(
              onPressed: () => context.push(Routes.addExpense),
              icon: const Icon(Icons.add),
              label: const Text('Expense'),
            ),
          ),
        ),
      ],
    );
  }
}

class _ExpensesList extends StatelessWidget {
  const _ExpensesList({required this.household, required this.items});

  final Household household;
  final List<Expense> items;

  @override
  Widget build(BuildContext context) {
    final totals = totalsByPayer(items);
    final dateFormat = DateFormat.MMMd();
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            DateFormat.yMMMM().format(DateTime.now()),
            style: textTheme.titleMedium,
          ),
        ),
        for (final member in household.members)
          ListTile(
            leading: CircleAvatar(
              child: Text(member.displayName.characters.firstOrNull ?? '?'),
            ),
            title: Text(member.displayName),
            trailing: Text(
              Money.format(totals[member.uid] ?? 0, household.currency),
              style: textTheme.titleMedium,
            ),
          ),
        const Divider(),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: Text('No expenses this month yet.')),
          ),
        for (final e in items)
          ListTile(
            title: Text(e.note.isEmpty ? e.category.label : e.note),
            subtitle: Text(
              '${e.category.label} · '
              '${household.memberById(e.payerId)?.displayName ?? 'Unknown'} · '
              '${dateFormat.format(e.date)}',
            ),
            trailing: Text(Money.format(e.amountMinor, household.currency)),
          ),
      ],
    );
  }
}
