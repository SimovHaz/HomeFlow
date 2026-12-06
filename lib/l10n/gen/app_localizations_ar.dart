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
  String get createHouseholdTitle => 'مرحبًا';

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

  @override
  String get continueWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get switchProfile => 'تبديل الوالد';

  @override
  String enterPinFor(String name) {
    return 'أدخل رمز $name';
  }

  @override
  String pinLocked(int seconds) {
    return 'محاولات كثيرة. انتظر $seconds ث.';
  }

  @override
  String get pinWrong => 'رمز خاطئ';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get editProfile => 'تعديل الملف';

  @override
  String get save => 'حفظ';

  @override
  String get choosePin => 'اختر رمزًا';

  @override
  String get confirmPin => 'أكّد الرمز';

  @override
  String get pinMismatch => 'الرمزان غير متطابقين';

  @override
  String get nameLabel => 'الاسم';

  @override
  String get avatarLabel => 'الصورة الرمزية';

  @override
  String get colorLabel => 'اللون';

  @override
  String get pinLabel => 'رمز PIN';

  @override
  String get pinExplainer => 'يُطلب عند التبديل إلى ملفك من هاتف آخر.';

  @override
  String setPinDigits(int count) {
    return 'تعيين رمز من $count أرقام';
  }

  @override
  String get changePin => 'تغيير الرمز';

  @override
  String get removePin => 'إزالة الرمز';

  @override
  String get settings => 'الإعدادات';

  @override
  String get parents => 'الوالدان';

  @override
  String get pinIsSet => 'الرمز مفعّل';

  @override
  String get inviteParent => 'دعوة الوالد الآخر';

  @override
  String get inviteInstructions =>
      'على هاتفه: سجّل الدخول، اختر «انضمام» وأدخل هذا الرمز.';

  @override
  String inviteExpires(String date) {
    return 'صالح حتى $date';
  }

  @override
  String get copy => 'نسخ';

  @override
  String get done => 'تم';

  @override
  String get inviteNotFound => 'هذا الرمز غير موجود';

  @override
  String get inviteExpired => 'انتهت صلاحية هذا الرمز';

  @override
  String get createHousehold => 'إنشاء';

  @override
  String get joinHousehold => 'انضمام';

  @override
  String get inviteCodeLabel => 'رمز الدعوة';

  @override
  String get inviteCodeInvalid => 'أدخل الرمز المكوّن من 6 أحرف';

  @override
  String get joinAction => 'الانضمام إلى الأسرة';
}
