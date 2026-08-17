import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/core/util/permissions.dart';
import 'package:users/controllers/auth_controller.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/labels.dart';
import 'package:users/core/util/task_status_transitions.dart';
import 'package:users/core/api/api_exception.dart';
import 'package:users/core/util/ui.dart';
import 'package:users/models/task.dart';
import 'package:users/screens/tasks/sections/activity_section.dart';
import 'package:users/screens/tasks/sections/attachments_section.dart';
import 'package:users/screens/tasks/sections/comments_section.dart';
import 'package:users/screens/tasks/sections/time_section.dart';
import 'package:users/screens/tasks/status_confirmation_sheet.dart';
import 'package:users/services/task_service.dart';
import 'package:users/core/theme/dimens.dart';
import 'package:users/widgets/badges.dart';
import 'package:users/widgets/eyebrow.dart';
import 'package:users/widgets/status_spine.dart';
import 'package:users/widgets/states.dart';

class TaskDetailsScreen extends StatefulWidget {
  final String taskId;

  const TaskDetailsScreen({super.key, required this.taskId});

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen>
    with SingleTickerProviderStateMixin {
  final _service = Get.find<TaskService>();
  final _auth = Get.find<AuthController>();
  late final TabController _tabController;

  Task? _task;
  bool _loading = true;
  bool _changingStatus = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final task = await _service.get(widget.taskId);
      setState(() {
        _task = task;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e;
      });
    }
  }

  bool get _isAssignee =>
      _task?.assignees.any((a) => a.id == _auth.user?.id) ?? false;

  /// Reviewers/cancellers act on any visible task; executors only on their
  /// own assignments (the backend enforces this too — hiding the buttons
  /// avoids guaranteed 403s).
  bool get _canAct =>
      _auth.can(Permissions.taskReview) ||
      _auth.can(Permissions.taskCancel) ||
      (_auth.can(Permissions.taskExecute) && _isAssignee);

  List<String> get _availableTargets {
    if (_task == null || !_canAct) return const [];
    return TaskStatusTransitions.targetsFor(_auth.permissions, _task!.status);
  }

  Future<void> _changeStatus(String target) async {
    final l10n = context.l10n;
    final note = await StatusConfirmationSheet.show(
      context,
      currentStatus: _task!.status,
      targetStatus: target,
    );
    if (note == null) return;

    setState(() => _changingStatus = true);
    try {
      final updated =
          await _service.changeStatus(_task!.id, target, note: note);
      setState(() => _task = updated);
      showSuccess(l10n.taskNowStatus(Labels.status(target)));
    } on ApiException catch (e) {
      // A 409 means the task moved underneath us; a blocking dialog plus a
      // reload refreshes the now-stale action bar.
      if (e.isConflict) {
        await showApiErrorDialog(e, title: l10n.taskAlreadyChanged);
        await _load();
      } else {
        showApiErrorDialog(e, title: l10n.taskStatusChangeFailed);
      }
    } catch (e) {
      showApiErrorDialog(e, title: l10n.taskStatusChangeFailed);
    } finally {
      if (mounted) setState(() => _changingStatus = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = _task;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(context.l10n.taskDetailTitle),
        actions: [
          if (_auth.can(Permissions.taskManage) &&
              task != null &&
              task.status != 'APPROVED' &&
              task.status != 'CANCELLED')
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: context.l10n.taskDetailEditTooltip,
              onPressed: () async {
                await Get.toNamed('/edit-task', arguments: {'task': task});
                _load();
              },
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? ErrorState(error: _error!, onRetry: _load)
              : Column(
                  children: [
                    Expanded(
                      child: NestedScrollView(
                        headerSliverBuilder: (context, _) => [
                          SliverToBoxAdapter(child: _header(task)),
                          SliverPersistentHeader(
                            pinned: true,
                            delegate: _TabBarDelegate(
                              TabBar(
                                controller: _tabController,
                                labelColor: AppColors.primary,
                                unselectedLabelColor: AppColors.muted,
                                indicatorColor: AppColors.primary,
                                indicatorSize: TabBarIndicatorSize.label,
                                labelStyle: const TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 13.5),
                                tabs: [
                                  Tab(text: context.l10n.taskTabComments),
                                  Tab(text: context.l10n.taskTabFiles),
                                  Tab(text: context.l10n.taskTabTime),
                                  Tab(text: context.l10n.taskTabActivity),
                                ],
                              ),
                            ),
                          ),
                        ],
                        body: TabBarView(
                          controller: _tabController,
                          children: [
                            CommentsSection(task: task!),
                            AttachmentsSection(task: task),
                            TimeSection(task: task, onChanged: _load),
                            ActivitySection(taskId: task.id),
                          ],
                        ),
                      ),
                    ),
                    if (_availableTargets.isNotEmpty) _actionBar(),
                  ],
                ),
    );
  }

  Widget _header(Task task) {
    final loggedLabel = task.estimatedHours == null
        ? Labels.hours(task.totalLoggedHours)
        : '${Labels.hours(task.totalLoggedHours)} / ${Labels.hours(task.estimatedHours!)}';
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => Get.toNamed('/project-details',
                arguments: {'projectId': task.projectId}),
            borderRadius: BorderRadius.circular(6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.folder_outlined,
                    size: 14, color: AppColors.primary),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    task.projectName,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            task.title,
            style: Theme.of(context).textTheme.displaySmall,
          ),
          if (task.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(task.description,
                style: Theme.of(context).textTheme.bodyLarge),
          ],
          const SizedBox(height: 18),
          // Signature: where this task sits along its lifecycle.
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(Dimens.radiusMd),
              border: Dimens.hairline,
            ),
            child: StatusSpine(task.status),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _metaCell(context.l10n.commonPriority,
                  child: PriorityBadge(task.priority)),
              _metaCell(
                context.l10n.commonDueDate,
                text: Labels.date(task.dueDate),
                danger: task.overdue,
              ),
              _metaCell(context.l10n.taskLogged, text: loggedLabel),
            ],
          ),
          if (task.assignees.isNotEmpty) ...[
            const SizedBox(height: 16),
            Eyebrow(context.l10n.taskAssignees),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in task.assignees)
                  Container(
                    padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(999),
                      border: Dimens.hairline,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: AppColors.primaryLight,
                          child: Text(
                            a.fullName.isEmpty
                                ? '?'
                                : a.fullName[0].toUpperCase(),
                            style: const TextStyle(
                                fontSize: 11, color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 7),
                        Text(a.fullName,
                            style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.inkSoft)),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _metaCell(String label, {String? text, Widget? child, bool danger = false}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow(label),
          const SizedBox(height: 6),
          child ??
              Row(
                children: [
                  if (danger) ...[
                    const Icon(Icons.warning_amber_rounded,
                        size: 14, color: AppColors.error),
                    const SizedBox(width: 3),
                  ],
                  Flexible(
                    child: Text(
                      text ?? '—',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: danger ? AppColors.error : AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
        ],
      ),
    );
  }

  Widget _actionBar() {
    String label(String target) {
      switch (target) {
        case 'IN_PROGRESS':
          return _task!.status == 'TO_DO'
              ? context.l10n.actionStartTask
              : context.l10n.actionResumeWork;
        case 'IN_REVIEW':
          return context.l10n.actionSubmitReview;
        case 'APPROVED':
          return context.l10n.actionApprove;
        case 'REOPENED':
          return context.l10n.actionReopen;
        case 'CANCELLED':
          return context.l10n.actionCancelTask;
        default:
          return Labels.status(target);
      }
    }

    IconData icon(String target) {
      switch (target) {
        case 'IN_PROGRESS':
          return Icons.play_arrow;
        case 'IN_REVIEW':
          return Icons.send;
        case 'APPROVED':
          return Icons.check;
        case 'REOPENED':
          return Icons.replay;
        case 'CANCELLED':
          return Icons.close;
        default:
          return Icons.swap_horiz;
      }
    }

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            for (final target in _availableTargets) ...[
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: target == 'CANCELLED'
                        ? AppColors.error
                        : Labels.statusColor(target),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed:
                      _changingStatus ? null : () => _changeStatus(target),
                  icon: Icon(icon(target), size: 18),
                  label: Text(
                    label(target),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              if (target != _availableTargets.last) const SizedBox(width: 8),
            ],
          ],
        ),
      ),
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _TabBarDelegate(this.tabBar);

  @override
  Widget build(
          BuildContext context, double shrinkOffset, bool overlapsContent) =>
      Container(color: Colors.white, child: tabBar);

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  bool shouldRebuild(covariant _TabBarDelegate oldDelegate) =>
      tabBar != oldDelegate.tabBar;
}
