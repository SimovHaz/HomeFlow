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
  String get txExpense => 'Spend';

  @override
  String get txTransfer => 'Move';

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

  @override
  String get accountKindBank => 'Bank';

  @override
  String get accountKindCash => 'Cash';

  @override
  String get accountKindSavings => 'Savings';

  @override
  String get accountLabel => 'Account';

  @override
  String get accountNameHint => 'e.g. Joint account, My wallet';

  @override
  String get accountNameLabel => 'Account name';

  @override
  String activeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active',
      one: '1 active',
      zero: 'None yet',
    );
    return '$_temp0';
  }

  @override
  String get actualBalance => 'Actual balance';

  @override
  String get addAccount => 'Add account';

  @override
  String get addEntry => 'Add';

  @override
  String get addFirstEntry => 'Add the first one';

  @override
  String get addNeedHint => 'Add an item, e.g. \"2 milk\"';

  @override
  String get addScheduled => 'New scheduled entry';

  @override
  String get adjustBalance => 'Adjust balance';

  @override
  String get adjustBalanceHelp =>
      'Enter what the account really holds. The difference is recorded as an adjustment.';

  @override
  String get adjustShort => 'Adjust';

  @override
  String get amountHistory => 'Amount history';

  @override
  String get amountLabel => 'Amount';

  @override
  String get archive => 'Archive';

  @override
  String archivedAccounts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archived accounts',
      one: '1 archived account',
    );
    return '$_temp0';
  }

  @override
  String get balanceChanges => 'Balance changes';

  @override
  String get belongsTo => 'Belongs to';

  @override
  String boughtItem(String name) {
    return 'Bought: $name';
  }

  @override
  String get byAccount => 'Spending by account';

  @override
  String get byCategory => 'By category';

  @override
  String get byParent => 'By parent';

  @override
  String get cancel => 'Cancel';

  @override
  String get cashVsCard => 'Cash vs card';

  @override
  String get catEatingOut => 'Eating out';

  @override
  String get catGroceries => 'Groceries';

  @override
  String get catHealth => 'Health';

  @override
  String get catHousing => 'Housing';

  @override
  String get catKids => 'Kids';

  @override
  String get catLeisure => 'Leisure';

  @override
  String get catOther => 'Other';

  @override
  String get catSubscriptions => 'Subscriptions';

  @override
  String get catTransport => 'Transport';

  @override
  String get catUtilities => 'Utilities';

  @override
  String get categoryLabel => 'Category';

  @override
  String get changeAmount => 'Change amount';

  @override
  String get changeAmountHelp =>
      'Payments before this date keep their old amount.';

  @override
  String get clear => 'Clear';

  @override
  String get comingUp => 'Coming up';

  @override
  String comparedToLastMonth(String diff, String before) {
    return '$diff vs last month ($before)';
  }

  @override
  String get confirm => 'Confirm';

  @override
  String get currentBalance => 'Current balance';

  @override
  String get currentBalanceHelp => 'What the account holds today';

  @override
  String get dateLabel => 'Date';

  @override
  String get delete => 'Delete';

  @override
  String get deleteScheduledBody =>
      'The schedule is removed. Payments already recorded stay in the timeline.';

  @override
  String get deleteScheduledTitle => 'Delete this scheduled payment?';

  @override
  String get deleteTxnBody => 'The account balance will be updated.';

  @override
  String get deleteTxnTitle => 'Delete this entry?';

  @override
  String get edit => 'Edit';

  @override
  String get editAccount => 'Edit account';

  @override
  String get editScheduled => 'Scheduled payment';

  @override
  String get effectiveFrom => 'Effective from';

  @override
  String get endDate => 'End date';

  @override
  String get estimatedPrice => 'Estimated price (each)';

  @override
  String estimatedTotal(String amount) {
    return 'About $amount in total';
  }

  @override
  String get filterAccount => 'Account';

  @override
  String get filterMonth => 'Month';

  @override
  String get filterParent => 'Parent';

  @override
  String get filterType => 'Type';

  @override
  String freqEveryNMonths(int count) {
    return 'Every $count months';
  }

  @override
  String freqEveryNWeeks(int count) {
    return 'Every $count weeks';
  }

  @override
  String get freqMonthly => 'Monthly';

  @override
  String get freqQuarterly => 'Quarterly';

  @override
  String get freqWeekly => 'Weekly';

  @override
  String get freqYearly => 'Yearly';

  @override
  String get frequencyLabel => 'How often';

  @override
  String get fromAccount => 'From';

  @override
  String fromDate(String date) {
    return 'from $date';
  }

  @override
  String get history => 'History';

  @override
  String get intoAccount => 'Into';

  @override
  String get manualShort => 'to confirm';

  @override
  String get methodBankTransfer => 'Transfer';

  @override
  String get methodCard => 'Card';

  @override
  String get methodCash => 'Cash';

  @override
  String get methodLabel => 'Paid with';

  @override
  String get needsConnection =>
      'This needs an internet connection. Try again in a moment.';

  @override
  String get needsEmpty => 'Nothing to buy. Add what the home needs above.';

  @override
  String get net => 'Balance';

  @override
  String get newAmount => 'New amount';

  @override
  String get next30Days => 'Next 30 days';

  @override
  String nextOn(String date) {
    return 'next $date';
  }

  @override
  String nextPayment(String name, String amount, String when) {
    return 'Next: $name $amount, $when';
  }

  @override
  String get noAccountsHint =>
      'Add your accounts (bank, cash wallet, joint account) to start recording.';

  @override
  String get noAccountsYet => 'No accounts yet';

  @override
  String get noDataThisMonth => 'Nothing recorded this month.';

  @override
  String get noEndDate => 'None';

  @override
  String get noMatches => 'No entries match these filters.';

  @override
  String get noScheduledHint =>
      'Rent, internet, insurance… Add them once and they\'re recorded for you.';

  @override
  String get noteHint => 'Note (optional)';

  @override
  String get nothingYet => 'Nothing yet';

  @override
  String get now => 'Now';

  @override
  String get occasional => 'Occasional';

  @override
  String get optional => 'Optional';

  @override
  String get paidFrom => 'Paid from';

  @override
  String get parentLabel => 'Parent';

  @override
  String parentSpent(String name) {
    return '$name spent';
  }

  @override
  String parentTook(String name) {
    return '$name took';
  }

  @override
  String get pastPayments => 'Past payments';

  @override
  String get pause => 'Pause';

  @override
  String purchasedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bought',
      one: '1 bought',
    );
    return '$_temp0';
  }

  @override
  String get quantity => 'Quantity';

  @override
  String get recordExpense => 'Record expense';

  @override
  String get recordedFromSchedule => 'Recorded from a scheduled payment';

  @override
  String get responsible => 'Responsible';

  @override
  String get resume => 'Resume';

  @override
  String get sameAsLastMonth => 'Same as last month';

  @override
  String get savedEntry => 'Saved';

  @override
  String get scheduled => 'Scheduled';

  @override
  String get scheduledNameHint => 'e.g. Rent, Internet';

  @override
  String get scheduledNameLabel => 'Name';

  @override
  String get scheduledPayments => 'Scheduled';

  @override
  String get scheduledVsOccasional => 'Scheduled vs occasional';

  @override
  String get sharedAccount => 'Shared';

  @override
  String get skip => 'Skip';

  @override
  String get spendingTrend => 'Spending over 6 months';

  @override
  String spentAmount(String amount) {
    return '$amount spent';
  }

  @override
  String get startDate => 'Start date';

  @override
  String get statusActive => 'Active';

  @override
  String get statusCancelled => 'Stopped';

  @override
  String get statusEnded => 'Ended';

  @override
  String get statusPaused => 'Paused';

  @override
  String get stop => 'Stop';

  @override
  String get stopScheduledBody =>
      'No more payments will be recorded. Past payments stay in the timeline.';

  @override
  String get stopScheduledTitle => 'Stop this payment?';

  @override
  String get stoppedSection => 'Stopped or ended';

  @override
  String get timelineEmpty =>
      'Your shared timeline is empty. Tap + to record an expense in a few taps.';

  @override
  String get toAccountLabel => 'To';

  @override
  String get toConfirm => 'To confirm';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get totalBalance => 'Total across accounts';

  @override
  String get totalIncoming => 'Came in';

  @override
  String get totalSpent => 'Spent this month';

  @override
  String get totalTaken => 'Taken';

  @override
  String get txAdjustment => 'Adjustment';

  @override
  String get typeLabel => 'Type';

  @override
  String get unarchive => 'Restore';

  @override
  String get uncategorized => 'No category';

  @override
  String get undo => 'Undo';

  @override
  String get unspecified => 'Not set';

  @override
  String get upcomingThisMonth => 'Still to pay this month';

  @override
  String vsLastMonth(String percent) {
    return '$percent% vs last month';
  }

  @override
  String get whoLabel => 'Who';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get txIncome => 'Receive';

  @override
  String get catSalary => 'Salary';

  @override
  String get catAllowances => 'Allowances';

  @override
  String get catRefund => 'Refund';

  @override
  String get catGift => 'Gift';

  @override
  String get catOtherIncome => 'Other income';

  @override
  String get incomeByCategory => 'Money in by category';

  @override
  String walletName(String name) {
    return '$name\'s cash';
  }

  @override
  String get refundFor => 'Refund for';

  @override
  String get takeCash => 'Take cash';

  @override
  String get swapAccounts => 'Swap accounts';

  @override
  String get expected => 'Expected';

  @override
  String get scheduledIncomeHint => 'e.g. Salary, Family allowance';

  @override
  String get scheduledMoveHint => 'e.g. Savings, Weekly cash';

  @override
  String get paidInto => 'Paid into';

  @override
  String get amountKindLabel => 'Amount';

  @override
  String get amountFixed => 'Fixed';

  @override
  String get amountVaries => 'Varies';

  @override
  String get amountFixedHelp =>
      'Recorded automatically on the due date, next time the app opens.';

  @override
  String get amountVariesHelp =>
      'On the due date it waits in the timeline so you can enter the real amount.';

  @override
  String get catFuel => 'Fuel';

  @override
  String get catVehicle => 'Car & repairs';
}
