import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../data/household_repository.dart';
import '../domain/invite.dart';

enum _Mode { create, join }

/// One screen: create a household, or join your partner's with a code.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _householdName = TextEditingController();
  final _code = TextEditingController();
  final _yourName = TextEditingController();
  _Mode _mode = _Mode.create;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final displayName = ref
        .read(authRepositoryProvider)
        .currentUser
        ?.displayName;
    _yourName.text = displayName?.split(' ').first ?? '';
  }

  @override
  void dispose() {
    _householdName.dispose();
    _code.dispose();
    _yourName.dispose();
    super.dispose();
  }

  String _joinErrorText(AppLocalizations l10n, JoinError e) => switch (e) {
    JoinError.notFound => l10n.inviteNotFound,
    JoinError.expired => l10n.inviteExpired,
    JoinError.alreadyMember => l10n.inviteNotFound,
  };

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(householdRepositoryProvider);
    final uid = ref.read(authRepositoryProvider).currentUser!.uid;
    setState(() => _busy = true);
    try {
      if (_mode == _Mode.create) {
        await repo.create(
          uid: uid,
          householdName: _householdName.text.trim(),
          profileName: _yourName.text.trim(),
        );
      } else {
        final invite = await repo.lookupInvite(Invite.normalize(_code.text)!);
        await repo.join(
          invite: invite,
          uid: uid,
          profileName: _yourName.text.trim(),
        );
      }
      // The router moves on once the household stream emits.
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      final message = e is JoinException
          ? _joinErrorText(l10n, e.error)
          : l10n.somethingWentWrong(e);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String? required(String? v) =>
        (v == null || v.trim().isEmpty) ? l10n.requiredField : null;

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: l10n.signOut,
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                l10n.createHouseholdTitle,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 24),
              SegmentedButton<_Mode>(
                segments: [
                  ButtonSegment(
                    value: _Mode.create,
                    label: Text(l10n.createHousehold),
                  ),
                  ButtonSegment(
                    value: _Mode.join,
                    label: Text(l10n.joinHousehold),
                  ),
                ],
                selected: {_mode},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() => _mode = s.first),
              ),
              const SizedBox(height: 24),
              if (_mode == _Mode.create)
                TextFormField(
                  key: const ValueKey('household-name'),
                  controller: _householdName,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.householdNameLabel,
                  ),
                  validator: required,
                )
              else
                TextFormField(
                  key: const ValueKey('invite-code'),
                  controller: _code,
                  textCapitalization: TextCapitalization.characters,
                  autocorrect: false,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(labelText: l10n.inviteCodeLabel),
                  validator: (v) => Invite.normalize(v ?? '') == null
                      ? l10n.inviteCodeInvalid
                      : null,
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
                child: Text(
                  _mode == _Mode.create ? l10n.createAction : l10n.joinAction,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
