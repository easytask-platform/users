import 'package:flutter/material.dart';

import 'package:users/core/theme/app_colors.dart';

/// Shared shape/spacing tokens so radii, elevation and shadows are consistent
/// instead of scattered literals.
class Dimens {
  Dimens._();

  static const double radiusSm = 10;
  static const double radiusMd = 14;
  static const double radiusLg = 18;
  static const double radiusPill = 999;

  static const double gap = 12;
  static const double pad = 16;

  static BorderRadius get cardRadius => BorderRadius.circular(radiusLg);
  static BorderRadius get fieldRadius => BorderRadius.circular(radiusMd);

  /// Soft, low, cool card shadow — present but never heavy. Deeper in dark
  /// mode (mirrors the dashboard's dark `--shadow-card`), where a 5% shadow
  /// would vanish.
  static List<BoxShadow> get cardShadow {
    final dark = identical(AppPalette.current, AppPalette.dark);
    return [
      BoxShadow(
        color: dark
            ? Colors.black.withValues(alpha: 0.35)
            : const Color(0xFF1B1F2A).withValues(alpha: 0.05),
        blurRadius: 16,
        offset: const Offset(0, 4),
      ),
    ];
  }

  /// Brightness-resolved hairline border (P4-2).
  static Border get hairline => Border.all(color: AppPalette.current.border);
}
