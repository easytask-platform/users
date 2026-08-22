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
  String get navProfile => 'حسابي';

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
  String get profileChangePhoto => 'تغيير الصورة';

  @override
  String get profileRemovePhoto => 'إزالة الصورة';

  @override
  String get profilePhotoUpdated => 'تم تحديث الصورة الشخصية';

  @override
  String get profilePhotoRemoved => 'تمت إزالة الصورة الشخصية';

  @override
  String get profilePhotoUpdateFailed => 'فشل تحديث الصورة';

  @override
  String get profilePhotoTooLarge => 'يجب ألا يتجاوز حجم الصورة 2 ميغابايت';

  @override
  String get profileTheme => 'المظهر';

  @override
  String get profileThemeSystem => 'حسب النظام';

  @override
  String get profileThemeLight => 'فاتح';

  @override
  String get profileThemeDark => 'داكن';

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

  @override
  String get commonPriority => 'الأولوية';

  @override
  String get commonProject => 'المشروع';

  @override
  String get commonFrom => 'من';

  @override
  String get commonTo => 'إلى';

  @override
  String get commonEdit => 'تعديل';

  @override
  String get commonDelete => 'حذف';

  @override
  String get commonDeleteFailed => 'فشل الحذف';

  @override
  String get tasksNewTask => 'مهمة جديدة';

  @override
  String tasksOfUser(String name) {
    return 'مهام $name';
  }

  @override
  String get tasksFilters => 'عوامل التصفية';

  @override
  String get tasksSearchHint => 'ابحث في المهام…';

  @override
  String get tasksEmptyFiltered => 'لا توجد مهام مطابقة لعوامل التصفية.';

  @override
  String get tasksClearAll => 'مسح الكل';

  @override
  String get tasksAnyProject => 'أي مشروع';

  @override
  String get tasksTag => 'الوسم';

  @override
  String get tasksAllTags => 'كل الوسوم';

  @override
  String get tasksAssignee => 'المكلَّف';

  @override
  String get tasksFilterByAssignee => 'تصفية حسب المكلَّف';

  @override
  String get tasksAnyone => 'أي شخص';

  @override
  String get tasksSelectedUser => 'مستخدم محدد';

  @override
  String get tasksOverdueOnly => 'المتأخرة فقط';

  @override
  String get tasksApplyFilters => 'تطبيق التصفية';

  @override
  String get tasksChangeStatus => 'تغيير الحالة';

  @override
  String get tasksPermissionDenied => 'تم رفض الإذن';

  @override
  String get tasksOwnTasksOnly => 'يمكنك عرض مهامك فقط.';

  @override
  String get kanbanLoadMoreFailed => 'تعذر تحميل المزيد';

  @override
  String kanbanEmptyColumn(String status) {
    return 'لا توجد مهام $status';
  }

  @override
  String get calMonth => 'شهر';

  @override
  String get calWeek => 'أسبوع';

  @override
  String get calEmptyDate => 'لا توجد مهام في هذا التاريخ.';

  @override
  String get taskDetailTitle => 'المهمة';

  @override
  String get taskDetailEditTooltip => 'تعديل المهمة';

  @override
  String get taskTabComments => 'التعليقات';

  @override
  String get taskTabFiles => 'الملفات';

  @override
  String get taskTabTime => 'الوقت';

  @override
  String get taskTabActivity => 'النشاط';

  @override
  String taskNowStatus(String status) {
    return 'أصبحت المهمة $status.';
  }

  @override
  String get taskAlreadyChanged => 'تغيّرت المهمة بالفعل';

  @override
  String get taskStatusChangeFailed => 'فشل تغيير الحالة';

  @override
  String get taskLogged => 'المسجَّل';

  @override
  String get taskAssignees => 'المكلَّفون';

  @override
  String get taskChecklist => 'قائمة التحقق';

  @override
  String checklistProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String checklistProgressSemantics(int done, int total) {
    return 'قائمة التحقق: أُنجز $done من $total';
  }

  @override
  String get checklistAddHint => 'أضف عنصرًا إلى قائمة التحقق…';

  @override
  String get checklistEmpty => 'لا توجد عناصر في قائمة التحقق بعد.';

  @override
  String get checklistRename => 'إعادة تسمية';

  @override
  String get checklistRenameTitle => 'إعادة تسمية العنصر';

  @override
  String get checklistMoveUp => 'نقل لأعلى';

  @override
  String get checklistMoveDown => 'نقل لأسفل';

  @override
  String get checklistDeleteTitle => 'حذف عنصر قائمة التحقق؟';

  @override
  String checklistDeleteMessage(String title) {
    return 'سيُحذف \"$title\" من قائمة تحقق هذه المهمة.';
  }

  @override
  String get checklistUpdateFailed => 'فشل تحديث قائمة التحقق';

  @override
  String get taskBlockedBadge => 'معطّلة';

  @override
  String get taskBlockTooltip => 'وضع علامة معطّلة';

  @override
  String get taskUnblockTooltip => 'إزالة التعطيل';

  @override
  String get blockSheetTitle => 'تعطيل المهمة';

  @override
  String get blockSheetHint => 'ما الذي يعطّل هذه المهمة؟';

  @override
  String get blockReasonRequired => 'سبب التعطيل مطلوب.';

  @override
  String get blockConfirm => 'تعطيل';

  @override
  String get unblockTitle => 'إزالة تعطيل المهمة؟';

  @override
  String get unblockMessage =>
      'سيُمسح سبب التعطيل وتعود المهمة قابلة للعمل من جديد.';

  @override
  String get taskBlockedNow => 'تم وضع علامة معطّلة على المهمة.';

  @override
  String get taskUnblockedNow => 'تمت إزالة التعطيل عن المهمة.';

  @override
  String get taskBlockFailed => 'تعذّر تحديث حالة التعطيل';

  @override
  String get homeDailyFocus => 'مهام التركيز اليومي';

  @override
  String get focusPinTooltip => 'تثبيت في مهام التركيز اليومي';

  @override
  String get focusUnpinTooltip => 'إزالة التثبيت من مهام التركيز اليومي';

  @override
  String get focusPinFailed => 'تعذّر تحديث التثبيت';

  @override
  String get actionStartTask => 'بدء المهمة';

  @override
  String get actionResumeWork => 'استئناف العمل';

  @override
  String get actionSubmitReview => 'إرسال للمراجعة';

  @override
  String get actionApprove => 'اعتماد';

  @override
  String get actionReopen => 'إعادة فتح';

  @override
  String get actionCancelTask => 'إلغاء المهمة';

  @override
  String get statusSheetTitle => 'تغيير الحالة';

  @override
  String get statusSheetReopenHint => 'لماذا يُعاد فتح هذه المهمة؟ (اختياري)';

  @override
  String get statusSheetCancelHint => 'لماذا تُلغى هذه المهمة؟ (اختياري)';

  @override
  String get reviewTitle => 'قائمة المراجعة';

  @override
  String get reviewSearchHint => 'ابحث في المهام المُرسلة…';

  @override
  String get reviewAnyAssignee => 'أي مكلَّف';

  @override
  String get reviewEmpty => 'لا شيء بانتظار المراجعة. عمل رائع!';

  @override
  String reviewApproved(String title) {
    return 'تم اعتماد \"$title\".';
  }

  @override
  String reviewReopened(String title) {
    return 'أُعيد فتح \"$title\".';
  }

  @override
  String get reviewActionFailed => 'فشل إجراء المراجعة';

  @override
  String get reviewButton => 'مراجعة';

  @override
  String reviewHoursLogged(String hours) {
    return 'المسجَّل $hours';
  }

  @override
  String get reviewNoteLabel => 'ملاحظة (مطلوبة لإعادة الفتح)';

  @override
  String get reviewNoteHint => 'ملاحظات للمكلَّفين…';

  @override
  String get reviewNoteRequired => 'أخبر المكلَّفين بما يجب تغييره';

  @override
  String get commentsSendFailed => 'فشل إرسال التعليق';

  @override
  String get commentsEditTitle => 'تعديل التعليق';

  @override
  String get commentsEditFailed => 'فشل التعديل';

  @override
  String get commentsDeleteTitle => 'حذف التعليق';

  @override
  String get commentsDeleteBody => 'سيُحذف هذا التعليق نهائياً.';

  @override
  String get commentsDeleteBodyWithReplies =>
      'سيُحذف هذا التعليق وجميع الردود عليه نهائياً.';

  @override
  String get commentsEmpty => 'لا توجد تعليقات بعد. ابدأ النقاش!';

  @override
  String get commentsAddHint => 'أضف تعليقاً…';

  @override
  String get commentsEdited => 'معدَّل';

  @override
  String get commentsReply => 'رد';

  @override
  String commentsReplyingTo(String name) {
    return 'رد على $name';
  }

  @override
  String get commentsCancelReply => 'إلغاء الرد';

  @override
  String get commentsMentionSuggestions => 'الإشارة إلى عضو';

  @override
  String get attachPickerFailed => 'تعذر فتح منتقي الملفات';

  @override
  String get attachUnreadableTitle => 'تعذرت قراءة الملف';

  @override
  String attachUnreadableMsg(String name) {
    return 'تعذرت قراءة $name. جرّب ملفاً آخر أو انسخه إلى وحدة التخزين المحلية أولاً.';
  }

  @override
  String get attachTooLargeTitle => 'الملف كبير جداً';

  @override
  String attachTooLargeMsg(String name, String size) {
    return 'حجم $name هو $size — الحد الأقصى 10 MB.';
  }

  @override
  String attachUploaded(String name) {
    return 'تم رفع $name.';
  }

  @override
  String get attachUploadFailed => 'فشل الرفع';

  @override
  String get attachDownloaded => 'تم التنزيل';

  @override
  String attachSavedTo(String path) {
    return 'تم الحفظ في $path';
  }

  @override
  String get attachDownloadFailed => 'فشل التنزيل';

  @override
  String get attachDeleteTitle => 'حذف المرفق';

  @override
  String attachDeleteConfirm(String name) {
    return 'حذف $name؟';
  }

  @override
  String get attachEmpty => 'لا توجد مرفقات بعد.';

  @override
  String get attachUploading => 'جارٍ الرفع…';

  @override
  String get attachUploadButton => 'رفع ملف (بحد أقصى 10 MB)';

  @override
  String get attachDownloadTooltip => 'تنزيل';

  @override
  String get timeSaveFailed => 'تعذر حفظ تسجيل الوقت';

  @override
  String get timeDeleteTitle => 'حذف تسجيل الوقت';

  @override
  String timeDeleteConfirm(String hours, String date) {
    return 'حذف $hours بتاريخ $date؟';
  }

  @override
  String timeLoggedToast(String hours) {
    return 'تم تسجيل $hours.';
  }

  @override
  String get timeLogFailed => 'تعذر تسجيل الوقت';

  @override
  String get timeEstimated => 'المقدَّر';

  @override
  String get timeEmpty => 'لم يُسجَّل وقت بعد.';

  @override
  String get timeManualEntry => 'إدخال يدوي';

  @override
  String get timeStartTimer => 'بدء المؤقّت';

  @override
  String get timeLogTitle => 'تسجيل وقت';

  @override
  String get timeEditTitle => 'تعديل تسجيل الوقت';

  @override
  String get timeWorkDate => 'تاريخ العمل';

  @override
  String get timeHoursInvalid => 'أدخل الساعات كرقم موجب';

  @override
  String get timeHoursMax => 'بحد أقصى 24 ساعة لكل إدخال';

  @override
  String get timeHoursSpent => 'الساعات';

  @override
  String get timeNoteOptional => 'ملاحظة (اختيارية)';

  @override
  String get timeTimerRunning => 'المؤقت يعمل…';

  @override
  String get timeTimerPaused => 'متوقف مؤقتاً';

  @override
  String get timeTimerHint => 'على ماذا تعمل الآن؟';

  @override
  String get timePause => 'إيقاف مؤقت';

  @override
  String get timeResume => 'استئناف';

  @override
  String get timeStopSave => 'إيقاف وحفظ';

  @override
  String get timeDiscard => 'تجاهل';

  @override
  String get activityEmpty => 'لا يوجد نشاط مسجَّل بعد.';

  @override
  String get editTaskLoadProjectsFailed => 'تعذر تحميل المشاريع';

  @override
  String get editTaskChooseProject => 'اختر مشروعاً أولاً';

  @override
  String get editTaskMissingProject => 'المشروع غير محدد';

  @override
  String get editTaskInvalidNumber => 'أدخل رقماً صحيحاً';

  @override
  String get editTaskUpdated => 'تم تحديث المهمة.';

  @override
  String get editTaskCreated => 'تم إنشاء المهمة.';

  @override
  String get editTaskConflict => 'لم يعد بالإمكان تعديل المهمة';

  @override
  String get editTaskTitleEdit => 'تعديل المهمة';

  @override
  String get editTaskTitleNew => 'مهمة جديدة';

  @override
  String get editTaskProjectHint => 'اختر مشروعاً';

  @override
  String get editTaskEnterTitle => 'أدخل عنواناً';

  @override
  String get editTaskTitleMin => 'العنوان 3 أحرف على الأقل';

  @override
  String get editTaskTitleLabel => 'العنوان';

  @override
  String get editTaskHoursPositive => 'أدخل عدد ساعات موجباً';

  @override
  String get editTaskEstimatedHours => 'الساعات المقدَّرة';

  @override
  String get editTaskTapAssign => 'انقر لإسناد أشخاص';

  @override
  String get editTaskTags => 'الوسوم';

  @override
  String get editTaskCreate => 'إنشاء المهمة';

  @override
  String attachUnreadableBody(String name) {
    return 'تعذرت قراءة $name. جرّب ملفاً آخر أو انسخه إلى التخزين المحلي أولاً.';
  }

  @override
  String attachTooLargeBody(String name, String size) {
    return 'حجم $name هو $size — الحد الأقصى 10 MB.';
  }

  @override
  String get attachDownloadedTitle => 'تم التنزيل';

  @override
  String get attachDeleteTooltip => 'حذف';

  @override
  String timeLogged(String hours) {
    return 'تم تسجيل $hours.';
  }

  @override
  String get timeLoggedLabel => 'المسجَّل';

  @override
  String get timeEstimatedLabel => 'المقدَّر';

  @override
  String get timerRunning => 'المؤقّت يعمل…';

  @override
  String get timerPaused => 'متوقف مؤقتاً';

  @override
  String get timerNoteHint => 'على ماذا تعمل الآن؟';

  @override
  String get timerStopSave => 'إيقاف وحفظ';

  @override
  String get timerDiscard => 'تجاهل';

  @override
  String notifTitleCount(int count) {
    return 'الإشعارات ($count)';
  }

  @override
  String get notifFilterTooltip => 'تصفية';

  @override
  String get notifFilterRead => 'المقروءة';

  @override
  String get notifMarkAllTooltip => 'تحديد الكل كمقروء';

  @override
  String get notifMarkAllDone => 'تم تحديد جميع الإشعارات كمقروءة.';

  @override
  String get notifMarkReadTooltip => 'تحديد كمقروء';

  @override
  String get notifMarkReadFailed => 'تعذّر التحديد كمقروء';

  @override
  String get notifEmpty => 'لا يوجد شيء هنا — أنت على اطّلاع بكل جديد!';

  @override
  String get stateServerUnreachable => 'تعذّر الوصول إلى الخادم';

  @override
  String get stateTryAgain => 'حاول مجددًا';

  @override
  String get stateLoadMoreRetry => 'تعذّر تحميل المزيد — أعد المحاولة';

  @override
  String get spineCancelledSub => 'أُوقفت هذه المهمة قبل اكتمالها.';

  @override
  String get spineReopened => 'أُعيد فتحها — قيد التنفيذ من جديد';

  @override
  String get badgeOverdue => 'متأخرة';

  @override
  String pickerDoneCount(int count) {
    return 'تم ($count)';
  }

  @override
  String get pickerSearchHint => 'ابحث بالاسم أو البريد الإلكتروني…';

  @override
  String get pickerNoUsers => 'لا يوجد مستخدمون.';

  @override
  String get pickerLoadMoreFailed => 'تعذّر تحميل المزيد';

  @override
  String get pageNotFound => 'الصفحة غير موجودة';

  @override
  String get summaryTitle => 'أسبوعي';

  @override
  String get summaryPreviousWeek => 'الأسبوع السابق';

  @override
  String get summaryNextWeek => 'الأسبوع التالي';

  @override
  String get summaryCompleted => 'المكتملة';

  @override
  String get summaryOverdue => 'المتأخرة';

  @override
  String get summaryUpcoming => 'القادمة';

  @override
  String get summaryNoCompleted => 'لم تكتمل أي مهمة هذا الأسبوع بعد.';

  @override
  String get summaryNoOverdue => 'لا مهام متأخرة — أحسنت.';

  @override
  String get summaryNoUpcoming => 'لا مهام مستحقة هذا الأسبوع.';

  @override
  String get homeLinkMyWeek => 'أسبوعي';

  @override
  String get savedFiltersSaveCurrent => 'حفظ عوامل التصفية الحالية';

  @override
  String get savedFiltersName => 'اسم الفلتر';

  @override
  String get savedFiltersNameHint => 'مثال: أولوية عالية قيد المراجعة';

  @override
  String get savedFiltersSaved => 'تم حفظ الفلتر';

  @override
  String get savedFiltersSaveFailed => 'تعذّر حفظ الفلتر';

  @override
  String get savedFiltersDeleteTitle => 'حذف الفلتر';

  @override
  String savedFiltersDeleteConfirm(String name) {
    return 'حذف الفلتر المحفوظ \"$name\"؟';
  }

  @override
  String get savedFiltersDeleted => 'تم حذف الفلتر';

  @override
  String get savedFiltersEmptyName => 'أدخل اسماً لهذا الفلتر';
}
