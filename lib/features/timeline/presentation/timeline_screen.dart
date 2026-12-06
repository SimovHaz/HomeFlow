import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/placeholder_screen.dart';
import '../../../app/router.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../household/data/household_repository.dart';
import '../../profiles/presentation/profile_switcher.dart';

class TimelineScreen extends ConsumerWidget {
  const TimelineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final household = ref.watch(currentHouseholdProvider).value;
    return PlaceholderScreen(
      title: household?.name ?? l10n.navTimeline,
      icon: Icons.view_timeline_outlined,
      actions: [
        IconButton(
          tooltip: l10n.settings,
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => context.push(Routes.settings),
        ),
        const ProfileSwitcherButton(),
        const SizedBox(width: 8),
      ],
    );
  }
}
