import 'package:material_ui/material_ui.dart';

import '../../../app/placeholder_screen.dart';
import '../../../l10n/gen/app_localizations.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) => PlaceholderScreen(
    title: AppLocalizations.of(context).navReports,
    icon: Icons.insights_outlined,
  );
}
