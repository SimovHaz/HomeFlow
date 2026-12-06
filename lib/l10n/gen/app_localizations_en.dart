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
  String get createHouseholdTitle => 'Welcome';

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

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get switchProfile => 'Switch parent';

  @override
  String enterPinFor(String name) {
    return 'Enter $name\'s PIN';
  }

  @override
  String pinLocked(int seconds) {
    return 'Too many tries. Wait $seconds s.';
  }

  @override
  String get pinWrong => 'Wrong PIN';

  @override
  String get retry => 'Try again';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get save => 'Save';

  @override
  String get choosePin => 'Choose a PIN';

  @override
  String get confirmPin => 'Confirm the PIN';

  @override
  String get pinMismatch => 'The PINs don\'t match';

  @override
  String get nameLabel => 'Name';

  @override
  String get avatarLabel => 'Avatar';

  @override
  String get colorLabel => 'Colour';

  @override
  String get pinLabel => 'PIN';

  @override
  String get pinExplainer =>
      'Asked when someone switches to your profile on another phone.';

  @override
  String setPinDigits(int count) {
    return 'Set a $count-digit PIN';
  }

  @override
  String get changePin => 'Change PIN';

  @override
  String get removePin => 'Remove PIN';

  @override
  String get settings => 'Settings';

  @override
  String get parents => 'Parents';

  @override
  String get pinIsSet => 'PIN set';

  @override
  String get inviteParent => 'Invite the other parent';

  @override
  String get inviteInstructions =>
      'On their phone: sign in, choose “Join” and enter this code.';

  @override
  String inviteExpires(String date) {
    return 'Valid until $date';
  }

  @override
  String get copy => 'Copy';

  @override
  String get done => 'Done';

  @override
  String get inviteNotFound => 'This code doesn\'t exist';

  @override
  String get inviteExpired => 'This code has expired';

  @override
  String get createHousehold => 'Create';

  @override
  String get joinHousehold => 'Join';

  @override
  String get inviteCodeLabel => 'Invite code';

  @override
  String get inviteCodeInvalid => 'Enter the 6-character code';

  @override
  String get joinAction => 'Join household';
}
