import 'package:material_ui/material_ui.dart';

import '../../../app/placeholder_screen.dart';
import '../../../l10n/gen/app_localizations.dart';

class NeedsScreen extends StatelessWidget {
  const NeedsScreen({super.key});

  @override
  Widget build(BuildContext context) => PlaceholderScreen(
    title: AppLocalizations.of(context).navNeeds,
    icon: Icons.checklist_outlined,
  );
}
