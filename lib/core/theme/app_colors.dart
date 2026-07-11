import 'package:flutter/material.dart';

/// EasyTask palette. Brand and status colors are the project's originals; the
/// neutral tokens (ink/muted/border/…) are the redesign's structural additions
/// for cleaner hierarchy and contrast.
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
