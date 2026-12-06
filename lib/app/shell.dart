import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/transactions/presentation/quick_add_sheet.dart';
import 'background_jobs.dart';
import '../l10n/gen/app_localizations.dart';

/// Bottom navigation: Timeline · Accounts · (+) · Needs · Reports.
///
/// The centre item isn't a branch: it opens the quick-add bottom sheet from
/// anywhere, so recording an expense never leaves the current tab.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const _addIndex = 2;

  int get _navIndex => shell.currentIndex >= _addIndex
      ? shell.currentIndex + 1
      : shell.currentIndex;

  void _onTap(BuildContext context, int index) {
    if (index == _addIndex) {
      HapticFeedback.lightImpact();
      showQuickAddSheet(context);
      return;
    }
    final branch = index > _addIndex ? index - 1 : index;
    shell.goBranch(branch, initialLocation: branch == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return BackgroundJobs(
      child: Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _navIndex,
          onDestinationSelected: (i) => _onTap(context, i),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.view_timeline_outlined),
              selectedIcon: const Icon(Icons.view_timeline),
              label: l10n.navTimeline,
            ),
            NavigationDestination(
              icon: const Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: const Icon(Icons.account_balance_wallet),
              label: l10n.navAccounts,
            ),
            NavigationDestination(
              icon: CircleAvatar(
                radius: 24,
                backgroundColor: scheme.primary,
                foregroundColor: scheme.onPrimary,
                child: const Icon(Icons.add, size: 28),
              ),
              label: l10n.navAdd,
            ),
            NavigationDestination(
              icon: const Icon(Icons.checklist_outlined),
              selectedIcon: const Icon(Icons.checklist),
              label: l10n.navNeeds,
            ),
            NavigationDestination(
              icon: const Icon(Icons.insights_outlined),
              selectedIcon: const Icon(Icons.insights),
              label: l10n.navReports,
            ),
          ],
        ),
      ),
    );
  }
}
