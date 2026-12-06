import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/profile_avatar.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../../household/data/household_repository.dart';
import '../data/profile_repository.dart';
import '../domain/profile.dart';
import 'pin_pad.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key, required this.profileId});

  final String profileId;

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _name = TextEditingController();
  Profile? _draft;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String get _hid => ref.read(currentHouseholdProvider).value!.id;

  Future<void> _save() async {
    final draft = _draft!.copyWith(name: _name.text.trim());
    if (draft.name.isEmpty) return;
    await ref.read(profileRepositoryProvider).update(_hid, draft);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _setPin(int length) async {
    final l10n = AppLocalizations.of(context);
    final first = await _askPin(l10n.choosePin, length);
    if (first == null || !mounted) return;
    final second = await _askPin(l10n.confirmPin, length);
    if (second == null || !mounted) return;
    if (first != second) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.pinMismatch)));
      return;
    }
    await ref.read(profileRepositoryProvider).setPin(_hid, _draft!.id, first);
  }

  Future<String?> _askPin(String title, int length) =>
      showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        useSafeArea: true,
        builder: (context) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              PinPad(
                length: length,
                onCompleted: (pin) => Navigator.of(context).pop(pin),
              ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profiles = ref.watch(profilesProvider).value ?? const [];
    final live = profiles.where((p) => p.id == widget.profileId).firstOrNull;
    if (live == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_draft == null) {
      _draft = live;
      _name.text = live.name;
    }
    final draft = _draft!;
    final isMine = live.ownerUid == ref.watch(authStateProvider).value?.uid;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.editProfile),
        actions: [TextButton(onPressed: _save, child: Text(l10n.save))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(child: ProfileAvatar(profile: draft, radius: 40)),
          const SizedBox(height: 24),
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: l10n.nameLabel),
          ),
          const SizedBox(height: 24),
          Text(l10n.avatarLabel, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in Profile.avatarChoices)
                ChoiceChip(
                  label: Text(a, style: const TextStyle(fontSize: 22)),
                  selected: draft.avatar == a,
                  onSelected: (_) =>
                      setState(() => _draft = draft.copyWith(avatar: a)),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text(l10n.colorLabel, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final c in Profile.colorChoices)
                InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () =>
                      setState(() => _draft = draft.copyWith(color: c)),
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: Color(c),
                    child: draft.color == c
                        ? const Icon(Icons.check, color: Colors.white)
                        : null,
                  ),
                ),
            ],
          ),
          if (isMine) ...[
            const SizedBox(height: 32),
            Text(l10n.pinLabel, style: Theme.of(context).textTheme.titleSmall),
            Text(
              l10n.pinExplainer,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            if (!live.hasPin) ...[
              OutlinedButton(
                onPressed: () => _setPin(4),
                child: Text(l10n.setPinDigits(4)),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => _setPin(6),
                child: Text(l10n.setPinDigits(6)),
              ),
            ] else ...[
              OutlinedButton(
                onPressed: () => _setPin(live.pinLength!),
                child: Text(l10n.changePin),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => ref
                    .read(profileRepositoryProvider)
                    .removePin(_hid, live.id),
                child: Text(l10n.removePin),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
