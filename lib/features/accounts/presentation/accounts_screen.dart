import 'package:material_ui/material_ui.dart';

import '../../../app/placeholder_screen.dart';
import '../../../l10n/gen/app_localizations.dart';

class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) => PlaceholderScreen(
    title: AppLocalizations.of(context).navAccounts,
    icon: Icons.account_balance_wallet_outlined,
  );
}
