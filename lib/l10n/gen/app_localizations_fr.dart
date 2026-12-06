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
  String get txTransfer => 'Mouvement';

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

  @override
  String get accountKindBank => 'Banque';

  @override
  String get accountKindCash => 'Espèces';

  @override
  String get accountKindSavings => 'Épargne';

  @override
  String get accountLabel => 'Compte';

  @override
  String get accountNameHint => 'ex. Compte joint, Mon portefeuille';

  @override
  String get accountNameLabel => 'Nom du compte';

  @override
  String activeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actifs',
      one: '1 actif',
      zero: 'Aucun pour le moment',
    );
    return '$_temp0';
  }

  @override
  String get actualBalance => 'Solde réel';

  @override
  String get addAccount => 'Ajouter un compte';

  @override
  String get addEntry => 'Ajouter';

  @override
  String get addFirstEntry => 'Ajouter la première';

  @override
  String get addNeedHint => 'Ajouter un article, ex. « 2 lait »';

  @override
  String get addScheduled => 'Nouvelle entrée programmée';

  @override
  String get adjustBalance => 'Ajuster le solde';

  @override
  String get adjustBalanceHelp =>
      'Indiquez ce que le compte contient vraiment. La différence est enregistrée comme ajustement.';

  @override
  String get adjustShort => 'Ajuster';

  @override
  String get amountHistory => 'Historique du montant';

  @override
  String get amountLabel => 'Montant';

  @override
  String get archive => 'Archiver';

  @override
  String archivedAccounts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comptes archivés',
      one: '1 compte archivé',
    );
    return '$_temp0';
  }

  @override
  String get balanceChanges => 'Évolution des soldes';

  @override
  String get belongsTo => 'Appartient à';

  @override
  String boughtItem(String name) {
    return 'Acheté : $name';
  }

  @override
  String get byAccount => 'Dépenses par compte';

  @override
  String get byCategory => 'Par catégorie';

  @override
  String get byParent => 'Par parent';

  @override
  String get cancel => 'Annuler';

  @override
  String get cashVsCard => 'Espèces ou carte';

  @override
  String get catEatingOut => 'Restaurants';

  @override
  String get catGroceries => 'Courses';

  @override
  String get catHealth => 'Santé';

  @override
  String get catHousing => 'Logement';

  @override
  String get catKids => 'Enfants';

  @override
  String get catLeisure => 'Loisirs';

  @override
  String get catOther => 'Autre';

  @override
  String get catSubscriptions => 'Abonnements';

  @override
  String get catTransport => 'Transport';

  @override
  String get catUtilities => 'Factures';

  @override
  String get categoryLabel => 'Catégorie';

  @override
  String get changeAmount => 'Modifier le montant';

  @override
  String get changeAmountHelp =>
      'Les paiements avant cette date gardent leur ancien montant.';

  @override
  String get clear => 'Effacer';

  @override
  String get comingUp => 'À venir';

  @override
  String comparedToLastMonth(String diff, String before) {
    return '$diff par rapport au mois dernier ($before)';
  }

  @override
  String get confirm => 'Confirmer';

  @override
  String get currentBalance => 'Solde actuel';

  @override
  String get currentBalanceHelp => 'Ce que le compte contient aujourd\'hui';

  @override
  String get dateLabel => 'Date';

  @override
  String get delete => 'Supprimer';

  @override
  String get deleteScheduledBody =>
      'La planification est supprimée. Les paiements déjà enregistrés restent dans le fil.';

  @override
  String get deleteScheduledTitle => 'Supprimer ce paiement planifié ?';

  @override
  String get deleteTxnBody => 'Le solde du compte sera mis à jour.';

  @override
  String get deleteTxnTitle => 'Supprimer cette opération ?';

  @override
  String get edit => 'Modifier';

  @override
  String get editAccount => 'Modifier le compte';

  @override
  String get editScheduled => 'Paiement planifié';

  @override
  String get effectiveFrom => 'À partir du';

  @override
  String get endDate => 'Date de fin';

  @override
  String get estimatedPrice => 'Prix estimé (unité)';

  @override
  String estimatedTotal(String amount) {
    return 'Environ $amount au total';
  }

  @override
  String get filterAccount => 'Compte';

  @override
  String get filterMonth => 'Mois';

  @override
  String get filterParent => 'Parent';

  @override
  String get filterType => 'Type';

  @override
  String freqEveryNMonths(int count) {
    return 'Tous les $count mois';
  }

  @override
  String freqEveryNWeeks(int count) {
    return 'Toutes les $count semaines';
  }

  @override
  String get freqMonthly => 'Mensuel';

  @override
  String get freqQuarterly => 'Trimestriel';

  @override
  String get freqWeekly => 'Hebdomadaire';

  @override
  String get freqYearly => 'Annuel';

  @override
  String get frequencyLabel => 'Fréquence';

  @override
  String get fromAccount => 'Depuis';

  @override
  String fromDate(String date) {
    return 'à partir du $date';
  }

  @override
  String get history => 'Historique';

  @override
  String get intoAccount => 'Vers';

  @override
  String get manualShort => 'à confirmer';

  @override
  String get methodBankTransfer => 'Virement';

  @override
  String get methodCard => 'Carte';

  @override
  String get methodCash => 'Espèces';

  @override
  String get methodLabel => 'Payé par';

  @override
  String get needsConnection =>
      'Une connexion internet est nécessaire. Réessayez dans un instant.';

  @override
  String get needsEmpty =>
      'Rien à acheter. Ajoutez ce dont la maison a besoin ci-dessus.';

  @override
  String get net => 'Solde';

  @override
  String get newAmount => 'Nouveau montant';

  @override
  String get next30Days => '30 prochains jours';

  @override
  String nextOn(String date) {
    return 'prochain : $date';
  }

  @override
  String nextPayment(String name, String amount, String when) {
    return 'Prochain : $name $amount, $when';
  }

  @override
  String get noAccountsHint =>
      'Ajoutez vos comptes (banque, portefeuille, compte joint) pour commencer.';

  @override
  String get noAccountsYet => 'Aucun compte pour le moment';

  @override
  String get noDataThisMonth => 'Rien d\'enregistré ce mois-ci.';

  @override
  String get noEndDate => 'Aucune';

  @override
  String get noMatches => 'Aucune opération ne correspond à ces filtres.';

  @override
  String get noScheduledHint =>
      'Loyer, internet, assurance… Ajoutez-les une fois, ils seront enregistrés pour vous.';

  @override
  String get noteHint => 'Note (facultatif)';

  @override
  String get nothingYet => 'Rien pour le moment';

  @override
  String get now => 'Maintenant';

  @override
  String get occasional => 'Ponctuel';

  @override
  String get optional => 'Facultatif';

  @override
  String get paidFrom => 'Payé depuis';

  @override
  String get parentLabel => 'Parent';

  @override
  String parentSpent(String name) {
    return '$name a dépensé';
  }

  @override
  String parentTook(String name) {
    return '$name a retiré';
  }

  @override
  String get pastPayments => 'Paiements passés';

  @override
  String get pause => 'Mettre en pause';

  @override
  String purchasedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count achetés',
      one: '1 acheté',
    );
    return '$_temp0';
  }

  @override
  String get quantity => 'Quantité';

  @override
  String get recordExpense => 'Enregistrer la dépense';

  @override
  String get recordedFromSchedule => 'Enregistré depuis un paiement planifié';

  @override
  String get responsible => 'Responsable';

  @override
  String get resume => 'Reprendre';

  @override
  String get sameAsLastMonth => 'Comme le mois dernier';

  @override
  String get savedEntry => 'Enregistré';

  @override
  String get scheduled => 'Planifié';

  @override
  String get scheduledNameHint => 'ex. Loyer, Internet';

  @override
  String get scheduledNameLabel => 'Nom';

  @override
  String get scheduledPayments => 'Programmés';

  @override
  String get scheduledVsOccasional => 'Planifié ou ponctuel';

  @override
  String get sharedAccount => 'Commun';

  @override
  String get skip => 'Ignorer';

  @override
  String get spendingTrend => 'Dépenses sur 6 mois';

  @override
  String spentAmount(String amount) {
    return '$amount dépensés';
  }

  @override
  String get startDate => 'Date de début';

  @override
  String get statusActive => 'Actif';

  @override
  String get statusCancelled => 'Arrêté';

  @override
  String get statusEnded => 'Terminé';

  @override
  String get statusPaused => 'En pause';

  @override
  String get stop => 'Arrêter';

  @override
  String get stopScheduledBody =>
      'Plus aucun paiement ne sera enregistré. Les paiements passés restent dans le fil.';

  @override
  String get stopScheduledTitle => 'Arrêter ce paiement ?';

  @override
  String get stoppedSection => 'Arrêtés ou terminés';

  @override
  String get timelineEmpty =>
      'Votre fil commun est vide. Touchez + pour noter une dépense en quelques gestes.';

  @override
  String get toAccountLabel => 'Vers';

  @override
  String get toConfirm => 'À confirmer';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get tomorrow => 'Demain';

  @override
  String get totalBalance => 'Total des comptes';

  @override
  String get totalIncoming => 'Entrées';

  @override
  String get totalSpent => 'Dépensé ce mois-ci';

  @override
  String get totalTaken => 'Retiré';

  @override
  String get txAdjustment => 'Ajustement';

  @override
  String get typeLabel => 'Type';

  @override
  String get unarchive => 'Restaurer';

  @override
  String get uncategorized => 'Sans catégorie';

  @override
  String get undo => 'Annuler';

  @override
  String get unspecified => 'Non précisé';

  @override
  String get upcomingThisMonth => 'Reste à payer ce mois-ci';

  @override
  String vsLastMonth(String percent) {
    return '$percent % vs mois dernier';
  }

  @override
  String get whoLabel => 'Qui';

  @override
  String get yesterday => 'Hier';

  @override
  String get txIncome => 'Rentrée';

  @override
  String get catSalary => 'Salaire';

  @override
  String get catAllowances => 'Allocations';

  @override
  String get catRefund => 'Remboursement';

  @override
  String get catGift => 'Cadeau';

  @override
  String get catOtherIncome => 'Autre rentrée';

  @override
  String get incomeByCategory => 'Rentrées par catégorie';

  @override
  String walletName(String name) {
    return 'Espèces de $name';
  }

  @override
  String get refundFor => 'Remboursement de';

  @override
  String get takeCash => 'Retirer des espèces';

  @override
  String get swapAccounts => 'Inverser les comptes';

  @override
  String get expected => 'Prévu';

  @override
  String get scheduledIncomeHint => 'ex. Salaire, Allocations familiales';

  @override
  String get scheduledMoveHint => 'ex. Épargne, Espèces de la semaine';

  @override
  String get paidInto => 'Versé sur';

  @override
  String get amountKindLabel => 'Montant';

  @override
  String get amountFixed => 'Fixe';

  @override
  String get amountVaries => 'Variable';

  @override
  String get amountFixedHelp =>
      'Enregistré automatiquement à l\'échéance, à la prochaine ouverture de l\'app.';

  @override
  String get amountVariesHelp =>
      'À l\'échéance, il attend dans le fil pour que vous saisissiez le montant réel.';

  @override
  String get catFuel => 'Carburant';

  @override
  String get catVehicle => 'Voiture & réparations';
}
