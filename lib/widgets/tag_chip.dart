import 'package:flutter/material.dart';

import 'package:users/models/tag.dart';

/// Small rounded tag pill: colored dot + name on a soft tint of the tag's
/// own color (mirrors [StatusBadge]'s treatment, one size down).
class TagChip extends StatelessWidget {
  final Tag tag;
  final double fontSize;

  const TagChip(this.tag, {super.key, this.fontSize = 11});

  @override
  Widget build(BuildContext context) {
    final color = tag.toColor();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            tag.name,
            style: TextStyle(
              color: color,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
