import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/theme/dimens.dart';
import 'package:users/core/util/labels.dart';
import 'package:users/models/task.dart';
import 'package:users/widgets/badges.dart';

/// Task card with a status-colored spine down its left edge — a small,
/// repeated tie to the lifecycle. Metadata wraps so it never overflows in
/// narrow Kanban columns.
class TaskCard extends StatelessWidget {
  final Task task;
  final bool showProject;

  /// Invoked after returning from the detail screen so lists can refresh.
  final VoidCallback? onChanged;

  const TaskCard({
    super.key,
    required this.task,
    this.showProject = true,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = Labels.statusColor(task.status);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: Dimens.cardRadius,
        border: Dimens.hairline,
        boxShadow: Dimens.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          await Get.toNamed('/task-details', arguments: {'taskId': task.id});
          onChanged?.call();
        },
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Status spine.
              Container(width: 4, color: statusColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              task.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                height: 1.25,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusBadge(task.status, fontSize: 11),
                        ],
                      ),
                      if (showProject && task.projectName.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            const Icon(Icons.folder_outlined,
                                size: 13, color: AppColors.faint),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                task.projectName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 11),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                PriorityBadge(task.priority),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.event_outlined,
                                        size: 13,
                                        color: task.overdue
                                            ? AppColors.error
                                            : AppColors.faint),
                                    const SizedBox(width: 3),
                                    Text(
                                      Labels.date(task.dueDate),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: task.overdue
                                            ? AppColors.error
                                            : AppColors.muted,
                                        fontWeight: task.overdue
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                if (task.overdue) const OverdueBadge(),
                              ],
                            ),
                          ),
                          if (task.assignees.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            _assigneeAvatars(),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _assigneeAvatars() {
    const maxShown = 3;
    final shown = task.assignees.take(maxShown).toList();
    final extra = task.assignees.length - shown.length;
    return SizedBox(
      height: 24,
      child: Stack(
        alignment: Alignment.centerRight,
        children: [
          for (int i = 0; i < shown.length; i++)
            Padding(
              padding: EdgeInsets.only(right: i * 16.0),
              child: _Avatar(name: shown[shown.length - 1 - i].fullName),
            ),
          if (extra > 0)
            Padding(
              padding: EdgeInsets.only(right: shown.length * 16.0),
              child: Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.indigoSoft,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surface, width: 1.5),
                ),
                child: Text(
                  '+$extra',
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String name;

  const _Avatar({required this.name});

  static const _palette = [
    Color(0xFF4C5BD4),
    Color(0xFF12B886),
    Color(0xFFF6A733),
    Color(0xFFF97362),
    Color(0xFF7A84E8),
    Color(0xFF3AA6B9),
  ];

  @override
  Widget build(BuildContext context) {
    final color = _palette[name.hashCode.abs() % _palette.length];
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.surface, width: 1.5),
      ),
      child: Text(
        name.isEmpty ? '?' : name[0].toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
