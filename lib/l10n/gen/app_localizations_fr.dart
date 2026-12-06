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
  String get createHouseholdTitle => 'Bienvenue';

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

  @override
  String get continueWithGoogle => 'Continuer avec Google';

  @override
  String get switchProfile => 'Changer de parent';

  @override
  String enterPinFor(String name) {
    return 'Code PIN de $name';
  }

  @override
  String pinLocked(int seconds) {
    return 'Trop d\'essais. Patientez $seconds s.';
  }

  @override
  String get pinWrong => 'Code incorrect';

  @override
  String get retry => 'Réessayer';

  @override
  String get editProfile => 'Modifier le profil';

  @override
  String get save => 'Enregistrer';

  @override
  String get choosePin => 'Choisissez un code';

  @override
  String get confirmPin => 'Confirmez le code';

  @override
  String get pinMismatch => 'Les codes ne correspondent pas';

  @override
  String get nameLabel => 'Prénom';

  @override
  String get avatarLabel => 'Avatar';

  @override
  String get colorLabel => 'Couleur';

  @override
  String get pinLabel => 'Code PIN';

  @override
  String get pinExplainer =>
      'Demandé quand quelqu\'un passe sur votre profil depuis un autre téléphone.';

  @override
  String setPinDigits(int count) {
    return 'Définir un code à $count chiffres';
  }

  @override
  String get changePin => 'Modifier le code';

  @override
  String get removePin => 'Supprimer le code';

  @override
  String get settings => 'Réglages';

  @override
  String get parents => 'Parents';

  @override
  String get pinIsSet => 'Code activé';

  @override
  String get inviteParent => 'Inviter l\'autre parent';

  @override
  String get inviteInstructions =>
      'Sur son téléphone : se connecter, choisir « Rejoindre » et saisir ce code.';

  @override
  String inviteExpires(String date) {
    return 'Valable jusqu\'au $date';
  }

  @override
  String get copy => 'Copier';

  @override
  String get done => 'Terminé';

  @override
  String get inviteNotFound => 'Ce code n\'existe pas';

  @override
  String get inviteExpired => 'Ce code a expiré';

  @override
  String get createHousehold => 'Créer';

  @override
  String get joinHousehold => 'Rejoindre';

  @override
  String get inviteCodeLabel => 'Code d\'invitation';

  @override
  String get inviteCodeInvalid => 'Saisissez le code à 6 caractères';

  @override
  String get joinAction => 'Rejoindre le foyer';
}
