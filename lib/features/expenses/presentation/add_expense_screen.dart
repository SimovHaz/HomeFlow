import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/money.dart';
import '../../auth/data/auth_repository.dart';
import '../../household/data/household_repository.dart';
import '../../household/domain/household.dart';
import '../data/expense_repository.dart';
import '../domain/expense.dart';

class AddExpenseScreen extends ConsumerWidget {
  const AddExpenseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final household = ref.watch(currentHouseholdProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text('New expense')),
      body: household == null
          ? const Center(child: CircularProgressIndicator())
          : _AddExpenseForm(household: household),
    );
  }
}

class _AddExpenseForm extends ConsumerStatefulWidget {
  const _AddExpenseForm({required this.household});

  final Household household;

  @override
  ConsumerState<_AddExpenseForm> createState() => _AddExpenseFormState();
}

class _AddExpenseFormState extends ConsumerState<_AddExpenseForm> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  late String _payerId;
  ExpenseCategory _category = ExpenseCategory.groceries;
  DateTime _date = DateUtils.dateOnly(DateTime.now());
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // Default payer: whoever is entering the expense.
    _payerId = ref.read(authRepositoryProvider).currentUser!.uid;
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref.read(expenseRepositoryProvider).add(
            widget.household.id,
            Expense(
              id: '',
              payerId: _payerId,
              amountMinor: Money.parseMinor(_amount.text)!,
              category: _category,
              date: _date,
              note: _note.text.trim(),
              createdBy: ref.read(authRepositoryProvider).currentUser!.uid,
            ),
          );
      if (mounted) context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not save: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final members = widget.household.members;
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextFormField(
            controller: _amount,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Amount',
              suffixText: widget.household.currency,
            ),
            validator: (v) =>
                Money.parseMinor(v ?? '') == null ? 'Enter an amount' : null,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue:
                members.any((m) => m.uid == _payerId) ? _payerId : null,
            decoration: const InputDecoration(labelText: 'Paid by'),
            items: [
              for (final m in members)
                DropdownMenuItem(value: m.uid, child: Text(m.displayName)),
            ],
            onChanged: (v) => setState(() => _payerId = v!),
            validator: (v) => v == null ? 'Choose who paid' : null,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<ExpenseCategory>(
            initialValue: _category,
            decoration: const InputDecoration(labelText: 'Category'),
            items: [
              for (final c in ExpenseCategory.values)
                DropdownMenuItem(value: c, child: Text(c.label)),
            ],
            onChanged: (v) => setState(() => _category = v!),
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Date'),
            trailing: Text(DateFormat.yMMMd().format(_date)),
            onTap: _pickDate,
          ),
          TextFormField(
            controller: _note,
            decoration: const InputDecoration(labelText: 'Note (optional)'),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
