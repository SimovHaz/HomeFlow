import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/household_scope.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/profile_avatar.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../categories/data/category_repository.dart';
import '../../profiles/data/active_profile.dart';
import '../../profiles/data/profile_repository.dart';
import '../../profiles/presentation/profile_switcher.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/presentation/quick_add_sheet.dart';
import '../data/needs_repository.dart';
import '../domain/need_item.dart';

/// Quick-entry parsing for the needs list.
abstract final class NeedsScreenParse {
  /// "Milk", "2 milk", "milk x2" → name + quantity.
  static (String, int) parse(String raw) {
    var text = raw.trim();
    var qty = 1;
    final leading = RegExp(r'^(\d{1,3})\s*[x×]?\s+(.+)$').firstMatch(text);
    final trailing = RegExp(r'^(.+?)\s*[x×]\s*(\d{1,3})$').firstMatch(text);
    if (leading != null) {
      qty = int.parse(leading.group(1)!);
      text = leading.group(2)!;
    } else if (trailing != null) {
      text = trailing.group(1)!;
      qty = int.parse(trailing.group(2)!);
    }
    return (text.trim(), qty < 1 ? 1 : qty);
  }
}

/// Shared shopping checklist.
class NeedsScreen extends ConsumerStatefulWidget {
  const NeedsScreen({super.key});

  @override
  ConsumerState<NeedsScreen> createState() => _NeedsScreenState();
}

class _NeedsScreenState extends ConsumerState<NeedsScreen> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  bool _showPurchased = false;

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  static (String, int) parseEntry(String raw) => NeedsScreenParse.parse(raw);

  void _add() {
    final hid = ref.read(householdIdProvider);
    final (name, qty) = parseEntry(_input.text);
    if (hid == null || name.isEmpty) return;
    ref
        .read(needsRepositoryProvider)
        .add(hid, NeedItem(id: '', name: name, quantity: qty));
    HapticFeedback.lightImpact();
    _input.clear();
    _focus.requestFocus();
  }

  void _toggle(NeedItem item) {
    final hid = ref.read(householdIdProvider);
    if (hid == null) return;
    final purchasing = !item.purchased;
    ref
        .read(needsRepositoryProvider)
        .setPurchased(
          hid,
          item,
          purchased: purchasing,
          profileId: ref.read(activeProfileProvider)?.id,
        );
    HapticFeedback.selectionClick();
    if (!purchasing || item.transactionId != null) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 6),
          content: Text(l10n.boughtItem(item.name)),
          action: SnackBarAction(
            label: l10n.recordExpense,
            onPressed: () => _recordExpense(item),
          ),
        ),
      );
  }

  void _recordExpense(NeedItem item) {
    showQuickAddSheet(
      context,
      type: TxType.expense,
      amountMinor: item.estimatedTotalMinor,
      note: item.quantity > 1 ? '${item.name} ×${item.quantity}' : item.name,
      categoryId: item.categoryId ?? 'groceries',
      needId: item.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final async = ref.watch(needsProvider);
    final items = async.value ?? const <NeedItem>[];
    final open = [
      for (final i in items)
        if (!i.purchased) i,
    ];
    final done = [
      for (final i in items)
        if (i.purchased) i,
    ]..sort((a, b) => b.purchasedAt!.compareTo(a.purchasedAt!));
    final currency = ref.watch(currencyProvider);
    final estimate = open.fold<int>(
      0,
      (s, i) => s + (i.estimatedTotalMinor ?? 0),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navNeeds),
        actions: const [ProfileSwitcherButton(), SizedBox(width: 8)],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _input,
              focusNode: _focus,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _add(),
              decoration: InputDecoration(
                hintText: l10n.addNeedHint,
                prefixIcon: const Icon(Icons.add),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_upward),
                  onPressed: _add,
                ),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: async.isLoading && !async.hasValue
                ? const Center(child: CircularProgressIndicator())
                : items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.shopping_basket_outlined,
                            size: 56,
                            color: theme.colorScheme.outline,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.needsEmpty,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.only(bottom: 24),
                    children: [
                      if (estimate > 0)
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            20,
                            0,
                            20,
                            4,
                          ),
                          child: Text(
                            l10n.estimatedTotal(
                              Money.format(estimate, currency),
                            ),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      for (final i in open)
                        _NeedTile(
                          item: i,
                          onToggle: () => _toggle(i),
                          onRecord: () => _recordExpense(i),
                        ),
                      if (done.isNotEmpty) ...[
                        ListTile(
                          title: Text(l10n.purchasedCount(done.length)),
                          leading: Icon(
                            _showPurchased
                                ? Icons.expand_less
                                : Icons.expand_more,
                          ),
                          trailing: TextButton(
                            onPressed: () {
                              final hid = ref.read(householdIdProvider);
                              if (hid != null) {
                                ref
                                    .read(needsRepositoryProvider)
                                    .clearPurchased(hid, done);
                              }
                            },
                            child: Text(l10n.clear),
                          ),
                          onTap: () =>
                              setState(() => _showPurchased = !_showPurchased),
                        ),
                        if (_showPurchased)
                          for (final i in done)
                            _NeedTile(
                              item: i,
                              onToggle: () => _toggle(i),
                              onRecord: () => _recordExpense(i),
                            ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _NeedTile extends ConsumerWidget {
  const _NeedTile({
    required this.item,
    required this.onToggle,
    required this.onRecord,
  });

  final NeedItem item;
  final VoidCallback onToggle;
  final VoidCallback onRecord;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currency = ref.watch(currencyProvider);
    final cat = ref.watch(categoryMapProvider)[item.categoryId];
    final buyer = (ref.watch(profilesProvider).value ?? const [])
        .where((p) => p.id == item.purchasedByProfileId)
        .firstOrNull;
    final leadingCheck = Checkbox(
      value: item.purchased,
      onChanged: (_) => onToggle(),
    );
    final hid = ref.watch(householdIdProvider);
    final details = [
      if (item.quantity > 1) '×${item.quantity}',
      if (item.estimatedTotalMinor != null)
        '~${Money.format(item.estimatedTotalMinor!, currency)}',
      if (cat != null) '${cat.emoji} ${categoryLabel(l10n, cat)}',
    ];

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        color: theme.colorScheme.errorContainer,
        child: Icon(Icons.delete_outline, color: theme.colorScheme.error),
      ),
      onDismissed: (_) {
        if (hid != null) ref.read(needsRepositoryProvider).delete(hid, item.id);
      },
      child: ListTile(
        minTileHeight: 60,
        leading: item.purchased && buyer != null
            ? Stack(
                clipBehavior: Clip.none,
                children: [
                  leadingCheck,
                  PositionedDirectional(
                    end: -2,
                    bottom: -2,
                    child: ProfileAvatar(profile: buyer, radius: 8),
                  ),
                ],
              )
            : leadingCheck,
        title: Text(
          item.name,
          style: item.purchased
              ? TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: theme.colorScheme.outline,
                )
              : null,
        ),
        subtitle: details.isEmpty ? null : Text(details.join(' · ')),
        trailing: item.purchased
            ? (item.transactionId != null
                  ? const Icon(Icons.receipt_long, size: 20)
                  : IconButton(
                      tooltip: l10n.recordExpense,
                      icon: const Icon(Icons.add_card),
                      onPressed: onRecord,
                    ))
            : null,
        onTap: () => _edit(context, ref),
      ),
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref) =>
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => _NeedEditor(item: item),
      );
}

