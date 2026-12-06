// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'HomeFlow';

  @override
  String get tagline => 'Your household money journal.';

  @override
  String get continueAction => 'Continue';

  @override
  String get signOut => 'Sign out';

  @override
  String get navTimeline => 'Timeline';

  @override
  String get navAccounts => 'Accounts';

  @override
  String get navAdd => 'Add';

  @override
  String get navNeeds => 'Needs';

  @override
  String get navReports => 'Reports';

  @override
  String get createHouseholdTitle => 'Set up your household';

  @override
  String get householdNameLabel => 'Household name';

  @override
  String get yourNameLabel => 'Your name';

  @override
  String get createAction => 'Create';

  @override
  String get requiredField => 'Required';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get txExpense => 'Expense';

  @override
  String get txWithdrawal => 'Money taken';

  @override
  String get txDeposit => 'Money added';

  @override
  String get txTransfer => 'Transfer';

  @override
  String somethingWentWrong(Object error) {
    return 'Something went wrong: $error';
  }
}
