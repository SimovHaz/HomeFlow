import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'HomeFlow'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Your household money journal.'**
  String get tagline;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @navTimeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get navTimeline;

  /// No description provided for @navAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get navAccounts;

  /// No description provided for @navAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get navAdd;

  /// No description provided for @navNeeds.
  ///
  /// In en, this message translates to:
  /// **'Needs'**
  String get navNeeds;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @createHouseholdTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get createHouseholdTitle;

  /// No description provided for @householdNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Household name'**
  String get householdNameLabel;

  /// No description provided for @yourNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourNameLabel;

  /// No description provided for @createAction.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get createAction;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredField;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @txExpense.
  ///
  /// In en, this message translates to:
  /// **'Spend'**
  String get txExpense;

  /// No description provided for @txTransfer.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get txTransfer;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong: {error}'**
  String somethingWentWrong(Object error);

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @switchProfile.
  ///
  /// In en, this message translates to:
  /// **'Switch parent'**
  String get switchProfile;

  /// No description provided for @enterPinFor.
  ///
  /// In en, this message translates to:
  /// **'Enter {name}\'s PIN'**
  String enterPinFor(String name);

  /// No description provided for @pinLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait {seconds} s.'**
  String pinLocked(int seconds);

  /// No description provided for @pinWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN'**
  String get pinWrong;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @choosePin.
  ///
  /// In en, this message translates to:
  /// **'Choose a PIN'**
  String get choosePin;

  /// No description provided for @confirmPin.
  ///
  /// In en, this message translates to:
  /// **'Confirm the PIN'**
  String get confirmPin;

  /// No description provided for @pinMismatch.
  ///
  /// In en, this message translates to:
  /// **'The PINs don\'t match'**
  String get pinMismatch;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @avatarLabel.
  ///
  /// In en, this message translates to:
  /// **'Avatar'**
  String get avatarLabel;

  /// No description provided for @colorLabel.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get colorLabel;

  /// No description provided for @pinLabel.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get pinLabel;

  /// No description provided for @pinExplainer.
  ///
  /// In en, this message translates to:
  /// **'Asked when someone switches to your profile on another phone.'**
  String get pinExplainer;

  /// No description provided for @setPinDigits.
  ///
  /// In en, this message translates to:
  /// **'Set a {count}-digit PIN'**
  String setPinDigits(int count);

  /// No description provided for @changePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changePin;

  /// No description provided for @removePin.
  ///
  /// In en, this message translates to:
  /// **'Remove PIN'**
  String get removePin;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @parents.
  ///
  /// In en, this message translates to:
  /// **'Parents'**
  String get parents;

  /// No description provided for @pinIsSet.
  ///
  /// In en, this message translates to:
  /// **'PIN set'**
  String get pinIsSet;

  /// No description provided for @inviteParent.
  ///
  /// In en, this message translates to:
  /// **'Invite the other parent'**
  String get inviteParent;

  /// No description provided for @inviteInstructions.
  ///
  /// In en, this message translates to:
  /// **'On their phone: sign in, choose “Join” and enter this code.'**
  String get inviteInstructions;

  /// No description provided for @inviteExpires.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String inviteExpires(String date);

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @inviteNotFound.
  ///
  /// In en, this message translates to:
  /// **'This code doesn\'t exist'**
  String get inviteNotFound;

  /// No description provided for @inviteExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired'**
  String get inviteExpired;

  /// No description provided for @createHousehold.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get createHousehold;

  /// No description provided for @joinHousehold.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get joinHousehold;

  /// No description provided for @inviteCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get inviteCodeLabel;

  /// No description provided for @inviteCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-character code'**
  String get inviteCodeInvalid;

  /// No description provided for @joinAction.
  ///
  /// In en, this message translates to:
  /// **'Join household'**
  String get joinAction;

  /// No description provided for @accountKindBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get accountKindBank;

  /// No description provided for @accountKindCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get accountKindCash;

  /// No description provided for @accountKindSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get accountKindSavings;

  /// No description provided for @accountLabel.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountLabel;

  /// No description provided for @accountNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Joint account, My wallet'**
  String get accountNameHint;

  /// No description provided for @accountNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get accountNameLabel;

  /// No description provided for @activeCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None yet} =1{1 active} other{{count} active}}'**
  String activeCount(int count);

  /// No description provided for @actualBalance.
  ///
  /// In en, this message translates to:
  /// **'Actual balance'**
  String get actualBalance;

  /// No description provided for @addAccount.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get addAccount;

  /// No description provided for @addEntry.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addEntry;

  /// No description provided for @addFirstEntry.
  ///
  /// In en, this message translates to:
  /// **'Add the first one'**
  String get addFirstEntry;

  /// No description provided for @addNeedHint.
  ///
  /// In en, this message translates to:
  /// **'Add an item, e.g. \"2 milk\"'**
  String get addNeedHint;

  /// No description provided for @addScheduled.
  ///
  /// In en, this message translates to:
  /// **'New scheduled entry'**
  String get addScheduled;

  /// No description provided for @adjustBalance.
  ///
  /// In en, this message translates to:
  /// **'Adjust balance'**
  String get adjustBalance;

  /// No description provided for @adjustBalanceHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter what the account really holds. The difference is recorded as an adjustment.'**
  String get adjustBalanceHelp;

  /// No description provided for @adjustShort.
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get adjustShort;

  /// No description provided for @amountHistory.
  ///
  /// In en, this message translates to:
  /// **'Amount history'**
  String get amountHistory;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @archivedAccounts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 archived account} other{{count} archived accounts}}'**
  String archivedAccounts(int count);

  /// No description provided for @balanceChanges.
  ///
  /// In en, this message translates to:
  /// **'Balance changes'**
  String get balanceChanges;

  /// No description provided for @belongsTo.
  ///
  /// In en, this message translates to:
  /// **'Belongs to'**
  String get belongsTo;

  /// No description provided for @boughtItem.
  ///
  /// In en, this message translates to:
  /// **'Bought: {name}'**
  String boughtItem(String name);

  /// No description provided for @byAccount.
  ///
  /// In en, this message translates to:
  /// **'Spending by account'**
  String get byAccount;

  /// No description provided for @byCategory.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get byCategory;

  /// No description provided for @byParent.
  ///
  /// In en, this message translates to:
  /// **'By parent'**
  String get byParent;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @cashVsCard.
  ///
  /// In en, this message translates to:
  /// **'Cash vs card'**
  String get cashVsCard;

  /// No description provided for @catEatingOut.
  ///
  /// In en, this message translates to:
  /// **'Eating out'**
  String get catEatingOut;

  /// No description provided for @catGroceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get catGroceries;

  /// No description provided for @catHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get catHealth;

  /// No description provided for @catHousing.
  ///
  /// In en, this message translates to:
  /// **'Housing'**
  String get catHousing;

  /// No description provided for @catKids.
  ///
  /// In en, this message translates to:
  /// **'Kids'**
  String get catKids;

  /// No description provided for @catLeisure.
  ///
  /// In en, this message translates to:
  /// **'Leisure'**
  String get catLeisure;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @catSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get catSubscriptions;

  /// No description provided for @catTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get catTransport;

  /// No description provided for @catUtilities.
  ///
  /// In en, this message translates to:
  /// **'Utilities'**
  String get catUtilities;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @changeAmount.
  ///
  /// In en, this message translates to:
  /// **'Change amount'**
  String get changeAmount;

  /// No description provided for @changeAmountHelp.
  ///
  /// In en, this message translates to:
  /// **'Payments before this date keep their old amount.'**
  String get changeAmountHelp;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @comingUp.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get comingUp;

  /// No description provided for @comparedToLastMonth.
  ///
  /// In en, this message translates to:
  /// **'{diff} vs last month ({before})'**
  String comparedToLastMonth(String diff, String before);

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @currentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current balance'**
  String get currentBalance;

  /// No description provided for @currentBalanceHelp.
  ///
  /// In en, this message translates to:
  /// **'What the account holds today'**
  String get currentBalanceHelp;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteScheduledBody.
  ///
  /// In en, this message translates to:
  /// **'The schedule is removed. Payments already recorded stay in the timeline.'**
  String get deleteScheduledBody;

  /// No description provided for @deleteScheduledTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this scheduled payment?'**
  String get deleteScheduledTitle;

  /// No description provided for @deleteTxnBody.
  ///
  /// In en, this message translates to:
  /// **'The account balance will be updated.'**
  String get deleteTxnBody;

  /// No description provided for @deleteTxnTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get deleteTxnTitle;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @editAccount.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get editAccount;

  /// No description provided for @editScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled payment'**
  String get editScheduled;

  /// No description provided for @effectiveFrom.
  ///
  /// In en, this message translates to:
  /// **'Effective from'**
  String get effectiveFrom;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get endDate;

  /// No description provided for @estimatedPrice.
  ///
  /// In en, this message translates to:
  /// **'Estimated price (each)'**
  String get estimatedPrice;

  /// No description provided for @estimatedTotal.
  ///
  /// In en, this message translates to:
  /// **'About {amount} in total'**
  String estimatedTotal(String amount);

  /// No description provided for @filterAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get filterAccount;

  /// No description provided for @filterMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get filterMonth;

  /// No description provided for @filterParent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get filterParent;

  /// No description provided for @filterType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get filterType;

  /// No description provided for @freqEveryNMonths.
  ///
  /// In en, this message translates to:
  /// **'Every {count} months'**
  String freqEveryNMonths(int count);

  /// No description provided for @freqEveryNWeeks.
  ///
  /// In en, this message translates to:
  /// **'Every {count} weeks'**
  String freqEveryNWeeks(int count);

  /// No description provided for @freqMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get freqMonthly;

  /// No description provided for @freqQuarterly.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get freqQuarterly;

  /// No description provided for @freqWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get freqWeekly;

  /// No description provided for @freqYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get freqYearly;

  /// No description provided for @frequencyLabel.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get frequencyLabel;

  /// No description provided for @fromAccount.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fromAccount;

  /// No description provided for @fromDate.
  ///
  /// In en, this message translates to:
  /// **'from {date}'**
  String fromDate(String date);

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @intoAccount.
  ///
  /// In en, this message translates to:
  /// **'Into'**
  String get intoAccount;

  /// No description provided for @manualShort.
  ///
  /// In en, this message translates to:
  /// **'to confirm'**
  String get manualShort;

  /// No description provided for @methodBankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get methodBankTransfer;

  /// No description provided for @methodCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get methodCard;

  /// No description provided for @methodCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get methodCash;

  /// No description provided for @methodLabel.
  ///
  /// In en, this message translates to:
  /// **'Paid with'**
  String get methodLabel;

  /// No description provided for @needsConnection.
  ///
  /// In en, this message translates to:
  /// **'This needs an internet connection. Try again in a moment.'**
  String get needsConnection;

  /// No description provided for @needsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to buy. Add what the home needs above.'**
  String get needsEmpty;

  /// No description provided for @net.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get net;

  /// No description provided for @newAmount.
  ///
  /// In en, this message translates to:
  /// **'New amount'**
  String get newAmount;

  /// No description provided for @next30Days.
  ///
  /// In en, this message translates to:
  /// **'Next 30 days'**
  String get next30Days;

  /// No description provided for @nextOn.
  ///
  /// In en, this message translates to:
  /// **'next {date}'**
  String nextOn(String date);

  /// No description provided for @nextPayment.
  ///
  /// In en, this message translates to:
  /// **'Next: {name} {amount}, {when}'**
  String nextPayment(String name, String amount, String when);

  /// No description provided for @noAccountsHint.
  ///
  /// In en, this message translates to:
  /// **'Add your accounts (bank, cash wallet, joint account) to start recording.'**
  String get noAccountsHint;

  /// No description provided for @noAccountsYet.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet'**
  String get noAccountsYet;

  /// No description provided for @noDataThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded this month.'**
  String get noDataThisMonth;

  /// No description provided for @noEndDate.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noEndDate;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'No entries match these filters.'**
  String get noMatches;

  /// No description provided for @noScheduledHint.
  ///
  /// In en, this message translates to:
  /// **'Rent, internet, insurance… Add them once and they\'re recorded for you.'**
  String get noScheduledHint;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteHint;

  /// No description provided for @nothingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet'**
  String get nothingYet;

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get now;

  /// No description provided for @occasional.
  ///
  /// In en, this message translates to:
  /// **'Occasional'**
  String get occasional;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @paidFrom.
  ///
  /// In en, this message translates to:
  /// **'Paid from'**
  String get paidFrom;

  /// No description provided for @parentLabel.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get parentLabel;

  /// No description provided for @parentSpent.
  ///
  /// In en, this message translates to:
  /// **'{name} spent'**
  String parentSpent(String name);

  /// No description provided for @parentTook.
  ///
  /// In en, this message translates to:
  /// **'{name} took'**
  String parentTook(String name);

  /// No description provided for @pastPayments.
  ///
  /// In en, this message translates to:
  /// **'Past payments'**
  String get pastPayments;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @purchasedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bought} other{{count} bought}}'**
  String purchasedCount(int count);

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @recordExpense.
  ///
  /// In en, this message translates to:
  /// **'Record expense'**
  String get recordExpense;

  /// No description provided for @recordedFromSchedule.
  ///
  /// In en, this message translates to:
  /// **'Recorded from a scheduled payment'**
  String get recordedFromSchedule;

  /// No description provided for @responsible.
  ///
  /// In en, this message translates to:
  /// **'Responsible'**
  String get responsible;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @sameAsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Same as last month'**
  String get sameAsLastMonth;

  /// No description provided for @savedEntry.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedEntry;

  /// No description provided for @scheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get scheduled;

  /// No description provided for @scheduledNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Rent, Internet'**
  String get scheduledNameHint;

  /// No description provided for @scheduledNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get scheduledNameLabel;

  /// No description provided for @scheduledPayments.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get scheduledPayments;

  /// No description provided for @scheduledVsOccasional.
  ///
  /// In en, this message translates to:
  /// **'Scheduled vs occasional'**
  String get scheduledVsOccasional;

  /// No description provided for @sharedAccount.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get sharedAccount;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @spendingTrend.
  ///
  /// In en, this message translates to:
  /// **'Spending over 6 months'**
  String get spendingTrend;

  /// No description provided for @spentAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} spent'**
  String spentAmount(String amount);

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get statusCancelled;

  /// No description provided for @statusEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get statusEnded;

  /// No description provided for @statusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statusPaused;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @stopScheduledBody.
  ///
  /// In en, this message translates to:
  /// **'No more payments will be recorded. Past payments stay in the timeline.'**
  String get stopScheduledBody;

  /// No description provided for @stopScheduledTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop this payment?'**
  String get stopScheduledTitle;

  /// No description provided for @stoppedSection.
  ///
  /// In en, this message translates to:
  /// **'Stopped or ended'**
  String get stoppedSection;

  /// No description provided for @timelineEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your shared timeline is empty. Tap + to record an expense in a few taps.'**
  String get timelineEmpty;

  /// No description provided for @toAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get toAccountLabel;

  /// No description provided for @toConfirm.
  ///
  /// In en, this message translates to:
  /// **'To confirm'**
  String get toConfirm;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @totalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total across accounts'**
  String get totalBalance;

  /// No description provided for @totalIncoming.
  ///
  /// In en, this message translates to:
  /// **'Came in'**
  String get totalIncoming;

  /// No description provided for @totalSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent this month'**
  String get totalSpent;

  /// No description provided for @totalTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get totalTaken;

  /// No description provided for @txAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Adjustment'**
  String get txAdjustment;

  /// No description provided for @typeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get typeLabel;

  /// No description provided for @unarchive.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get unarchive;

  /// No description provided for @uncategorized.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get uncategorized;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @unspecified.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get unspecified;

  /// No description provided for @upcomingThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Still to pay this month'**
  String get upcomingThisMonth;

  /// No description provided for @vsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'{percent}% vs last month'**
  String vsLastMonth(String percent);

  /// No description provided for @whoLabel.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get whoLabel;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @txIncome.
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get txIncome;

  /// No description provided for @catSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get catSalary;

  /// No description provided for @catAllowances.
  ///
  /// In en, this message translates to:
  /// **'Allowances'**
  String get catAllowances;

  /// No description provided for @catRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get catRefund;

  /// No description provided for @catGift.
  ///
  /// In en, this message translates to:
  /// **'Gift'**
  String get catGift;

  /// No description provided for @catOtherIncome.
  ///
  /// In en, this message translates to:
  /// **'Other income'**
  String get catOtherIncome;

  /// No description provided for @incomeByCategory.
  ///
  /// In en, this message translates to:
  /// **'Money in by category'**
  String get incomeByCategory;

  /// No description provided for @walletName.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s cash'**
  String walletName(String name);

  /// No description provided for @refundFor.
  ///
  /// In en, this message translates to:
  /// **'Refund for'**
  String get refundFor;

  /// No description provided for @takeCash.
  ///
  /// In en, this message translates to:
  /// **'Take cash'**
  String get takeCash;

  /// No description provided for @swapAccounts.
  ///
  /// In en, this message translates to:
  /// **'Swap accounts'**
  String get swapAccounts;

  /// No description provided for @expected.
  ///
  /// In en, this message translates to:
  /// **'Expected'**
  String get expected;

  /// No description provided for @scheduledIncomeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Salary, Family allowance'**
  String get scheduledIncomeHint;

  /// No description provided for @scheduledMoveHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Savings, Weekly cash'**
  String get scheduledMoveHint;

  /// No description provided for @paidInto.
  ///
  /// In en, this message translates to:
  /// **'Paid into'**
  String get paidInto;

  /// No description provided for @amountKindLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountKindLabel;

  /// No description provided for @amountFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get amountFixed;

  /// No description provided for @amountVaries.
  ///
  /// In en, this message translates to:
  /// **'Varies'**
  String get amountVaries;

  /// No description provided for @amountFixedHelp.
  ///
  /// In en, this message translates to:
  /// **'Recorded automatically on the due date, next time the app opens.'**
  String get amountFixedHelp;

  /// No description provided for @amountVariesHelp.
  ///
  /// In en, this message translates to:
  /// **'On the due date it waits in the timeline so you can enter the real amount.'**
  String get amountVariesHelp;

  /// No description provided for @catFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get catFuel;

  /// No description provided for @catVehicle.
  ///
  /// In en, this message translates to:
  /// **'Car & repairs'**
  String get catVehicle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
