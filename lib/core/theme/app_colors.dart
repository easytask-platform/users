import 'package:flutter/material.dart';

/// EasyTask palette — "The Workspace": a confident indigo anchored by a warm
/// amber accent on a cool-clean canvas. Status colors form an intentional
/// family (not a rainbow): the lifecycle is the app's visual spine.
class AppColors {
  // ---- Brand -------------------------------------------------------------
  static const Color primary = Color(0xFF4C5BD4); // confident indigo
  static const Color primaryDark = Color(0xFF3A47B0);
  static const Color primaryLight = Color(0xFF8791E6);
  static const Color secondary = Color(0xFF7A84E8); // supporting indigo
  static const Color secondaryLight = Color(0xFFC3C8F5);
  static const Color indigoSoft = Color(0xFFEEF0FB); // tint surface

  // ---- Warm accent (attention / highlights) ------------------------------
  static const Color accent = Color(0xFFF6A733); // amber
  static const Color accentDark = Color(0xFFDC8A16);
  static const Color accentSoft = Color(0xFFFDF1DD);

  // ---- Surfaces & text ---------------------------------------------------
  static const Color background = Color(0xFFF6F7FB); // cool canvas
  static const Color surface = Colors.white;
  static const Color ink = Color(0xFF1B1F2A); // near-black, cool
  static const Color inkSoft = Color(0xFF3A4152); // strong body text
  static const Color muted = Color(0xFF6B7280); // secondary text
  static const Color faint = Color(0xFF9AA1AE); // captions / disabled text
  static const Color border = Color(0xFFE6E8F0); // hairline
  static const Color fieldFill = Color(0xFFF1F2F8);

  // ---- Feedback ----------------------------------------------------------
  static const Color error = Color(0xFFE05260);
  static const Color errorSoft = Color(0xFFFCECEE);
  static const Color success = Color(0xFF12B886);
  static const Color warning = Color(0xFFF6A733);

  // ---- Status family (the lifecycle spine) -------------------------------
  static const Color statusToDo = Color(0xFF64748B); // slate — not started
  static const Color statusInProgress = Color(0xFF4C5BD4); // indigo — the work
  static const Color statusInReview = Color(0xFFF6A733); // amber — waiting
  static const Color statusApproved = Color(0xFF12B886); // emerald — done
  static const Color statusReopened = Color(0xFFF97362); // coral — rework
  static const Color statusCancelled = Color(0xFF9AA3B2); // muted — dropped
}
