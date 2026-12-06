import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/household_scope.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/date_label.dart';
import '../../../core/widgets/labels.dart';
import '../../../core/widgets/profile_avatar.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/text_controller_scope.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../accounts/data/account_repository.dart';
import '../../categories/data/category_repository.dart';
import '../../categories/domain/category.dart';
import '../../profiles/data/active_profile.dart';
import '../../profiles/data/profile_repository.dart';
import '../../transactions/data/transaction_repository.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/presentation/txn_tile.dart';
import '../data/recurring_repository.dart';
import '../domain/recurring_payment.dart';

/// Frequencies offered in the editor.
const _frequencies = [
  Frequency(FrequencyUnit.week),
  Frequency(FrequencyUnit.week, 2),
  Frequency(FrequencyUnit.month),
  Frequency(FrequencyUnit.month, 2),
  Frequency(FrequencyUnit.month, 3),
  Frequency(FrequencyUnit.month, 6),
  Frequency(FrequencyUnit.year),
];

bool _sameFreq(Frequency a, Frequency b) =>
    a.unit == b.unit && a.interval == b.interval;

/// Create a scheduled payment ([paymentId] null) or edit one.
class RecurringEditorScreen extends ConsumerStatefulWidget {
  const RecurringEditorScreen({super.key, this.paymentId});

  final String? paymentId;

  @override
  ConsumerState<RecurringEditorScreen> createState() =>
      _RecurringEditorScreenState();
}

class _RecurringEditorScreenState extends ConsumerState<RecurringEditorScreen> {
  final _name = TextEditingController();
  final _amount = TextEditingController();
  RecurringPayment? _original;
  TxType _type = TxType.expense;
  String? _categoryId;
  String? _accountId;
  String? _toAccountId;
  String? _profileId;
  DateTime _start = Dates.day(DateTime.now());
  Frequency _frequency = Frequency.monthly;
  DateTime? _end;
  bool _auto = true;
  bool _loaded = false;
  bool _busy = false;
  bool _showErrors = false;

  bool get _isNew => widget.paymentId == null;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _load(RecurringPayment? p) {
    if (_loaded) return;
    if (_isNew) {
      _profileId = ref.read(activeProfileProvider)?.id;
      final accounts = ref.read(accountsProvider);
      _accountId =
          accounts.where((a) => a.isShared).firstOrNull?.id ??
          accounts.firstOrNull?.id;
      _loaded = true;
      return;
    }
    if (p == null) return;
    _original = p;
    _name.text = p.name;
    _type = p.type;
    _categoryId = p.categoryId;
    _accountId = p.accountId;
    _toAccountId = p.toAccountId;
    _profileId = p.profileId;
    _start = p.startDate;
    _frequency = p.frequency;
    _end = p.endDate;
    _auto = p.autoRecord;
    _loaded = true;
  }

