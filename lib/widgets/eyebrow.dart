import 'package:flutter/material.dart';

import 'package:users/core/theme/app_colors.dart';

/// Tiny uppercase tracked label that names a field or section — a structural
/// device (PROJECT, DUE, LOGGED, ASSIGNEES) rather than decoration.
class Eyebrow extends StatelessWidget {
  final String text;
  final Color? color;

  const Eyebrow(this.text, {super.key, this.color});

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
        color: color ?? context.appColors.faint,
      ),
    );
  }
}
