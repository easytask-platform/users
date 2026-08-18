import 'package:flutter/material.dart';

import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/labels.dart';

/// The signature element: a task's position along its lifecycle, shown as a
/// horizontal spine. The main path is To Do → In Progress → In Review →
/// Approved; Reopened and Cancelled are handled as branch states.
class StatusSpine extends StatelessWidget {
  final String status;

  const StatusSpine(this.status, {super.key});

  static const _path = ['TO_DO', 'IN_PROGRESS', 'IN_REVIEW', 'APPROVED'];

  @override
  Widget build(BuildContext context) {
    if (status == 'CANCELLED') {
      return _banner(
        context: context,
        icon: Icons.block_rounded,
        color: context.appColors.statusCancelled,
        label: context.l10n.statusCancelled,
        sub: context.l10n.spineCancelledSub,
      );
    }

    // Reopened sits back at the "in progress" stage, flagged.
    final effectiveIndex =
        status == 'REOPENED' ? 1 : _path.indexOf(status).clamp(0, 3);
    final color = Labels.statusColor(status);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (status == 'REOPENED')
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Icon(Icons.replay_rounded, size: 15, color: color),
                const SizedBox(width: 6),
                Text(
                  context.l10n.spineReopened,
                  style: TextStyle(
                    color: color,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        Row(
          children: [
            for (int i = 0; i < _path.length; i++) ...[
              _node(
                context: context,
                stage: _path[i],
                index: i,
                current: effectiveIndex,
                activeColor: color,
              ),
              if (i < _path.length - 1)
                Expanded(
                  child: Container(
                    height: 2.5,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: i < effectiveIndex
                          ? context.appColors.primary
                          : context.appColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (int i = 0; i < _path.length; i++)
              Expanded(
                child: Text(
                  Labels.status(_path[i]),
                  textAlign: i == 0
                      ? TextAlign.start
                      : i == _path.length - 1
                          ? TextAlign.end
                          : TextAlign.center,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight:
                        i == effectiveIndex ? FontWeight.w700 : FontWeight.w500,
                    color: i == effectiveIndex
                        ? context.appColors.ink
                        : context.appColors.faint,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _node({
    required BuildContext context,
    required String stage,
    required int index,
    required int current,
    required Color activeColor,
  }) {
    final done = index < current;
    final isCurrent = index == current;
    final Color fill;
    final Widget child;
    if (isCurrent) {
      fill = activeColor;
      child = Container(
        width: 9,
        height: 9,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
      );
    } else if (done) {
      fill = context.appColors.primary;
      child = const Icon(Icons.check_rounded, size: 14, color: Colors.white);
    } else {
      fill = context.appColors.border;
      child = const SizedBox.shrink();
    }
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        boxShadow: isCurrent
            ? [
                BoxShadow(
                  color: activeColor.withValues(alpha: 0.35),
                  blurRadius: 8,
                  spreadRadius: 1,
                )
              ]
            : null,
      ),
      child: child,
    );
  }

  Widget _banner({
    required BuildContext context,
    required IconData icon,
    required Color color,
    required String label,
    required String sub,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w700,
                        fontSize: 14)),
                const SizedBox(height: 2),
                Text(sub,
                    style: TextStyle(
                        color: context.appColors.muted, fontSize: 12.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
