import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// EasyTask palette. Brand and status colors are the project's originals; the
/// neutral tokens (ink/muted/border/…) are the redesign's structural additions
/// for cleaner hierarchy and contrast.
///
/// These statics are the LIGHT values (kept for const contexts and as the
/// source of [AppPalette.light]). Anything that must adapt to dark mode goes
/// through [AppPalette] — usually via the `context.appColors` extension.
class AppColors {
  // ---- Brand (original palette) -----------------------------------------
  static const Color primary = Color(0xFF556AB0);
  static const Color secondary = Color(0xFF9398CC);
  static const Color primaryDark = Color(0xFF3A4F8A);
  static const Color primaryLight = Color(0xFF7B8FC7);
  static const Color secondaryLight = Color(0xFFB5BAE6);
  static const Color indigoSoft = Color(0xFFEDEFF7); // light tint of primary

  // ---- Accent (kept for compatibility; matches the brand, not amber) -----
  static const Color accent = Color(0xFF556AB0);
  static const Color accentDark = Color(0xFF3A4F8A);
  static const Color accentSoft = Color(0xFFEDEFF7);

  // ---- Surfaces & text (structural additions) ---------------------------
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Colors.white;
  static const Color ink = Color(0xFF232838); // near-black, cool
  static const Color inkSoft = Color(0xFF3F4658); // strong body text
  static const Color muted = Color(0xFF6B7280); // secondary text
  static const Color faint = Color(0xFF9AA1AE); // captions / disabled text
  static const Color border = Color(0xFFE6E8F0); // hairline
  static const Color fieldFill = Color(0xFFF1F2F7);

  // ---- Feedback (original) ----------------------------------------------
  static const Color error = Color(0xFFE74C3C);
  static const Color errorSoft = Color(0xFFFDECEA);
  static const Color success = Color(0xFF2ECC71);
  static const Color warning = Color(0xFFF39C12);

  // ---- Status family (original) -----------------------------------------
  static const Color statusToDo = Color(0xFF95A5A6);
  static const Color statusInProgress = Color(0xFF3498DB);
  static const Color statusInReview = Color(0xFFF39C12);
  static const Color statusApproved = Color(0xFF2ECC71);
  static const Color statusReopened = Color(0xFFE67E22);
  static const Color statusCancelled = Color(0xFFE74C3C);
}

/// P4-2 (D31): brightness-resolved token set. Mirrors the dashboard's `.dark`
/// CSS-variable overrides (`dashboard/src/index.css`) for brand continuity:
/// same token names, dark-tuned values — surfaces #141721/#1D212F, light ink,
/// the brand indigo lightened for contrast, status hues brightened once here
/// so badges stay readable on dark surfaces.
class AppPalette {
  const AppPalette({
    required this.primary,
    required this.secondary,
    required this.primaryDark,
    required this.primaryLight,
    required this.secondaryLight,
    required this.indigoSoft,
    required this.background,
    required this.surface,
    required this.ink,
    required this.inkSoft,
    required this.muted,
    required this.faint,
    required this.border,
    required this.fieldFill,
    required this.error,
    required this.errorSoft,
    required this.success,
    required this.warning,
    required this.statusToDo,
    required this.statusInProgress,
    required this.statusInReview,
    required this.statusApproved,
    required this.statusReopened,
    required this.statusCancelled,
  });

  final Color primary;
  final Color secondary;
  final Color primaryDark; // "deep" brand accent (dark: lightened further)
  final Color primaryLight;
  final Color secondaryLight;
  final Color indigoSoft; // soft tint of primary, used for chips/indicators
  final Color background;
  final Color surface;
  final Color ink;
  final Color inkSoft;
  final Color muted;
  final Color faint;
  final Color border;
  final Color fieldFill;
  final Color error;
  final Color errorSoft;
  final Color success;
  final Color warning;
  final Color statusToDo;
  final Color statusInProgress;
  final Color statusInReview;
  final Color statusApproved;
  final Color statusReopened;
  final Color statusCancelled;

  static const AppPalette light = AppPalette(
    primary: AppColors.primary,
    secondary: AppColors.secondary,
    primaryDark: AppColors.primaryDark,
    primaryLight: AppColors.primaryLight,
    secondaryLight: AppColors.secondaryLight,
    indigoSoft: AppColors.indigoSoft,
    background: AppColors.background,
    surface: AppColors.surface,
    ink: AppColors.ink,
    inkSoft: AppColors.inkSoft,
    muted: AppColors.muted,
    faint: AppColors.faint,
    border: AppColors.border,
    fieldFill: AppColors.fieldFill,
    error: AppColors.error,
    errorSoft: AppColors.errorSoft,
    success: AppColors.success,
    warning: AppColors.warning,
    statusToDo: AppColors.statusToDo,
    statusInProgress: AppColors.statusInProgress,
    statusInReview: AppColors.statusInReview,
    statusApproved: AppColors.statusApproved,
    statusReopened: AppColors.statusReopened,
    statusCancelled: AppColors.statusCancelled,
  );

  static const AppPalette dark = AppPalette(
    primary: Color(0xFF7381DD), // dashboard --color-primary (dark)
    secondary: Color(0xFF9AA3DC),
    primaryDark: Color(0xFFAAB4F2), // dashboard --color-primary-deep (dark)
    primaryLight: Color(0xFF8C99E6),
    secondaryLight: Color(0xFF4A5178),
    indigoSoft: Color(0xFF272D4B), // dashboard --color-primary-soft (dark)
    background: Color(0xFF141721), // dashboard --color-paper (dark)
    surface: Color(0xFF1D212F), // dashboard --color-surface (dark)
    ink: Color(0xFFE7EAF3), // dashboard --color-ink (dark)
    inkSoft: Color(0xFFC7CDDF),
    muted: Color(0xFF9AA3B8), // dashboard --color-ink-soft (dark)
    faint: Color(0xFF6F7890),
    border: Color(0xFF2D3348), // dashboard --color-line (dark)
    fieldFill: Color(0xFF262B3D),
    error: Color(0xFFF36C6C), // dashboard --color-danger (dark)
    errorSoft: Color(0xFF3A1F22), // dashboard --color-danger-soft (dark)
    success: Color(0xFF3FC06D), // dashboard --color-success (dark)
    warning: Color(0xFFF0A24B),
    statusToDo: Color(0xFF8B98AB),
    statusInProgress: Color(0xFF5FAEE3),
    statusInReview: Color(0xFFF5B041),
    statusApproved: Color(0xFF3FC06D),
    statusReopened: Color(0xFFEC8E53),
    statusCancelled: Color(0xFFF36C6C),
  );

  static AppPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;

  /// Ambient fallback for helpers without a BuildContext (Get-based utilities
  /// like snackbars and [Labels]); resolves against the navigator context, or
  /// light before the first frame.
  static AppPalette get current {
    final ctx = Get.context;
    return ctx == null ? light : of(ctx);
  }
}

/// One-liner theme-aware color lookups at call sites: `context.appColors.muted`.
extension AppPaletteContext on BuildContext {
  AppPalette get appColors => AppPalette.of(this);
}
