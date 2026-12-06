import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/data/auth_repository.dart';
import '../data/household_repository.dart';
import '../domain/household.dart';

class CreateHouseholdView extends ConsumerStatefulWidget {
  const CreateHouseholdView({super.key});

  @override
  ConsumerState<CreateHouseholdView> createState() =>
      _CreateHouseholdViewState();
}

class _CreateHouseholdViewState extends ConsumerState<CreateHouseholdView> {
  final _formKey = GlobalKey<FormState>();
  final _householdName = TextEditingController();
  final _yourName = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _householdName.dispose();
    _yourName.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final uid = ref.read(authRepositoryProvider).currentUser!.uid;
    setState(() => _busy = true);
    try {
      await ref.read(householdRepositoryProvider).create(
            name: _householdName.text.trim(),
            owner: Member(uid: uid, displayName: _yourName.text.trim()),
          );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not create: $e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Create your household',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _householdName,
            decoration: const InputDecoration(labelText: 'Household name'),
            validator: _required,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _yourName,
            decoration: const InputDecoration(labelText: 'Your name'),
            validator: _required,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}
