import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/household_scope.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/date_label.dart';
import '../../../core/widgets/labels.dart';
import '../../../core/widgets/profile_avatar.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../accounts/data/account_repository.dart';
import '../../accounts/domain/account.dart';
import '../../accounts/presentation/account_editor_sheet.dart';
import '../../auth/data/auth_repository.dart';
import '../../categories/data/category_repository.dart';
import '../../categories/domain/category.dart';
import '../../profiles/data/active_profile.dart';
import '../../profiles/data/profile_repository.dart';
import '../../profiles/domain/profile.dart';
import '../data/entry_defaults_store.dart';
import '../data/transaction_repository.dart';
import '../domain/entry_defaults.dart';
import '../domain/transaction.dart';

/// The three kinds offered in quick add: Spend, Receive, Move. Balance fixes
/// live on the account screen.
const quickAddTypes = [TxType.expense, TxType.income, TxType.transfer];

/// Opens the quick-add sheet. Pass [editing] to edit an existing entry, or
/// initial values to pre-fill (e.g. from a shopping list item). Resolves to
/// the saved transaction, or null if dismissed.
///
/// [confirming]: a scheduled occurrence to confirm. The sheet opens with its
/// expected values and returns the edited entry *without saving it*: the
/// caller records it (see `confirmOccurrence`).
Future<Txn?> showQuickAddSheet(
  BuildContext context, {
  Txn? editing,
  TxType? type,
  int? amountMinor,
  String? note,
  String? categoryId,
  String? accountId,
  String? needId,
  Txn? confirming,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = AppLocalizations.of(context);
  final saved = await showModalBottomSheet<Txn>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => QuickAddSheet(
      editing: editing,
      initialType: type,
      initialAmountMinor: amountMinor,
      initialNote: note,
      initialCategoryId: categoryId,
      initialAccountId: accountId,
      needId: needId,
      confirming: confirming,
    ),
  );
  if (saved != null &&
      editing == null &&
      confirming == null &&
      messenger != null) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.savedEntry),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () => _undo(context, saved),
          ),
        ),
      );
  }
  return saved;
}

void _undo(BuildContext context, Txn saved) {
  final container = ProviderScope.containerOf(context, listen: false);
  final hid = container.read(householdIdProvider);
  if (hid != null) {
    container.read(transactionRepositoryProvider).delete(hid, saved);
  }
}

class QuickAddSheet extends ConsumerStatefulWidget {
  const QuickAddSheet({
    super.key,
    this.editing,
    this.initialType,
    this.initialAmountMinor,
    this.initialNote,
    this.initialCategoryId,
    this.initialAccountId,
    this.needId,
    this.confirming,
  });

  final Txn? editing;
  final Txn? confirming;
  final TxType? initialType;
  final int? initialAmountMinor;
  final String? initialNote;
  final String? initialCategoryId;
  final String? initialAccountId;
  final String? needId;

