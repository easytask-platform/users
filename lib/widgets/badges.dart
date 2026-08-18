import 'package:flutter/material.dart';

import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/labels.dart';

/// Filled status pill — the app's most-repeated element, so it stays crisp:
/// a small colored dot + tracked label on a soft tint of the status color.
class StatusBadge extends StatelessWidget {
  final String status;
  final double fontSize;

  const StatusBadge(this.status, {super.key, this.fontSize = 12});

  @override
  Widget build(BuildContext context) {
    final color = Labels.statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            Labels.status(status),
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

class PriorityBadge extends StatelessWidget {
  final String priority;
  final double fontSize;

  const PriorityBadge(this.priority, {super.key, this.fontSize = 12});

  @override
  Widget build(BuildContext context) {
    final color = Labels.priorityColor(priority);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: color.withValues(alpha: 0.55)),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        Labels.priority(priority),
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// P4-6 (D37, AF-06): amber "blocked" pill — the flag is orthogonal to
/// status, so it mirrors [OverdueBadge]'s shape in the warning hue instead
/// of touching the status colors.
class BlockedBadge extends StatelessWidget {
  const BlockedBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final warning = context.appColors.warning;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: warning.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.front_hand_rounded, size: 12, color: warning),
          const SizedBox(width: 3),
          Text(
            context.l10n.taskBlockedBadge,
            style: TextStyle(
              color: warning,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// P4-5 (D36, AF-02): checklist progress pill on task cards — `✓ n/m`,
/// green once every item is done.
class ChecklistBadge extends StatelessWidget {
  final int done;
  final int total;

  const ChecklistBadge({super.key, required this.done, required this.total});

  @override
  Widget build(BuildContext context) {
    final complete = total > 0 && done >= total;
    final color =
        complete ? context.appColors.success : context.appColors.muted;
    return Semantics(
      label: context.l10n.checklistProgressSemantics(done, total),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_rounded, size: 12, color: color),
            const SizedBox(width: 3),
            Text(
              context.l10n.checklistProgress(done, total),
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OverdueBadge extends StatelessWidget {
  const OverdueBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: context.appColors.errorSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.warning_amber_rounded,
              size: 13, color: context.appColors.error),
          const SizedBox(width: 3),
          Text(
            context.l10n.badgeOverdue,
            style: TextStyle(
              color: context.appColors.error,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
