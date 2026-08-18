import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';

import 'package:users/controllers/auth_controller.dart';
import 'package:users/controllers/notifications_controller.dart';
import 'package:users/core/api/api_client.dart';
import 'package:users/core/push/push_messages.dart';
import 'package:users/core/push/push_service.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/theme/app_text_theme.dart';
import 'package:users/core/theme/dimens.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/locale_service.dart';
import 'package:users/core/util/theme_service.dart';
import 'package:users/core/util/ui.dart';
import 'package:users/l10n/app_localizations.dart';
import 'package:users/models/project.dart';
import 'package:users/models/task.dart';
import 'package:users/screens/auth/reset_code_screen.dart';
import 'package:users/screens/auth/reset_password_screen.dart';
import 'package:users/screens/auth/forgot_password_screen.dart';
import 'package:users/screens/auth/login_screen.dart';
import 'package:users/screens/auth/force_password_screen.dart';
import 'package:users/screens/auth/splash_screen.dart';
import 'package:users/screens/notifications/notification_list_screen.dart';
import 'package:users/screens/projects/edit_project_screen.dart';
import 'package:users/screens/projects/project_details_screen.dart';
import 'package:users/screens/projects/projects_list_screen.dart';
import 'package:users/screens/shell/app_shell.dart';
import 'package:users/screens/tasks/edit_task_screen.dart';
import 'package:users/screens/tasks/review_queue_screen.dart';
import 'package:users/screens/tasks/task_details_screen.dart';
import 'package:users/screens/summary/weekly_summary_screen.dart';
import 'package:users/screens/tasks/tasks_browse_screen.dart';
import 'package:users/screens/team/my_team_screen.dart';
import 'package:users/services/activity_service.dart';
import 'package:users/services/attachment_service.dart';
import 'package:users/services/auth_service.dart';
import 'package:users/services/checklist_service.dart';
import 'package:users/services/comment_service.dart';
import 'package:users/services/focus_service.dart';
import 'package:users/services/dashboard_service.dart';
import 'package:users/services/device_service.dart';
import 'package:users/services/notification_service.dart';
import 'package:users/services/project_service.dart';
import 'package:users/services/saved_filter_service.dart';
import 'package:users/services/summary_service.dart';
import 'package:users/services/tag_service.dart';
import 'package:users/services/task_service.dart';
import 'package:users/services/time_entry_service.dart';
import 'package:users/services/user_service.dart';

void main() {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Firebase (push). Android-only; a failure must never block app startup.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        await Firebase.initializeApp();
        FirebaseMessaging.onBackgroundMessage(
            firebaseMessagingBackgroundHandler);
        await PushMessages.init();
      } catch (e) {
        debugPrint('Firebase init failed (push disabled): $e');
      }
    }

    // Framework (build/layout/render) errors.
    FlutterError.onError = (details) {
      if (kDebugMode) {
        FlutterError.dumpErrorToConsole(details, forceReport: true);
      }
      showUnexpectedError(details.exception);
    };
    // Last-resort handler for anything that escapes a screen's try/catch,
    // so nothing fails silently in release.
    PlatformDispatcher.instance.onError = (error, stack) {
      showUnexpectedError(error);
      return true;
    };

    // P3-7 (D28): restore the persisted language before first frame.
    final localeService = Get.put(LocaleService());
    final initialLocale = await localeService.readLocale();

    // P4-2 (D31): restore the persisted theme before first frame — no flash
    // of the wrong brightness.
    final themeService = Get.put(ThemeService());
    final initialThemeMode = await themeService.readThemeMode();

    runApp(EasyTaskApp(
      initialLocale: initialLocale,
      initialThemeMode: initialThemeMode,
    ));
  }, (error, stack) => showUnexpectedError(error));
}

class EasyTaskApp extends StatelessWidget {
  const EasyTaskApp({
    super.key,
    required this.initialLocale,
    required this.initialThemeMode,
  });

