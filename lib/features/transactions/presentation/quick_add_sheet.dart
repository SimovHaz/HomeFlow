import 'package:material_ui/material_ui.dart';

import '../../../l10n/gen/app_localizations.dart';

/// Quick transaction entry. Phase 3 fills this with preset amounts, keypad,
/// profile/account pickers and smart defaults.
Future<void> showQuickAddSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<int>(
              segments: [
                ButtonSegment(value: 0, label: Text(l10n.txExpense)),
                ButtonSegment(value: 1, label: Text(l10n.txWithdrawal)),
                ButtonSegment(value: 2, label: Text(l10n.txDeposit)),
                ButtonSegment(value: 3, label: Text(l10n.txTransfer)),
              ],
              selected: const {0},
              showSelectedIcon: false,
              onSelectionChanged: (_) {},
            ),
            const SizedBox(height: 32),
            Center(child: Text(l10n.comingSoon)),
          ],
        ),
      );
    },
  );
}
