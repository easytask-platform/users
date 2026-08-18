import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/theme/dimens.dart';
import 'package:users/core/util/labels.dart';
import 'package:users/models/task.dart';
import 'package:users/widgets/badges.dart';
import 'package:users/widgets/tag_chip.dart';
import 'package:users/widgets/user_avatar.dart';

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
    // P4-6 (AF-06): blocked tasks stay in their status column but read
    // differently at a glance — amber border here + BlockedBadge below.
    final blockedAccent =
        context.appColors.warning.withValues(alpha: 0.65);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: Dimens.cardRadius,
        border: task.blocked
            ? Border.all(color: blockedAccent, width: 1.3)
            : Dimens.hairline,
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
                              style: TextStyle(
                                fontSize: 15,
                                height: 1.25,
                                fontWeight: FontWeight.w700,
                                color: context.appColors.ink,
                              ),
                            ),
                          ),
                          // P4-7: personal daily-focus pin marker.
                          if (task.pinned) ...[
                            const SizedBox(width: 6),
                            Icon(Icons.star_rounded,
                                size: 16, color: context.appColors.warning),
                          ],
                          const SizedBox(width: 8),
                          StatusBadge(task.status, fontSize: 11),
                        ],
                      ),
                      if (showProject && task.projectName.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Icon(Icons.folder_outlined,
                                size: 13, color: context.appColors.faint),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                task.projectName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: context.appColors.muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (task.tags.isNotEmpty) ...[
                        const SizedBox(height: 7),
                        Wrap(
                          spacing: 6,
                          runSpacing: 5,
                          children: [
                            for (final tag in task.tags) TagChip(tag),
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
                                            ? context.appColors.error
                                            : context.appColors.faint),
                                    const SizedBox(width: 3),
                                    Text(
                                      Labels.date(task.dueDate),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: task.overdue
                                            ? context.appColors.error
                                            : context.appColors.muted,
                                        fontWeight: task.overdue
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                if (task.overdue) const OverdueBadge(),
                                if (task.blocked) const BlockedBadge(),
                                if (task.checklistTotal > 0)
                                  ChecklistBadge(
                                    done: task.checklistDone,
                                    total: task.checklistTotal,
                                  ),
                              ],
                            ),
                          ),
                          if (task.assignees.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            _assigneeAvatars(context),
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

  Widget _assigneeAvatars(BuildContext context) {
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
              child: UserAvatar(
                name: shown[shown.length - 1 - i].fullName,
                avatarUrl: shown[shown.length - 1 - i].avatarUrl,
                size: 24,
                borderColor: context.appColors.surface,
              ),
            ),
          if (extra > 0)
            Padding(
              padding: EdgeInsets.only(right: shown.length * 16.0),
              child: Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: context.appColors.indigoSoft,
                  shape: BoxShape.circle,
                  border: Border.all(color: context.appColors.surface, width: 1.5),
                ),
                child: Text(
                  '+$extra',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: context.appColors.primary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

