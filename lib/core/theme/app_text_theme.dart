import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Quicksand, used with intent: heavy tight display sizes for headings,
/// a calm readable body, and a small tracked utility slot for eyebrow labels.
class AppTextTheme {
  static const String fontFamily = 'Quicksand';

  /// P4-2 (D31): the same type scale in both brightnesses — only the ink
  /// colors change, resolved from the palette.
  static TextTheme themeFor(AppPalette p) => TextTheme(
        displayLarge: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w700,
          fontSize: 30,
          height: 1.1,
          letterSpacing: -0.5,
          color: p.ink,
        ),
        displayMedium: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w700,
          fontSize: 25,
          height: 1.15,
          letterSpacing: -0.4,
          color: p.ink,
        ),
        displaySmall: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w700,
          fontSize: 21,
          letterSpacing: -0.3,
          color: p.ink,
        ),
        headlineMedium: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w700,
          fontSize: 20,
          letterSpacing: -0.2,
          color: p.ink,
        ),
        titleLarge: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w600,
          fontSize: 17,
          color: p.ink,
        ),
        titleMedium: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w600,
          fontSize: 15,
          color: p.ink,
        ),
        bodyLarge: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w500,
          fontSize: 15,
          height: 1.45,
          color: p.inkSoft,
        ),
        bodyMedium: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w500,
          fontSize: 13.5,
          height: 1.45,
          color: p.muted,
        ),
        labelLarge: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w700,
          fontSize: 14,
          letterSpacing: 0.2,
          color: p.primary,
        ),
        // Eyebrow / utility: tiny, uppercase, tracked — a structural label.
        labelSmall: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w700,
          fontSize: 11,
          letterSpacing: 1.0,
          color: p.faint,
        ),
      );

  static TextTheme get lightTextTheme => themeFor(AppPalette.light);
}