class _NeedEditor extends ConsumerStatefulWidget {
  const _NeedEditor({required this.item});

  final NeedItem item;

  @override
  ConsumerState<_NeedEditor> createState() => _NeedEditorState();
}

class _NeedEditorState extends ConsumerState<_NeedEditor> {
  late final _name = TextEditingController(text: widget.item.name);
  late final _price = TextEditingController(
    text: widget.item.estimatedPriceMinor == null
        ? ''
        : Money.toInput(widget.item.estimatedPriceMinor!),
  );
  late int _qty = widget.item.quantity;
  late String? _categoryId = widget.item.categoryId;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  void _save() {
    final hid = ref.read(householdIdProvider);
    final name = _name.text.trim();
    if (hid == null || name.isEmpty) return;
    final price = Money.parseMinor(_price.text);
    ref
        .read(needsRepositoryProvider)
        .update(
          hid,
          widget.item.copyWith(
            name: name,
            quantity: _qty,
            estimatedPriceMinor: () => price,
            categoryId: () => _categoryId,
          ),
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currency = ref.watch(currencyProvider);
    final categories = [
      for (final c in ref.watch(categoriesProvider).value ?? const [])
        if (!c.archived) c,
    ];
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
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.nameLabel,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(l10n.quantity),
                const Spacer(),
                IconButton.outlined(
                  icon: const Icon(Icons.remove),
                  onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                ),
                SizedBox(
                  width: 48,
                  child: Text(
                    '$_qty',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton.outlined(
                  icon: const Icon(Icons.add),
                  onPressed: () => setState(() => _qty++),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _price,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.estimatedPrice,
                helperText: l10n.optional,
                suffixText: currency,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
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
            const SizedBox(height: 20),
            FilledButton(onPressed: _save, child: Text(l10n.save)),
          ],
        ),
      ),
    );
  }
}
