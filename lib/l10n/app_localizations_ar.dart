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
}
