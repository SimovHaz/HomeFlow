// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'HomeFlow';

  @override
  String get tagline => 'Le carnet de dépenses de votre foyer.';

  @override
  String get continueAction => 'Continuer';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get navTimeline => 'Journal';

  @override
  String get navAccounts => 'Comptes';

  @override
  String get navAdd => 'Ajouter';

  @override
  String get navNeeds => 'À acheter';

  @override
  String get navReports => 'Bilan';

  @override
  String get createHouseholdTitle => 'Créez votre foyer';

  @override
  String get householdNameLabel => 'Nom du foyer';

  @override
  String get yourNameLabel => 'Votre prénom';

  @override
  String get createAction => 'Créer';

  @override
  String get requiredField => 'Obligatoire';

  @override
  String get comingSoon => 'Bientôt disponible';

  @override
  String get txExpense => 'Dépense';

  @override
  String get txWithdrawal => 'Argent retiré';

  @override
  String get txDeposit => 'Argent ajouté';

  @override
  String get txTransfer => 'Virement';

  @override
  String somethingWentWrong(Object error) {
    return 'Une erreur est survenue : $error';
  }
}
