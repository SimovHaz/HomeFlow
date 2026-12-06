import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../data/household_repository.dart';

/// One-screen onboarding: household name + your name. Everything else
/// (second parent, accounts, PINs) can be added later from the app.
class CreateHouseholdScreen extends ConsumerStatefulWidget {
  const CreateHouseholdScreen({super.key});

  @override
  ConsumerState<CreateHouseholdScreen> createState() =>
      _CreateHouseholdScreenState();
}

class _CreateHouseholdScreenState extends ConsumerState<CreateHouseholdScreen> {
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
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await ref
          .read(householdRepositoryProvider)
          .create(
            uid: ref.read(authRepositoryProvider).currentUser!.uid,
            householdName: _householdName.text.trim(),
            profileName: _yourName.text.trim(),
          );
      // The router moves on once the household stream emits.
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.somethingWentWrong(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String? required(String? v) =>
        (v == null || v.trim().isEmpty) ? l10n.requiredField : null;

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const SizedBox(height: 48),
              Text(
                l10n.createHouseholdTitle,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _householdName,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: l10n.householdNameLabel),
                validator: required,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _yourName,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(labelText: l10n.yourNameLabel),
                validator: required,
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: Text(l10n.createAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
