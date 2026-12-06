import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/household_scope.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/labels.dart';
import '../../../core/widgets/profile_avatar.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../profiles/data/active_profile.dart';
import '../../profiles/data/profile_repository.dart';
import '../data/account_repository.dart';
import '../domain/account.dart';

/// Create (or edit, with [account]) a financial account in a bottom sheet.
Future<void> showAccountEditorSheet(BuildContext context, {Account? account}) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _AccountEditor(account: account),
    );

class _AccountEditor extends ConsumerStatefulWidget {
  const _AccountEditor({this.account});

  final Account? account;

  @override
  ConsumerState<_AccountEditor> createState() => _AccountEditorState();
}

class _AccountEditorState extends ConsumerState<_AccountEditor> {
  final _name = TextEditingController();
  final _balance = TextEditingController();
  late AccountKind _kind;

  /// null = shared by the household.
  String? _owner;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final a = widget.account;
    _kind = a?.kind ?? AccountKind.bank;
    _owner = a == null ? ref.read(activeProfileProvider)?.id : a.ownerProfileId;
    _name.text = a?.name ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _balance.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final hid = ref.read(householdIdProvider);
    if (name.isEmpty || hid == null) return;
    final repo = ref.read(accountRepositoryProvider);
    setState(() => _busy = true);
    final a = widget.account;
    try {
      if (a == null) {
        final opening = _balance.text.trim().isEmpty
            ? 0
            : Money.parseSignedMinor(_balance.text) ?? 0;
        await repo.create(
          hid,
          name: name,
          kind: _kind,
          ownerProfileId: _owner,
          openingBalanceMinor: opening,
          sortOrder: ref.read(allAccountsProvider).value?.length ?? 0,
        );
      } else {
        await repo.update(
          hid,
          Account(
            id: a.id,
            name: name,
            kind: _kind,
            ownerProfileId: _owner,
            balanceMinor: a.balanceMinor,
          ),
        );
      }
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profiles = ref.watch(profilesProvider).value ?? const [];
    final currency = ref.watch(currencyProvider);
    final isNew = widget.account == null;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isNew ? l10n.addAccount : l10n.editAccount,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            SegmentedButton<AccountKind>(
              segments: [
                for (final k in AccountKind.values)
                  ButtonSegment(
                    value: k,
                    icon: Icon(accountKindIcon(k)),
                    label: Text(accountKindLabel(l10n, k)),
                  ),
              ],
              selected: {_kind},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _kind = s.first),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              autofocus: isNew,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.accountNameLabel,
                hintText: l10n.accountNameHint,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.belongsTo, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  avatar: const Icon(Icons.home_outlined, size: 18),
                  label: Text(l10n.sharedAccount),
                  selected: _owner == null,
                  onSelected: (_) => setState(() => _owner = null),
                ),
                for (final p in profiles)
                  ChoiceChip(
                    avatar: ProfileAvatar(profile: p, radius: 11),
                    label: Text(p.name),
                    selected: _owner == p.id,
                    onSelected: (_) => setState(() => _owner = p.id),
                  ),
              ],
            ),
            if (isNew) ...[
              const SizedBox(height: 16),
              TextField(
                controller: _balance,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.currentBalance,
                  helperText: l10n.currentBalanceHelp,
                  suffixText: currency,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _busy ? null : _save,
              child: Text(isNew ? l10n.createAction : l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
