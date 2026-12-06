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
  String get txExpense => 'صرف';

  @override
  String get txTransfer => 'نقل';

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

  @override
  String get accountKindBank => 'بنك';

  @override
  String get accountKindCash => 'نقدًا';

  @override
  String get accountKindSavings => 'ادخار';

  @override
  String get accountLabel => 'الحساب';

  @override
  String get accountNameHint => 'مثال: الحساب المشترك، محفظتي';

  @override
  String get accountNameLabel => 'اسم الحساب';

  @override
  String activeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نشطة',
      one: 'واحد نشط',
      zero: 'لا شيء بعد',
    );
    return '$_temp0';
  }

  @override
  String get actualBalance => 'الرصيد الفعلي';

  @override
  String get addAccount => 'إضافة حساب';

  @override
  String get addEntry => 'إضافة';

  @override
  String get addFirstEntry => 'أضف أول عملية';

  @override
  String get addNeedHint => 'أضف عنصرًا، مثال: «2 حليب»';

  @override
  String get addScheduled => 'إدخال مجدول جديد';

  @override
  String get adjustBalance => 'تعديل الرصيد';

  @override
  String get adjustBalanceHelp =>
      'أدخل المبلغ الموجود فعلًا في الحساب. يُسجَّل الفرق كتعديل.';

  @override
  String get adjustShort => 'تعديل';

  @override
  String get amountHistory => 'سجل المبلغ';

  @override
  String get amountLabel => 'المبلغ';

  @override
  String get archive => 'أرشفة';

  @override
  String archivedAccounts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حسابات مؤرشفة',
      one: 'حساب مؤرشف واحد',
    );
    return '$_temp0';
  }

  @override
  String get balanceChanges => 'تغيّر الأرصدة';

  @override
  String get belongsTo => 'يخص';

  @override
  String boughtItem(String name) {
    return 'تم شراء: $name';
  }

  @override
  String get byAccount => 'المصاريف حسب الحساب';

  @override
  String get byCategory => 'حسب الفئة';

  @override
  String get byParent => 'حسب الوالد';

  @override
  String get cancel => 'إلغاء';

  @override
  String get cashVsCard => 'نقدًا أم بطاقة';

  @override
  String get catEatingOut => 'مطاعم';

  @override
  String get catGroceries => 'بقالة';

  @override
  String get catHealth => 'صحة';

  @override
  String get catHousing => 'سكن';

  @override
  String get catKids => 'أطفال';

  @override
  String get catLeisure => 'ترفيه';

  @override
  String get catOther => 'أخرى';

  @override
  String get catSubscriptions => 'اشتراكات';

  @override
  String get catTransport => 'مواصلات';

  @override
  String get catUtilities => 'فواتير';

  @override
  String get categoryLabel => 'الفئة';

  @override
  String get changeAmount => 'تغيير المبلغ';

  @override
  String get changeAmountHelp =>
      'الدفعات قبل هذا التاريخ تحتفظ بمبلغها القديم.';

  @override
  String get clear => 'مسح';

  @override
  String get comingUp => 'قادم';

  @override
  String comparedToLastMonth(String diff, String before) {
    return '$diff مقارنة بالشهر الماضي ($before)';
  }

  @override
  String get confirm => 'تأكيد';

  @override
  String get currentBalance => 'الرصيد الحالي';

  @override
  String get currentBalanceHelp => 'المبلغ الموجود في الحساب اليوم';

  @override
  String get dateLabel => 'التاريخ';

  @override
  String get delete => 'حذف';

  @override
  String get deleteScheduledBody =>
      'تُحذف الجدولة. تبقى الدفعات المسجلة في السجل الزمني.';

  @override
  String get deleteScheduledTitle => 'حذف هذه الدفعة المجدولة؟';

  @override
  String get deleteTxnBody => 'سيتم تحديث رصيد الحساب.';

  @override
  String get deleteTxnTitle => 'حذف هذه العملية؟';

  @override
  String get edit => 'تعديل';

  @override
  String get editAccount => 'تعديل الحساب';

  @override
  String get editScheduled => 'دفعة مجدولة';

  @override
  String get effectiveFrom => 'ابتداءً من';

  @override
  String get endDate => 'تاريخ الانتهاء';

  @override
  String get estimatedPrice => 'السعر التقديري (للوحدة)';

  @override
  String estimatedTotal(String amount) {
    return 'حوالي $amount إجمالًا';
  }

  @override
  String get filterAccount => 'الحساب';

  @override
  String get filterMonth => 'الشهر';

  @override
  String get filterParent => 'الوالد';

  @override
  String get filterType => 'النوع';

  @override
  String freqEveryNMonths(int count) {
    return 'كل $count أشهر';
  }

  @override
  String freqEveryNWeeks(int count) {
    return 'كل $count أسابيع';
  }

  @override
  String get freqMonthly => 'شهري';

  @override
  String get freqQuarterly => 'كل ثلاثة أشهر';

  @override
  String get freqWeekly => 'أسبوعي';

  @override
  String get freqYearly => 'سنوي';

  @override
  String get frequencyLabel => 'التكرار';

  @override
  String get fromAccount => 'من';

  @override
  String fromDate(String date) {
    return 'من $date';
  }

  @override
  String get history => 'السجل';

  @override
  String get intoAccount => 'إلى';

  @override
  String get manualShort => 'بحاجة لتأكيد';

  @override
  String get methodBankTransfer => 'تحويل';

  @override
  String get methodCard => 'بطاقة';

  @override
  String get methodCash => 'نقدًا';

  @override
  String get methodLabel => 'طريقة الدفع';

  @override
  String get needsConnection =>
      'يتطلب هذا اتصالًا بالإنترنت. حاول مرة أخرى بعد قليل.';

  @override
  String get needsEmpty => 'لا شيء للشراء. أضف ما يحتاجه البيت في الأعلى.';

  @override
  String get net => 'الصافي';

  @override
  String get newAmount => 'المبلغ الجديد';

  @override
  String get next30Days => 'الأيام الثلاثون القادمة';

  @override
  String nextOn(String date) {
    return 'التالي: $date';
  }

  @override
  String nextPayment(String name, String amount, String when) {
    return 'التالي: $name $amount، $when';
  }

  @override
  String get noAccountsHint =>
      'أضف حساباتك (بنك، محفظة نقدية، حساب مشترك) للبدء.';

  @override
  String get noAccountsYet => 'لا توجد حسابات بعد';

  @override
  String get noDataThisMonth => 'لا شيء مسجل هذا الشهر.';

  @override
  String get noEndDate => 'بلا';

  @override
  String get noMatches => 'لا توجد عمليات تطابق هذه الفلاتر.';

  @override
  String get noScheduledHint =>
      'الإيجار، الإنترنت، التأمين… أضفها مرة واحدة وستُسجَّل تلقائيًا.';

  @override
  String get noteHint => 'ملاحظة (اختياري)';

  @override
  String get nothingYet => 'لا شيء بعد';

  @override
  String get now => 'الآن';

  @override
  String get occasional => 'عرضي';

  @override
  String get optional => 'اختياري';

  @override
  String get paidFrom => 'يُدفع من';

  @override
  String get parentLabel => 'الوالد';

  @override
  String parentSpent(String name) {
    return 'أنفق $name';
  }

  @override
  String parentTook(String name) {
    return 'سحب $name';
  }

  @override
  String get pastPayments => 'الدفعات السابقة';

  @override
  String get pause => 'إيقاف مؤقت';

  @override
  String purchasedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم شراء $count',
      one: 'تم شراء عنصر واحد',
    );
    return '$_temp0';
  }

  @override
  String get quantity => 'الكمية';

  @override
  String get recordExpense => 'تسجيل المصروف';

  @override
  String get recordedFromSchedule => 'مسجلة من دفعة مجدولة';

  @override
  String get responsible => 'المسؤول';

  @override
  String get resume => 'استئناف';

  @override
  String get sameAsLastMonth => 'مثل الشهر الماضي';

  @override
  String get savedEntry => 'تم الحفظ';

  @override
  String get scheduled => 'مجدول';

  @override
  String get scheduledNameHint => 'مثال: الإيجار، الإنترنت';

  @override
  String get scheduledNameLabel => 'الاسم';

  @override
  String get scheduledPayments => 'المجدولة';

  @override
  String get scheduledVsOccasional => 'مجدول أم عرضي';

  @override
  String get sharedAccount => 'مشترك';

  @override
  String get skip => 'تخطي';

  @override
  String get spendingTrend => 'المصاريف خلال 6 أشهر';

  @override
  String spentAmount(String amount) {
    return 'أُنفق $amount';
  }

  @override
  String get startDate => 'تاريخ البدء';

  @override
  String get statusActive => 'نشط';

  @override
  String get statusCancelled => 'متوقف';

  @override
  String get statusEnded => 'منتهٍ';

  @override
  String get statusPaused => 'متوقف مؤقتًا';

  @override
  String get stop => 'إيقاف';

  @override
  String get stopScheduledBody =>
      'لن تُسجَّل دفعات أخرى. تبقى الدفعات السابقة في السجل الزمني.';

  @override
  String get stopScheduledTitle => 'إيقاف هذه الدفعة؟';

  @override
  String get stoppedSection => 'متوقفة أو منتهية';

  @override
  String get timelineEmpty =>
      'سجلكما المشترك فارغ. اضغط + لتسجيل مصروف بلمسات قليلة.';

  @override
  String get toAccountLabel => 'إلى';

  @override
  String get toConfirm => 'بحاجة لتأكيد';

  @override
  String get today => 'اليوم';

  @override
  String get tomorrow => 'غدًا';

  @override
  String get totalBalance => 'إجمالي الحسابات';

  @override
  String get totalIncoming => 'الوارد';

  @override
  String get totalSpent => 'المصروف هذا الشهر';

  @override
  String get totalTaken => 'المسحوب';

  @override
  String get txAdjustment => 'تعديل';

  @override
  String get typeLabel => 'النوع';

  @override
  String get unarchive => 'استعادة';

  @override
  String get uncategorized => 'بدون فئة';

  @override
  String get undo => 'تراجع';

  @override
  String get unspecified => 'غير محدد';

  @override
  String get upcomingThisMonth => 'المتبقي للدفع هذا الشهر';

  @override
  String vsLastMonth(String percent) {
    return '$percent% مقارنة بالشهر الماضي';
  }

  @override
  String get whoLabel => 'من';

  @override
  String get yesterday => 'أمس';

  @override
  String get txIncome => 'دخل';

  @override
  String get catSalary => 'راتب';

  @override
  String get catAllowances => 'منح';

  @override
  String get catRefund => 'استرداد';

  @override
  String get catGift => 'هدية';

  @override
  String get catOtherIncome => 'دخل آخر';

  @override
  String get incomeByCategory => 'الدخل حسب الفئة';

  @override
  String walletName(String name) {
    return 'نقود $name';
  }

  @override
  String get refundFor => 'استرداد عن';

  @override
  String get takeCash => 'سحب نقود';

  @override
  String get swapAccounts => 'تبديل الحسابين';

  @override
  String get expected => 'متوقع';

  @override
  String get scheduledIncomeHint => 'مثال: الراتب، المنح العائلية';

  @override
  String get scheduledMoveHint => 'مثال: الادخار، نقود الأسبوع';

  @override
  String get paidInto => 'يُودع في';

  @override
  String get amountKindLabel => 'المبلغ';

  @override
  String get amountFixed => 'ثابت';

  @override
  String get amountVaries => 'متغير';

  @override
  String get amountFixedHelp => 'يُسجَّل تلقائيًا في موعده عند فتح التطبيق.';

  @override
  String get amountVariesHelp =>
      'في موعده ينتظر في السجل لتُدخل المبلغ الفعلي.';

  @override
  String get catFuel => 'وقود';

  @override
  String get catVehicle => 'السيارة والإصلاحات';
}
