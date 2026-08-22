import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/controllers/auth_controller.dart';
import 'package:users/core/api/api_exception.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/labels.dart';
import 'package:users/core/util/permissions.dart';
import 'package:users/core/util/task_status_transitions.dart';
import 'package:users/models/task.dart';
import 'package:users/screens/tasks/status_confirmation_sheet.dart';
import 'package:users/services/task_service.dart';
import 'package:users/core/util/ui.dart';
import 'package:users/widgets/states.dart';
import 'package:users/widgets/task_card.dart';

/// Kanban board: one horizontally-scrolling column per task status, each
/// column independently paginated (one GET /tasks?status=X per column, since
/// the backend accepts a single status per request).
class TaskKanbanView extends StatefulWidget {
  final TaskFilters filters;

  const TaskKanbanView({super.key, required this.filters});

  @override
  State<TaskKanbanView> createState() => _TaskKanbanViewState();
}

class _ColumnState {
  final List<Task> items = [];
  int page = 0;
  int totalItems = 0;
  bool hasMore = true;
  bool loading = true;
  bool loadingMore = false;
  Object? error;
}

class _TaskKanbanViewState extends State<TaskKanbanView> {
  final _service = Get.find<TaskService>();
  final _auth = Get.find<AuthController>();
  final Map<String, _ColumnState> _columns = {
    for (final s in Labels.statuses) s: _ColumnState(),
  };

  /// Mirrors [task_details]'s `_canAct`: review/cancel are role-wide, while
  /// execute only counts when the user is an assignee of that specific task.
  bool _canActOn(Task task) {
    final isAssignee = task.assignees.any((a) => a.id == _auth.user?.id);
    return _auth.can(Permissions.taskReview) ||
        _auth.can(Permissions.taskCancel) ||
        (_auth.can(Permissions.taskExecute) && isAssignee);
  }

  bool _canDrop(Task task, String target) =>
      task.status != target &&
      _canActOn(task) &&
      TaskStatusTransitions.isAllowed(_auth.permissions, task.status, target);

