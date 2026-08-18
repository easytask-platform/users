import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/labels.dart';
import 'package:users/models/task.dart';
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
  final Map<String, _ColumnState> _columns = {
    for (final s in Labels.statuses) s: _ColumnState(),
  };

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
            child: col.loading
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
                                  return TaskCard(
                                    task: col.items[i],
                                    onChanged: _loadAll,
                                  );
                                },
                              ),
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}
