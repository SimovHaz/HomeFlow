// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'HomeFlow';

  @override
  String get tagline => 'دفتر مصاريف عائلتك.';

  @override
  String get continueAction => 'متابعة';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get navTimeline => 'السجل';

  @override
  String get navAccounts => 'الحسابات';

  @override
  String get navAdd => 'إضافة';

  @override
  String get navNeeds => 'المشتريات';

  @override
  String get navReports => 'التقارير';

  @override
  String get createHouseholdTitle => 'أنشئ أسرتك';

  @override
  String get householdNameLabel => 'اسم الأسرة';

  @override
  String get yourNameLabel => 'اسمك';

  @override
  String get createAction => 'إنشاء';

  @override
  String get requiredField => 'مطلوب';

  @override
  String get comingSoon => 'قريبًا';

  @override
  String get txExpense => 'مصروف';

  @override
  String get txWithdrawal => 'مبلغ مسحوب';

  @override
  String get txDeposit => 'مبلغ مضاف';

  @override
  String get txTransfer => 'تحويل';

  @override
  String somethingWentWrong(Object error) {
    return 'حدث خطأ: $error';
  }
}