  Future<DateTime?> _pickDate(DateTime initial, {DateTime? first}) {
    final now = DateTime.now();
    return showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first ?? DateTime(now.year - 5),
      lastDate: DateTime(now.year + 10),
    );
  }

  Future<void> _save() async {
    final hid = ref.read(householdIdProvider);
    final name = _name.text.trim();
    final amount = _isNew ? Money.parseMinor(_amount.text) : 0;
    if (hid == null ||
        name.isEmpty ||
        amount == null ||
        _accountId == null ||
        _profileId == null ||
        (_type == TxType.transfer &&
            (_toAccountId == null || _toAccountId == _accountId))) {
      setState(() => _showErrors = true);
      HapticFeedback.heavyImpact();
      return;
    }
    final repo = ref.read(recurringRepositoryProvider);
    final now = DateTime.now();
    setState(() => _busy = true);
    try {
      if (_isNew) {
        await repo.create(
          hid,
          RecurringPayment(
            id: '',
            name: name,
            type: _type,
            categoryId: _type == TxType.transfer ? null : _categoryId,
            accountId: _accountId!,
            toAccountId: _type == TxType.transfer ? _toAccountId : null,
            profileId: _profileId!,
            startDate: _start,
            frequency: _frequency,
            nextDueDate: _start,
            endDate: _end,
            autoRecord: _auto,
            currentAmountMinor: amount,
          ),
          today: now,
        );
      } else {
        final o = _original!;
        await repo.update(
          hid,
          o,
          o.copyWith(
            name: name,
            categoryId: () => _type == TxType.transfer ? null : _categoryId,
            accountId: _accountId,
            toAccountId: () => _type == TxType.transfer ? _toAccountId : null,
            profileId: _profileId,
            startDate: _start,
            frequency: _frequency,
            endDate: () => _end,
            autoRecord: _auto,
          ),
          today: now,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).somethingWentWrong(e)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _changeAmount(RecurringPayment p, int current) async {
    final l10n = AppLocalizations.of(context);
    final currency = ref.read(currencyProvider);
    var from = p.status == RecurringStatus.active
        ? p.nextDueDate
        : Dates.day(DateTime.now());
    final result = await showDialog<(int, DateTime)>(
      context: context,
      builder: (context) => TextControllerScope(
        initialText: Money.toInput(current),
        builder: (context, controller) => StatefulBuilder(
          builder: (context, setDialog) => AlertDialog(
            title: Text(l10n.changeAmount),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: controller,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.newAmount,
                    suffixText: currency,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Text(l10n.effectiveFrom),
                const SizedBox(height: 4),
                ActionChip(
                  avatar: const Icon(Icons.event, size: 18),
                  label: Text(shortDate(context, from)),
                  onPressed: () async {
                    final d = await _pickDate(from);
                    if (d != null) setDialog(() => from = d);
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.changeAmountHelp,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () {
                  final v = Money.parseMinor(controller.text);
                  if (v != null) Navigator.of(context).pop((v, from));
                },
                child: Text(l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
    final hid = ref.read(householdIdProvider);
    if (result == null || hid == null) return;
    await ref
        .read(recurringRepositoryProvider)
        .changeAmount(
          hid,
          p,
          amountMinor: result.$1,
          effectiveFrom: result.$2,
          today: DateTime.now(),
        );
  }

  Future<void> _setStatus(RecurringPayment p, String action) async {
    final l10n = AppLocalizations.of(context);
    final hid = ref.read(householdIdProvider);
    if (hid == null) return;
    final repo = ref.read(recurringRepositoryProvider);
    switch (action) {
      case 'pause':
        await repo.pause(hid, p);
      case 'resume':
        await repo.resume(hid, p, DateTime.now());
      case 'cancel':
        final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.stopScheduledTitle),
            content: Text(l10n.stopScheduledBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l10n.stop),
              ),
            ],
          ),
        );
        if (ok == true) await repo.cancel(hid, p);
      case 'delete':
        final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.deleteScheduledTitle),
            content: Text(l10n.deleteScheduledBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l10n.delete),
              ),
            ],
          ),
        );
        if (ok == true) {
          await repo.delete(hid, p);
          if (mounted) Navigator.of(context).pop();
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currency = ref.watch(currencyProvider);
    final payments = ref.watch(recurringPaymentsProvider).value;
    final live = widget.paymentId == null
        ? null
        : payments?.where((p) => p.id == widget.paymentId).firstOrNull;
    ref.watch(accountsProvider);
    _load(live);
    if (!_loaded) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final accounts = ref.watch(accountsProvider);
    final profiles = ref.watch(profilesProvider).value ?? const [];
    final kind = _type == TxType.income
        ? CategoryKind.income
        : CategoryKind.expense;
    final categories = [
      for (final c in ref.watch(categoriesProvider).value ?? const <Category>[])
        if (!c.archived && c.kind == kind && c.id != refundCategoryId) c,
    ];
    final versions = live == null
        ? const <RecurringVersion>[]
        : ref.watch(recurringVersionsProvider(live.id)).value ?? const [];
    final history = live == null
        ? null
        : ref.watch(recurringTxnsProvider(live.id)).value;
    final currentAmount = live == null
        ? 0
        : amountOn(DateTime.now(), versions) ??
              versions.firstOrNull?.amountMinor ??
              live.currentAmountMinor;

    Widget chips(String label, List<Widget> children, {bool error = false}) =>
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: error ? theme.colorScheme.error : null,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: children),
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? l10n.addScheduled : l10n.editScheduled),
        actions: [
          if (live != null)
            PopupMenuButton<String>(
              onSelected: (a) => _setStatus(live, a),
              itemBuilder: (_) => [
                if (live.status == RecurringStatus.active)
                  PopupMenuItem(value: 'pause', child: Text(l10n.pause)),
                if (live.status == RecurringStatus.paused ||
                    live.status == RecurringStatus.cancelled)
                  PopupMenuItem(value: 'resume', child: Text(l10n.resume)),
                if (live.status == RecurringStatus.active ||
                    live.status == RecurringStatus.paused)
                  PopupMenuItem(value: 'cancel', child: Text(l10n.stop)),
                PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
              ],
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          if (live != null && live.status != RecurringStatus.active)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Chip(
                avatar: const Icon(Icons.info_outline, size: 18),
                label: Text(recurringStatusLabel(l10n, live.status)),
              ),
            ),
          if (_isNew)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: SegmentedButton<TxType>(
                segments: [
                  for (final t in const [
                    TxType.expense,
                    TxType.income,
                    TxType.transfer,
                  ])
                    ButtonSegment(
                      value: t,
                      icon: Icon(txTypeIcon(t)),
                      label: Text(txTypeLabel(l10n, t)),
                    ),
                ],
                selected: {_type},
                onSelectionChanged: (v) => setState(() {
                  _type = v.first;
                  _categoryId = null;
                  if (_type == TxType.transfer) {
                    _toAccountId ??= accounts
                        .where((a) => a.id != _accountId)
                        .firstOrNull
                        ?.id;
                  }
                }),
              ),
            ),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.scheduledNameLabel,
              hintText: switch (_type) {
                TxType.income => l10n.scheduledIncomeHint,
                TxType.transfer => l10n.scheduledMoveHint,
                _ => l10n.scheduledNameHint,
              },
              errorText: _showErrors && _name.text.trim().isEmpty
                  ? l10n.requiredField
                  : null,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          if (_isNew)
            TextField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.amountLabel,
                suffixText: currency,
                errorText: _showErrors && Money.parseMinor(_amount.text) == null
                    ? l10n.requiredField
                    : null,
                border: const OutlineInputBorder(),
              ),
            )
          else
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHigh,
              child: ListTile(
                title: Text(l10n.amountLabel),
                subtitle: Text(
                  Money.format(currentAmount, currency),
                  style: theme.textTheme.titleLarge,
                ),
                trailing: TextButton(
                  onPressed: () => _changeAmount(live!, currentAmount),
                  child: Text(l10n.changeAmount),
                ),
              ),
            ),
          chips(l10n.frequencyLabel, [
            for (final f in _frequencies)
              ChoiceChip(
                label: Text(frequencyLabel(l10n, f)),
                selected: _sameFreq(f, _frequency),
                onSelected: (_) => setState(() => _frequency = f),
              ),
          ]),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.startDate),
                  subtitle: Text(shortDate(context, _start)),
                  onTap: () async {
                    final d = await _pickDate(_start);
                    if (d != null) setState(() => _start = d);
                  },
                ),
              ),
              Expanded(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.endDate),
                  subtitle: Text(
                    _end == null ? l10n.noEndDate : shortDate(context, _end!),
                  ),
                  trailing: _end == null
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () => setState(() => _end = null),
                        ),
                  onTap: () async {
                    final d = await _pickDate(_end ?? _start, first: _start);
                    if (d != null) setState(() => _end = d);
                  },
                ),
              ),
            ],
          ),
          if (live != null && live.status == RecurringStatus.active)
            Text(
              l10n.nextOn(shortDate(context, live.nextDueDate)),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          if (_type != TxType.transfer)
            chips(l10n.categoryLabel, [
              for (final c in categories)
                ChoiceChip(
                  avatar: Text(c.emoji),
                  label: Text(categoryLabel(l10n, c)),
                  selected: _categoryId == c.id,
                  onSelected: (s) =>
                      setState(() => _categoryId = s ? c.id : null),
                ),
            ]),
          chips(
            switch (_type) {
              TxType.income => l10n.paidInto,
              TxType.transfer => l10n.fromAccount,
              _ => l10n.paidFrom,
            },
            error: _showErrors && _accountId == null,
            [
              for (final a in accounts)
                ChoiceChip(
                  avatar: Icon(accountKindIcon(a.kind), size: 18),
                  label: Text(a.name),
                  selected: _accountId == a.id,
                  onSelected: (_) => setState(() {
                    _accountId = a.id;
                    if (_toAccountId == a.id) _toAccountId = null;
                  }),
                ),
            ],
          ),
          if (_type == TxType.transfer)
            chips(
              l10n.toAccountLabel,
              error:
                  _showErrors &&
                  (_toAccountId == null || _toAccountId == _accountId),
              [
                for (final a in accounts)
                  if (a.id != _accountId)
                    ChoiceChip(
                      avatar: Icon(accountKindIcon(a.kind), size: 18),
                      label: Text(a.name),
                      selected: _toAccountId == a.id,
                      onSelected: (_) => setState(() => _toAccountId = a.id),
                    ),
              ],
            ),
          chips(l10n.responsible, [
            for (final p in profiles)
              ChoiceChip(
                avatar: ProfileAvatar(profile: p, radius: 11),
                label: Text(p.name),
                selected: _profileId == p.id,
                onSelected: (_) => setState(() => _profileId = p.id),
              ),
          ]),
          const SizedBox(height: 8),
          chips(l10n.amountKindLabel, [
            ChoiceChip(
              avatar: const Icon(Icons.lock_outline, size: 18),
              label: Text(l10n.amountFixed),
              selected: _auto,
              onSelected: (_) => setState(() => _auto = true),
            ),
            ChoiceChip(
              avatar: const Icon(Icons.edit_outlined, size: 18),
              label: Text(l10n.amountVaries),
              selected: !_auto,
              onSelected: (_) => setState(() => _auto = false),
            ),
          ]),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              _auto ? l10n.amountFixedHelp : l10n.amountVariesHelp,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: Text(_isNew ? l10n.createAction : l10n.save),
          ),
          if (versions.length > 1) ...[
            SectionHeader(l10n.amountHistory),
            for (final v in versions.reversed)
              ListTile(
                dense: true,
                title: Text(Money.format(v.amountMinor, currency)),
                trailing: Text(
                  l10n.fromDate(shortDate(context, v.effectiveFrom)),
                ),
              ),
          ],
          if (history != null && history.isNotEmpty) ...[
            SectionHeader(l10n.pastPayments),
            for (final t in history.take(24)) TxnTile(txn: t),
          ],
        ],
      ),
    );
  }
}
