// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'EasyTask';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonConfirm => 'تأكيد';

  @override
  String get commonSave => 'حفظ';

  @override
  String get commonRetry => 'إعادة المحاولة';

  @override
  String get commonLoading => 'جارٍ التحميل…';

  @override
  String get commonError => 'حدث خطأ ما';

  @override
  String get loginTitle => 'أهلاً بعودتك';

  @override
  String get loginSubtitle => 'سجّل الدخول إلى مساحة عملك';

  @override
  String get loginEmail => 'البريد الإلكتروني';

  @override
  String get loginPassword => 'كلمة المرور';

  @override
  String get loginButton => 'تسجيل الدخول';

  @override
  String get loginFailed => 'فشل تسجيل الدخول';

  @override
  String get loginForgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get forgotTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get forgotSubtitle => 'أدخل بريد حسابك وسنرسل لك رمزاً.';

  @override
  String get forgotEmailHint => 'البريد الإلكتروني';

  @override
  String get forgotSendCode => 'إرسال الرمز';

  @override
  String get forgotNoAccount => 'لا يوجد حساب لهذا البريد الإلكتروني';

  @override
  String get forgotEnterEmail => 'أدخل بريدك الإلكتروني';

  @override
  String get forgotInvalidEmail => 'أدخل بريداً إلكترونياً صحيحاً';

  @override
  String get forgotSendFailed => 'تعذر إرسال الرمز';

  @override
  String get codeTitle => 'أدخل الرمز';

  @override
  String codeSentToEmail(String email) {
    return 'أرسلنا رمزاً إلى $email.';
  }

  @override
  String get codeSentGeneric => 'أرسلنا رمزاً إلى بريدك الإلكتروني.';

  @override
  String get codeHint => '000000';

  @override
  String get codeContinue => 'متابعة';

  @override
  String get codeInvalid => 'الرمز غير صحيح أو منتهي الصلاحية';

  @override
  String get codeEnterDigits => 'أدخل الرمز المكوَّن من 6 أرقام من البريد';

  @override
  String get codeSixDigits => 'الرمز مكوَّن من 6 أرقام';

  @override
  String get codeVerifyFailed => 'تعذر التحقق من الرمز';

  @override
  String get codeResend => 'لم يصلك؟ أرسل رمزاً جديداً';

  @override
  String get codeResent => 'رمز جديد في الطريق إليك.';

  @override
  String get codeResendFailed => 'تعذر إعادة إرسال الرمز';

  @override
  String get newPasswordTitle => 'كلمة مرور جديدة';

  @override
  String get newPasswordSubtitle =>
      'تم التحقق من الرمز — اختر كلمة مرورك الجديدة.';

  @override
  String get newPasswordHint => 'كلمة المرور الجديدة';

  @override
  String get newPasswordConfirmHint => 'تأكيد كلمة المرور الجديدة';

  @override
  String get newPasswordButton => 'تعيين كلمة المرور';

  @override
  String get newPasswordEnter => 'أدخل كلمة مرور جديدة';

  @override
  String get newPasswordMinLength => 'كلمة المرور 8 أحرف على الأقل';

  @override
  String get newPasswordMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get newPasswordDone => 'تم التعيين. سجّل الدخول بكلمة مرورك الجديدة.';

  @override
  String get newPasswordFailed => 'تعذر تعيين كلمة المرور';

  @override
  String get forceTitle => 'اختر كلمة مرور خاصة بك';

  @override
  String forceSubtitle(String email) {
    return 'كلمة مرورك وضعها المسؤول. سنرسل رمزاً إلى $email — أدخله واختر كلمة مرورك.';
  }

  @override
  String get forceEmailMeCode => 'أرسل لي رمزاً';

  @override
  String get forceLogout => 'تسجيل الخروج';

  @override
  String get splashUnreachable => 'تعذر الوصول إلى الخادم';

  @override
  String get splashRetry => 'إعادة المحاولة';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navProjects => 'المشاريع';

  @override
  String get navTasks => 'المهام';

  @override
  String get navNotifications => 'الإشعارات';

  @override
  String get navProfile => 'الملف الشخصي';

  @override
  String get profileTitle => 'الملف الشخصي';

  @override
  String get profileChangePassword => 'تغيير كلمة المرور';

  @override
  String get profileChangePasswordHint => 'سنرسل رمزاً إلى بريدك الإلكتروني';

  @override
  String profileCodeSent(String email) {
    return 'تم إرسال الرمز إلى $email';
  }

  @override
  String get profileCodeSendFailed => 'تعذر إرسال الرمز';

  @override
  String get profileLanguage => 'اللغة';

  @override
  String get profileLogout => 'تسجيل الخروج';

  @override
  String get profileLogoutConfirmTitle => 'تسجيل الخروج؟';

  @override
  String get profileLogoutConfirmBody => 'ستحتاج إلى تسجيل الدخول من جديد.';

  @override
  String get profileOrganization => 'المنظمة';

  @override
  String get profileRole => 'الدور';

  @override
  String get loginEmailHint => 'you@company.com';

  @override
  String get loginPasswordHint => 'كلمة مرورك';

  @override
  String get loginEnterEmail => 'الرجاء إدخال بريدك الإلكتروني';

  @override
  String get loginEnterPassword => 'الرجاء إدخال كلمة المرور';

  @override
  String get commonInvalidEmail => 'أدخل بريداً إلكترونياً صحيحاً';

  @override
  String get profileEmail => 'البريد الإلكتروني';

  @override
  String get profileLogoutFailed => 'فشل تسجيل الخروج';

  @override
  String get profileLanguageEnglish => 'English';

  @override
  String get profileLanguageArabic => 'العربية';

  @override
  String get commonDone => 'تم';

  @override
  String get commonOk => 'حسناً';

  @override
  String get commonUnexpectedError => 'خطأ غير متوقع';

  @override
  String get splashCheckConnection => 'تحقق من اتصالك وحاول مجدداً.';

  @override
  String get statusToDo => 'للتنفيذ';

  @override
  String get statusInProgress => 'قيد التنفيذ';

  @override
  String get statusInReview => 'قيد المراجعة';

  @override
  String get statusApproved => 'معتمدة';

  @override
  String get statusReopened => 'أُعيد فتحها';

  @override
  String get statusCancelled => 'ملغاة';

  @override
  String get priorityLow => 'منخفضة';

  @override
  String get priorityMedium => 'متوسطة';

  @override
  String get priorityHigh => 'عالية';

  @override
  String get priorityCritical => 'حرجة';

  @override
  String get roleOrganizationAdmin => 'مسؤول المنظمة';

  @override
  String get roleManager => 'مدير';

  @override
  String get roleEmployee => 'موظف';

  @override
  String get projectStatusPlanned => 'مخطط';

  @override
  String get projectStatusActive => 'نشط';

  @override
  String get projectStatusCompleted => 'مكتمل';

  @override
  String get projectStatusCancelled => 'ملغي';

  @override
  String get eventTaskCreated => 'إنشاء مهمة';

  @override
  String get eventTaskUpdated => 'تحديث مهمة';

  @override
  String get eventStatusChanged => 'تغيير الحالة';

  @override
  String get eventAssigneeAdded => 'إضافة مكلَّف';

  @override
  String get eventAssigneeRemoved => 'إزالة مكلَّف';

  @override
  String get eventCommentAdded => 'إضافة تعليق';

  @override
  String get eventAttachmentAdded => 'إضافة مرفق';

  @override
  String get eventAttachmentDeleted => 'حذف مرفق';

  @override
  String get eventTimeEntryLogged => 'تسجيل وقت';

  @override
  String get eventTaskApproved => 'اعتماد المهمة';

  @override
  String get homeGreetingMorning => 'صباح الخير،';

  @override
  String get homeGreetingAfternoon => 'مساء الخير،';

  @override
  String get homeGreetingEvening => 'مساء الخير،';

  @override
  String get homeQuickLinks => 'روابط سريعة';

  @override
  String get homeUpcomingTasks => 'المهام القادمة';

  @override
  String get homeNoTasks => 'لا توجد مهام مسندة إليك بعد.';

  @override
  String get homeStatAssigned => 'المسندة';

  @override
  String get homeStatOverdue => 'المتأخرة';

  @override
  String get homeStatUnread => 'غير المقروءة';

  @override
  String get homeStatManaged => 'تحت إدارتك';

  @override
  String get homeStatToReview => 'بانتظار المراجعة';

  @override
  String get homeStatTeamOverdue => 'متأخرات الفريق';

  @override
  String get homeStatMyTeam => 'فريقي';

  @override
  String get homeLinkCalendar => 'التقويم';

  @override
  String get homeLinkAlerts => 'التنبيهات';

  @override
  String get commonAll => 'الكل';

  @override
  String get commonAdd => 'إضافة';

  @override
  String get commonRemove => 'إزالة';

  @override
  String get commonSort => 'فرز';

  @override
  String get commonName => 'الاسم';

  @override
  String get commonDescription => 'الوصف';

  @override
  String get commonStatus => 'الحالة';

  @override
  String get commonStartDate => 'تاريخ البدء';

  @override
  String get commonDueDate => 'تاريخ الاستحقاق';

  @override
  String get commonSaveChanges => 'حفظ التغييرات';

  @override
  String get sortDueDateAsc => 'تاريخ الاستحقاق ↑';

  @override
  String get sortDueDateDesc => 'تاريخ الاستحقاق ↓';

  @override
  String get sortNameAZ => 'الاسم أ–ي';

  @override
  String get sortNewest => 'الأحدث أولاً';

  @override
  String get projectsSearchHint => 'ابحث في المشاريع…';

  @override
  String get projectsEmpty => 'لا توجد مشاريع.';

  @override
  String projectsDue(String date) {
    return 'الاستحقاق $date';
  }

  @override
  String projectsMembersCount(int count) {
    return '$count من الأعضاء';
  }

  @override
  String get projDetailTitle => 'المشروع';

  @override
  String get projDetailEditTooltip => 'تعديل المشروع';

  @override
  String get projDetailAddMember => 'إضافة عضو';

  @override
  String projDetailMemberAdded(String name) {
    return 'تمت إضافة $name إلى المشروع.';
  }

  @override
  String get projDetailRemoveMember => 'إزالة عضو';

  @override
  String projDetailRemoveConfirm(String name) {
    return 'إزالة $name من هذا المشروع؟';
  }

  @override
  String get projDetailStart => 'البدء';

  @override
  String get projDetailDue => 'الاستحقاق';

  @override
  String get projDetailTasksByStatus => 'المهام حسب الحالة';

  @override
  String projDetailMembers(int count) {
    return 'الأعضاء ($count)';
  }

  @override
  String get projDetailNoMembers => 'لا يوجد أعضاء بعد.';

  @override
  String get viewList => 'قائمة';

  @override
  String get viewKanban => 'كانبان';

  @override
  String get viewCalendar => 'التقويم';

  @override
  String get editProjTitleEdit => 'تعديل المشروع';

  @override
  String get editProjTitleNew => 'مشروع جديد';

  @override
  String get editProjCheckDates => 'تحقق من التواريخ';

  @override
  String get editProjDueBeforeStart =>
      'يجب أن يكون تاريخ الاستحقاق بعد تاريخ البدء';

  @override
  String get editProjUpdated => 'تم تحديث المشروع.';

  @override
  String get editProjCreated => 'تم إنشاء المشروع.';

  @override
  String get editProjEnterName => 'أدخل اسم المشروع';

  @override
  String get editProjNameHint => 'اسم المشروع';

  @override
  String get editProjDescHint => 'ما موضوع هذا المشروع؟';

  @override
  String get editProjCreate => 'إنشاء المشروع';

  @override
  String get teamSearchHint => 'ابحث في أعضاء الفريق…';

  @override
  String get teamEmpty => 'لا يوجد أعضاء فريق ظاهرون لك.';

  @override
  String get teamInactive => 'غير نشط';
}