  /// Drag-drop status change. Runs the same confirmation sheet as the detail
  /// screen, optimistically moves the card, and resyncs on any failure so a
  /// rejected transition (e.g. 409, illegal move) snaps the card back.
  Future<void> _moveTask(Task task, String from, String to) async {
    final l10n = context.l10n;
    final note = await StatusConfirmationSheet.show(
      context,
      currentStatus: from,
      targetStatus: to,
    );
    if (note == null) return; // Dismissed — leave the card where it was.

    final fromCol = _columns[from]!;
    final toCol = _columns[to]!;
    final index = fromCol.items.indexWhere((t) => t.id == task.id);
    if (index == -1) return;

    setState(() {
      fromCol.items.removeAt(index);
      if (fromCol.totalItems > 0) fromCol.totalItems -= 1;
      toCol.items.insert(0, task);
      toCol.totalItems += 1;
    });

    try {
      final updated = await _service.changeStatus(task.id, to, note: note);
      if (!mounted) return;
      setState(() {
        final i = toCol.items.indexWhere((t) => t.id == task.id);
        if (i != -1) toCol.items[i] = updated;
      });
      showSuccess(l10n.taskNowStatus(Labels.status(to)));
    } on ApiException catch (e) {
      if (e.isConflict) {
        await showApiErrorDialog(e, title: l10n.taskAlreadyChanged);
      } else {
        showApiErrorDialog(e, title: l10n.taskStatusChangeFailed);
      }
      await _loadAll(); // Resync = revert the optimistic move.
    } catch (e) {
      showApiErrorDialog(e, title: l10n.taskStatusChangeFailed);
      await _loadAll();
    }
  }

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void didUpdateWidget(TaskKanbanView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filters.toQuery().toString() !=
        widget.filters.toQuery().toString()) {
      _loadAll();
    }
  }

  Future<void> _loadAll() async {
    for (final s in Labels.statuses) {
      _loadColumn(s);
    }
  }

  Future<void> _loadColumn(String status, {bool append = false}) async {
    final col = _columns[status]!;
    if (append) {
      if (!col.hasMore || col.loadingMore) return;
      setState(() => col.loadingMore = true);
    } else {
      setState(() {
        col.loading = true;
        col.error = null;
      });
    }
    try {
      final filters = widget.filters.copy()..status = status;
      final page =
          await _service.list(filters: filters, page: append ? col.page + 1 : 0);
      setState(() {
        if (append) {
          col.page += 1;
          col.items.addAll(page.items);
        } else {
          col.page = 0;
          col.items
            ..clear()
            ..addAll(page.items);
        }
        col.totalItems = page.totalItems;
        col.hasMore = page.hasMore;
        col.loading = false;
        col.loadingMore = false;
      });
    } catch (e) {
      setState(() {
        col.loading = false;
        col.loadingMore = false;
        if (!append) col.error = e;
      });
      // Append failures kept the loaded cards; tell the user rather than
      // silently dropping the loader.
      if (append && mounted) {
        showApiError(e, title: context.l10n.kanbanLoadMoreFailed);
      }
    }
  }

  /// A card the user may move is wrapped in a long-press draggable; cards they
  /// can't act on stay plain so the board still scrolls under them.
  Widget _draggableCard(Task task) {
    final card = TaskCard(task: task, onChanged: _loadAll);
    if (!_canActOn(task)) return card;
    return LongPressDraggable<Task>(
      data: task,
      hapticFeedbackOnStart: true,
      feedback: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: 268,
          child: Opacity(opacity: 0.9, child: TaskCard(task: task)),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.4, child: card),
      child: card,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(12),
      children: [
        for (final status in Labels.statuses) _column(status),
      ],
    );
  }

  Widget _column(String status) {
    final col = _columns[status]!;
    final color = Labels.statusColor(status);
    return Container(
      width: 290,
      margin: const EdgeInsetsDirectional.only(end: 12),
      decoration: BoxDecoration(
        color: context.appColors.fieldFill,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(14)),
            ),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration:
                      BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    Labels.status(status),
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${col.totalItems}',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: DragTarget<Task>(
              onWillAcceptWithDetails: (d) => _canDrop(d.data, status),
              onAcceptWithDetails: (d) =>
                  _moveTask(d.data, d.data.status, status),
              builder: (context, candidate, rejected) {
                final highlight = candidate.isNotEmpty;
                final content = col.loading
                    ? const Center(child: CircularProgressIndicator())
                    : col.error != null
                        ? ErrorState(
                            error: col.error!,
                            onRetry: () => _loadColumn(status),
                          )
                        : col.items.isEmpty
                            ? EmptyState(
                                icon: Icons.check_box_outline_blank,
                                message: context.l10n
                                    .kanbanEmptyColumn(Labels.status(status)),
                              )
                            : NotificationListener<ScrollNotification>(
                                onNotification: (n) {
                                  if (n.metrics.pixels >
                                      n.metrics.maxScrollExtent - 200) {
                                    _loadColumn(status, append: true);
                                  }
                                  return false;
                                },
                                child: RefreshIndicator(
                                  onRefresh: () => _loadColumn(status),
                                  child: ListView.builder(
                                    padding: const EdgeInsets.all(10),
                                    itemCount: col.items.length +
                                        (col.loadingMore ? 1 : 0),
                                    itemBuilder: (context, i) {
                                      if (i >= col.items.length) {
                                        return const PaginationLoader();
                                      }
                                      return _draggableCard(col.items[i]);
                                    },
                                  ),
                                ),
                              );
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  decoration: BoxDecoration(
                    color: highlight
                        ? color.withValues(alpha: 0.08)
                        : Colors.transparent,
                    borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(14)),
                    border: Border.all(
                      color: highlight ? color : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: content,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