  @override
  ConsumerState<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends ConsumerState<QuickAddSheet> {
  late TxType _type;
  String _amount = '';

  /// After tapping a preset, the next keypad digit starts a new amount.
  bool _replaceOnType = false;
  String? _categoryId;
  String? _refundForCategoryId;
  String? _accountId;
  String? _toAccountId;
  PaymentMethod? _method;
  String? _profileId;
  DateTime? _date;
  final _note = TextEditingController();
  bool _showError = false;

  EntryDefaults get _defaults =>
      ref.read(entryDefaultsProvider).value ?? EntryDefaults.empty;

  @override
  void initState() {
    super.initState();
    final e = widget.editing ?? widget.confirming;
    if (e != null) {
      _type = e.type;
      _refundForCategoryId = e.refundForCategoryId;
      _amount = Money.toInput(e.amountMinor.abs());
      _categoryId = e.categoryId;
      _accountId = e.accountId;
      _toAccountId = e.toAccountId;
      _method = e.paymentMethod;
      _profileId = e.profileId;
      _date = e.occurredAt;
      _note.text = e.note;
      return;
    }
    _type = widget.initialType ?? TxType.expense;
    if (widget.initialAmountMinor != null) {
      _amount = Money.toInput(widget.initialAmountMinor!);
      _replaceOnType = true;
    }
    _note.text = widget.initialNote ?? '';
    _profileId = ref.read(activeProfileProvider)?.id;
    _categoryId = widget.initialCategoryId ?? _defaults.categoryFor(_type);
    _applyAccountDefaults(preferred: widget.initialAccountId);
  }

  /// Type can't change for scheduled entries: it's part of the schedule.
  bool get _typeLocked =>
      widget.confirming != null || widget.editing?.source == TxSource.recurring;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  List<Account> get _accounts {
    final list = ref.read(accountsProvider);
    // The selected parent's accounts first, then shared, then the others.
    int rank(Account a) => a.ownerProfileId == _profileId
        ? 0
        : a.isShared
        ? 1
        : 2;
    return [...list]..sort((a, b) => rank(a).compareTo(rank(b)));
  }

  void _applyAccountDefaults({String? preferred}) {
    final accounts = _accounts;
    if (accounts.isEmpty) return;
    bool exists(String? id) => accounts.any((a) => a.id == id);
    final remembered = _defaults.accountByType[_type.name];
    _accountId = exists(preferred)
        ? preferred
        : exists(remembered)
        ? remembered
        : accounts.first.id;
    if (_type == TxType.transfer) {
      final rememberedTo = _defaults.toAccountByType[_type.name];
      if (exists(rememberedTo) && rememberedTo != _accountId) {
        _toAccountId = rememberedTo;
      } else {
        _toAccountId = accounts
            .where((a) => a.id != _accountId)
            .firstOrNull
            ?.id;
      }
    } else {
      _toAccountId = null;
    }
    _applyMethodDefault();
  }

  void _applyMethodDefault() {
    if (_type != TxType.expense) {
      _method = null;
      return;
    }
    final account = _accounts.where((a) => a.id == _accountId).firstOrNull;
    if (account?.kind == AccountKind.cash) {
      _method = PaymentMethod.cash;
    } else {
      final remembered = _defaults.method;
      _method = remembered == null || remembered == PaymentMethod.cash
          ? PaymentMethod.card
          : remembered;
    }
  }

  String get _decimalSep =>
      Localizations.localeOf(context).languageCode == 'fr' ? ',' : '.';

  int? get _amountMinor => Money.parseMinor(_amount);

  void _key(String k) {
    HapticFeedback.selectionClick();
    setState(() {
      _showError = false;
      if (_replaceOnType) {
        _amount = '';
        _replaceOnType = false;
      }
      if (k == '⌫') {
        if (_amount.isNotEmpty) {
          _amount = _amount.substring(0, _amount.length - 1);
        }
        return;
      }
      if (k == _decimalSep) {
        if (_amount.contains(RegExp(r'[.,]'))) return;
        _amount = _amount.isEmpty ? '0$k' : '$_amount$k';
        return;
      }
      final sep = _amount.indexOf(RegExp(r'[.,]'));
      if (sep >= 0 && _amount.length - sep > 2) return; // max 2 decimals
      if (sep < 0 && _amount.length >= 7) return;
      if (_amount == '0') _amount = '';
      _amount += k;
    });
  }

  void _preset(int minor) {
    HapticFeedback.selectionClick();
    setState(() {
      _amount = Money.toInput(minor, decimalSeparator: _decimalSep);
      _replaceOnType = true;
      _showError = false;
    });
  }

  void _setType(TxType t) {
    if (t == _type) return;
    HapticFeedback.selectionClick();
    setState(() {
      _type = t;
      _categoryId = _defaults.categoryFor(t);
      _refundForCategoryId = null;
      _applyAccountDefaults(preferred: _accountId);
    });
  }

  void _swapAccounts() {
    if (_toAccountId == null || _accountId == null) return;
    HapticFeedback.selectionClick();
    setState(() {
      final from = _accountId;
      _accountId = _toAccountId;
      _toAccountId = from;
    });
  }

  /// "Take cash": from a shared (or my bank) account into my cash wallet,
  /// creating the wallet the first time.
  void _takeCash() {
    final profileId = _profileId;
    final hid = ref.read(householdIdProvider);
    if (profileId == null || hid == null) return;
    HapticFeedback.selectionClick();
    final accounts = _accounts;
    var wallet = accounts
        .where(
          (a) => a.ownerProfileId == profileId && a.kind == AccountKind.cash,
        )
        .firstOrNull
        ?.id;
    if (wallet == null) {
      final profile = (ref.read(profilesProvider).value ?? const <Profile>[])
          .where((p) => p.id == profileId)
          .firstOrNull;
      wallet = ref
          .read(accountRepositoryProvider)
          .createWallet(
            hid,
            name: AppLocalizations.of(context).walletName(profile?.name ?? ''),
            ownerProfileId: profileId,
          );
    }
    final current = accounts.where((a) => a.id == _accountId).firstOrNull;
    final source = current != null && current.kind != AccountKind.cash
        ? current
        : accounts
                  .where((a) => a.isShared && a.kind == AccountKind.bank)
                  .firstOrNull ??
              accounts
                  .where(
                    (a) =>
                        a.ownerProfileId == profileId &&
                        a.kind == AccountKind.bank,
                  )
                  .firstOrNull;
    setState(() {
      _toAccountId = wallet;
      if (source != null) _accountId = source.id;
      if (_accountId == wallet) _accountId = null;
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (picked == null) return;
    final base = _date ?? now;
    setState(() {
      _date = Dates.sameDay(picked, now)
          ? null
          : DateTime(
              picked.year,
              picked.month,
              picked.day,
              base.hour,
              base.minute,
            );
      if (widget.editing != null && _date == null) _date = now;
    });
  }

  bool get _canSave {
    if (_amountMinor == null || _accountId == null || _profileId == null) {
      return false;
    }
    if (_type == TxType.transfer &&
        (_toAccountId == null || _toAccountId == _accountId)) {
      return false;
    }
    return true;
  }

  void _save() {
    if (!_canSave) {
      HapticFeedback.heavyImpact();
      setState(() => _showError = true);
      return;
    }
    final hid = ref.read(householdIdProvider);
    // Confirming a scheduled entry keeps its planned author: no auth read.
    final uid = widget.confirming != null
        ? widget.confirming!.createdByUid
        : ref.read(authRepositoryProvider).currentUser?.uid;
    if (widget.confirming == null && (hid == null || uid == null)) return;
    final e = widget.editing ?? widget.confirming;
    final draft = Txn(
      id: e?.id ?? '',
      type: _type,
      amountMinor: _amountMinor!,
      accountId: _accountId!,
      toAccountId: _type == TxType.transfer ? _toAccountId : null,
      profileId: _profileId!,
      categoryId: _type == TxType.transfer ? null : _categoryId,
      refundForCategoryId:
          _type == TxType.income && _categoryId == refundCategoryId
          ? _refundForCategoryId
          : null,
      paymentMethod: _type == TxType.expense ? _method : null,
      note: _note.text.trim(),
      occurredAt: _date ?? DateTime.now(),
      createdByUid: e?.createdByUid ?? uid!,
      source:
          e?.source ??
          (widget.needId != null ? TxSource.need : TxSource.manual),
      recurringPaymentId: e?.recurringPaymentId,
      needId: e?.needId ?? widget.needId,
    );
    if (widget.confirming != null) {
      HapticFeedback.mediumImpact();
      Navigator.of(context).pop(draft);
      return;
    }
    final repo = ref.read(transactionRepositoryProvider);
    final Txn saved;
    if (e != null) {
      repo.replace(hid!, e, draft);
      saved = draft;
    } else {
      saved = repo.add(hid!, draft);
    }
    ref.read(entryDefaultsProvider.notifier).remember(saved);
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(saved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // Rebuild when accounts/profiles/categories load or change.
    ref.watch(accountsProvider);
    final profiles = ref.watch(profilesProvider).value ?? const <Profile>[];
    final allCategories = [
      for (final c in ref.watch(categoriesProvider).value ?? const <Category>[])
        if (!c.archived) c,
    ];
    final spendCategories = [
      for (final c in allCategories)
        if (c.kind == CategoryKind.expense) c,
    ];
    final categories = _type == TxType.income
        ? [
            for (final c in allCategories)
              if (c.kind == CategoryKind.income) c,
          ]
        : spendCategories;
    ref.watch(entryDefaultsProvider);
    _profileId ??= ref.watch(activeProfileProvider)?.id;
    final accounts = _accounts;
    if (_accountId == null && accounts.isNotEmpty) _applyAccountDefaults();
    final currency = ref.watch(currencyProvider);
    final frequent = _defaults.frequentAmounts();
    final amountMinor = _amountMinor;

    if (accounts.isEmpty) {
      return _NoAccounts(onCreate: () => showAccountEditorSheet(context));
    }

    final media = MediaQuery.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: media.size.height * 0.92),
      child: Padding(
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: _TypeSelector(
                selected: _type,
                onChanged: _typeLocked ? null : _setType,
              ),
            ),
            const SizedBox(height: 8),
            // Amount
            GestureDetector(
              onLongPress: () => setState(() => _amount = ''),
              child: Text(
                amountMinor == null
                    ? Money.format(0, currency)
                    : Money.format(amountMinor, currency),
                textDirection: TextDirection.ltr,
                style: theme.textTheme.displayMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: amountMinor == null
                      ? theme.colorScheme.outline
                      : theme.colorScheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final a in [...frequent, ...EntryDefaults.presets])
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ActionChip(
                        label: Text(
                          Money.format(a, currency),
                          textDirection: TextDirection.ltr,
                        ),
                        avatar: frequent.contains(a)
                            ? const Icon(Icons.history, size: 16)
                            : null,
                        onPressed: () => _preset(a),
                      ),
                    ),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.only(top: 4),
                children: [
                  if (_type != TxType.transfer)
                    _ChipRow(
                      label: l10n.categoryLabel,
                      children: [
                        for (final c in categories)
                          ChoiceChip(
                            avatar: Text(c.emoji),
                            label: Text(categoryLabel(l10n, c)),
                            selected: _categoryId == c.id,
                            onSelected: (s) =>
                                setState(() => _categoryId = s ? c.id : null),
                          ),
                      ],
                    ),
                  if (_type == TxType.income && _categoryId == refundCategoryId)
                    _ChipRow(
                      label: l10n.refundFor,
                      children: [
                        for (final c in spendCategories)
                          ChoiceChip(
                            avatar: Text(c.emoji),
                            label: Text(categoryLabel(l10n, c)),
                            selected: _refundForCategoryId == c.id,
                            onSelected: (s) => setState(
                              () => _refundForCategoryId = s ? c.id : null,
                            ),
                          ),
                      ],
                    ),
                  if (_type == TxType.transfer && !_typeLocked)
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        12,
                        4,
                        12,
                        0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: ActionChip(
                              avatar: const Icon(
                                Icons.payments_outlined,
                                size: 18,
                              ),
                              label: Text(
                                l10n.takeCash,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onPressed: _takeCash,
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: l10n.swapAccounts,
                            icon: const Icon(Icons.swap_vert),
                            onPressed: _toAccountId == null
                                ? null
                                : _swapAccounts,
                          ),
                        ],
                      ),
                    ),
                  _ChipRow(
                    label: _type == TxType.income
                        ? l10n.intoAccount
                        : l10n.fromAccount,
                    error: _showError && _accountId == null,
                    children: [
                      for (final a in accounts)
                        ChoiceChip(
                          avatar: Icon(accountKindIcon(a.kind), size: 18),
                          label: Text(a.name),
                          selected: _accountId == a.id,
                          onSelected: (_) => setState(() {
                            _accountId = a.id;
                            if (_toAccountId == a.id) _toAccountId = null;
                            _applyMethodDefault();
                          }),
                        ),
                    ],
                  ),
                  if (_type == TxType.transfer)
                    _ChipRow(
                      label: l10n.toAccountLabel,
                      error: _showError && _toAccountId == null,
                      children: [
                        for (final a in accounts)
                          if (a.id != _accountId)
                            ChoiceChip(
                              avatar: Icon(accountKindIcon(a.kind), size: 18),
                              label: Text(a.name),
                              selected: _toAccountId == a.id,
                              onSelected: (_) =>
                                  setState(() => _toAccountId = a.id),
                            ),
                      ],
                    ),
                  if (_type == TxType.expense)
                    _ChipRow(
                      label: l10n.methodLabel,
                      children: [
                        for (final m in PaymentMethod.values)
                          ChoiceChip(
                            avatar: Icon(methodIcon(m), size: 18),
                            label: Text(methodLabel(l10n, m)),
                            selected: _method == m,
                            onSelected: (_) => setState(() => _method = m),
                          ),
                      ],
                    ),
                  if (profiles.length > 1)
                    _ChipRow(
                      label: l10n.whoLabel,
                      children: [
                        for (final p in profiles)
                          ChoiceChip(
                            avatar: ProfileAvatar(profile: p, radius: 11),
                            label: Text(p.name),
                            selected: _profileId == p.id,
                            onSelected: (_) =>
                                setState(() => _profileId = p.id),
                          ),
                      ],
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                    child: Row(
                      children: [
                        ActionChip(
                          avatar: const Icon(Icons.event, size: 18),
                          label: Text(
                            _date == null
                                ? l10n.now
                                : relativeDayLabel(context, _date!),
                          ),
                          onPressed: _pickDate,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _note,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: InputDecoration(
                              isDense: true,
                              hintText: l10n.noteHint,
                              prefixIcon: const Icon(Icons.notes, size: 20),
                              border: const OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (media.viewInsets.bottom == 0)
              _Keypad(decimalSeparator: _decimalSep, onKey: _key),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: FilledButton(
                onPressed: _save,
                child: Text(
                  widget.confirming != null
                      ? l10n.confirm
                      : widget.editing != null
                      ? l10n.save
                      : l10n.addEntry,
                  style: const TextStyle(fontSize: 17),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeSelector extends StatelessWidget {
  const _TypeSelector({required this.selected, required this.onChanged});

  final TxType selected;

  /// null: the type is fixed (scheduled entries); only the selected one shows.
  final ValueChanged<TxType>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (final t in quickAddTypes)
          if (onChanged != null || t == selected)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Material(
                  color: t == selected
                      ? scheme.primaryContainer
                      : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: onChanged == null ? null : () => onChanged!(t),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        children: [
                          Icon(
                            txTypeIcon(t),
                            size: 22,
                            color: t == selected
                                ? scheme.onPrimaryContainer
                                : scheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            txTypeLabel(l10n, t),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(
                                  fontWeight: t == selected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

/// A labelled, horizontally scrolling row of chips.
class _ChipRow extends StatelessWidget {
  const _ChipRow({
    required this.label,
    required this.children,
    this.error = false,
  });

  final String label;
  final List<Widget> children;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 16, 2),
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: error
                  ? theme.colorScheme.error
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              for (final c in children)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: c,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({required this.decimalSeparator, required this.onKey});

  final String decimalSeparator;
  final ValueChanged<String> onKey;

  @override
  Widget build(BuildContext context) {
    final keys = [
      '1', '2', '3', //
      '4', '5', '6',
      '7', '8', '9',
      decimalSeparator, '0', '⌫',
    ];
    final theme = Theme.of(context);
    return Directionality(
      // Keypads keep the phone layout in RTL too.
      textDirection: TextDirection.ltr,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 3.2,
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          children: [
            for (final k in keys)
              Material(
                color: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.45,
                ),
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onKey(k),
                  child: Center(
                    child: k == '⌫'
                        ? const Icon(Icons.backspace_outlined)
                        : Text(k, style: theme.textTheme.titleLarge),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NoAccounts extends StatelessWidget {
  const _NoAccounts({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.account_balance_wallet_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.noAccountsYet,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(l10n.noAccountsHint, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton.icon(
              icon: const Icon(Icons.add),
              label: Text(l10n.addAccount),
              onPressed: onCreate,
            ),
          ],
        ),
      ),
    );
  }
}