  final Locale initialLocale;
  final ThemeMode initialThemeMode;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'EasyTask',
      debugShowCheckedModeBanner: false,
      locale: initialLocale,
      fallbackLocale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: _buildTheme(AppPalette.light, Brightness.light),
      darkTheme: _buildTheme(AppPalette.dark, Brightness.dark),
      themeMode: initialThemeMode,
      initialBinding: AppBinding(),
      initialRoute: '/',
      getPages: _pages(),
      unknownRoute: GetPage(
        name: '/not-found',
        page: () => Scaffold(
          body: Center(
            child: Builder(
              builder: (context) => Text(context.l10n.pageNotFound),
            ),
          ),
        ),
      ),
    );
  }

  List<GetPage> _pages() {
    Map<String, dynamic> args() =>
        Get.arguments is Map ? Map<String, dynamic>.from(Get.arguments) : {};

    return [
      GetPage(name: '/', page: () => const SplashScreen()),
      GetPage(
        name: '/login',
        page: () => const LoginScreen(),
        transition: Transition.fadeIn,
      ),
      GetPage(
          name: '/force-password', page: () => const ForcePasswordScreen()),
      GetPage(
          name: '/forgot-password', page: () => const ForgotPasswordScreen()),
      GetPage(name: '/reset-code', page: () => const ResetCodeScreen()),
      GetPage(
          name: '/reset-password', page: () => const ResetPasswordScreen()),
      GetPage(
        name: '/home',
        page: () => const AppShell(),
        transition: Transition.fadeIn,
      ),
      // Standalone (pushed) variants of the shell tabs:
      GetPage(
          name: '/projects-all',
          page: () => const ProjectsListScreen(standalone: true)),
      GetPage(
          name: '/tasks',
          page: () => const TasksBrowseScreen(standalone: true)),
      GetPage(
          name: '/notifications',
          page: () => const NotificationListScreen(standalone: true)),
      GetPage(
        name: '/project-details',
        page: () =>
            ProjectDetailsScreen(projectId: args()['projectId'] as String),
      ),
      GetPage(
        name: '/add-project',
        page: () => const EditProjectScreen(),
      ),
      GetPage(
        name: '/edit-project',
        page: () => EditProjectScreen(project: args()['project'] as Project?),
      ),
      GetPage(
        name: '/task-details',
        page: () => TaskDetailsScreen(taskId: args()['taskId'] as String),
      ),
      GetPage(
        name: '/add-task',
        page: () => EditTaskScreen(projectId: args()['projectId'] as String?),
      ),
      GetPage(
        name: '/edit-task',
        page: () => EditTaskScreen(task: args()['task'] as Task?),
      ),
      GetPage(name: '/review-queue', page: () => const ReviewQueueScreen()),
      GetPage(
          name: '/weekly-summary', page: () => const WeeklySummaryScreen()),
      GetPage(name: '/team', page: () => const MyTeamScreen()),
    ];
  }

  /// One theme builder for both brightnesses (P4-2, D31): every color comes
  /// from the [AppPalette], so light and dark can never drift structurally.
  ThemeData _buildTheme(AppPalette p, Brightness brightness) {
    final textTheme = AppTextTheme.themeFor(p);
    final baseScheme = brightness == Brightness.dark
        ? const ColorScheme.dark()
        : const ColorScheme.light();
    return ThemeData(
      fontFamily: AppTextTheme.fontFamily,
      brightness: brightness,
      primaryColor: p.primary,
      scaffoldBackgroundColor: p.background,
      colorScheme: baseScheme.copyWith(
        primary: p.primary,
        secondary: p.secondary,
        surface: p.surface,
        error: p.error,
        onSurface: p.ink,
      ),
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      // Content-first: a clean surface-colored app bar with ink text.
      appBarTheme: AppBarTheme(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        foregroundColor: p.ink,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: IconThemeData(color: p.ink),
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: Dimens.cardRadius),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: p.primary.withValues(alpha: 0.4),
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: Dimens.fieldRadius),
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 24),
          textStyle: textTheme.labelLarge?.copyWith(color: Colors.white),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.primary,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.primary,
          side: BorderSide(color: p.border),
          shape: RoundedRectangleBorder(borderRadius: Dimens.fieldRadius),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 22),
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.fieldFill,
        border: OutlineInputBorder(
          borderRadius: Dimens.fieldRadius,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: Dimens.fieldRadius,
          borderSide: BorderSide(color: p.primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: Dimens.fieldRadius,
          borderSide: BorderSide(color: p.error, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: Dimens.fieldRadius,
          borderSide: BorderSide(color: p.error, width: 1.8),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: Dimens.fieldRadius,
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: p.faint),
        labelStyle: textTheme.bodyMedium,
        floatingLabelStyle: TextStyle(color: p.primary),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.surface,
        side: BorderSide(color: p.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimens.radiusPill),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: Dimens.cardRadius),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: p.indigoSoft,
        elevation: 0,
        labelTextStyle: WidgetStatePropertyAll(
          textTheme.labelSmall?.copyWith(letterSpacing: 0.2),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.primary,
      ),
      dividerColor: p.border,
      dividerTheme: DividerThemeData(color: p.border, space: 1),
      disabledColor: p.faint,
      hintColor: p.faint,
      tabBarTheme: TabBarThemeData(
        indicatorColor: p.primary,
        labelColor: p.primary,
        unselectedLabelColor: p.muted,
        dividerColor: p.border,
      ),
    );
  }
}

/// Dependency graph: one ApiClient, one service per contract area, and the
/// two app-wide controllers (session + notification badge).
class AppBinding extends Bindings {
  @override
  void dependencies() {
    final api = ApiClient();
    Get.put<ApiClient>(api, permanent: true);

    Get.put<AuthService>(AuthService(api), permanent: true);
    Get.put<UserService>(UserService(api), permanent: true);
    Get.put<ProjectService>(ProjectService(api), permanent: true);
    Get.put<TaskService>(TaskService(api), permanent: true);
    Get.put<TagService>(TagService(api), permanent: true);
    Get.put<ChecklistService>(ChecklistService(api), permanent: true);
    Get.put<FocusService>(FocusService(api), permanent: true);
    Get.put<SavedFilterService>(SavedFilterService(api), permanent: true);
    Get.put<SummaryService>(SummaryService(api), permanent: true);
    Get.put<CommentService>(CommentService(api), permanent: true);
    Get.put<AttachmentService>(AttachmentService(api), permanent: true);
    Get.put<TimeEntryService>(TimeEntryService(api), permanent: true);
    Get.put<ActivityService>(ActivityService(api), permanent: true);
    Get.put<NotificationService>(NotificationService(api), permanent: true);
    Get.put<DashboardService>(DashboardService(api), permanent: true);
    Get.put<DeviceService>(DeviceService(api), permanent: true);
    Get.put<PushService>(PushService(Get.find<DeviceService>()),
        permanent: true);

    Get.put<AuthController>(
      AuthController(Get.find<AuthService>(), api, Get.find<PushService>()),
      permanent: true,
    );
    Get.put<NotificationsController>(
      NotificationsController(Get.find<NotificationService>()),
      permanent: true,
    );
  }
}
