import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/controllers/auth_controller.dart';
import 'package:users/core/api/api_exception.dart';
import 'package:users/core/util/permissions.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/ui.dart';
import 'package:users/models/saved_filter.dart';
import 'package:users/models/task.dart';
import 'package:users/screens/tasks/task_calendar_view.dart';
import 'package:users/screens/tasks/task_filter_sheet.dart';
import 'package:users/screens/tasks/task_kanban_view.dart';
import 'package:users/services/saved_filter_service.dart';
import 'package:users/services/task_service.dart';
import 'package:users/widgets/states.dart';
import 'package:users/widgets/task_card.dart';

enum TaskViewMode { list, kanban, calendar }

/// Task browsing hub: list / kanban / calendar with shared filters.
/// Route arguments (all optional): projectId, status, assigneeId,
/// assigneeName, mine (bool), overdue (bool), view ('list'|'kanban'|'calendar').
class TasksBrowseScreen extends StatefulWidget {
  /// True when pushed as a standalone route (reads Get.arguments and
  /// shows a back button); false when hosted as the shell tab.
  final bool standalone;

  const TasksBrowseScreen({super.key, this.standalone = false});

  @override
  State<TasksBrowseScreen> createState() => _TasksBrowseScreenState();
}

class _TasksBrowseScreenState extends State<TasksBrowseScreen> {
  final _service = Get.find<TaskService>();
  final _savedFilterService = Get.find<SavedFilterService>();
  final _auth = Get.find<AuthController>();
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounce;

  TaskViewMode _view = TaskViewMode.list;
  TaskFilters _filters = TaskFilters(sort: 'dueDate,asc');
  bool _fixedProject = false;
  String? _contextLabel;

  /// Employees may only ever see their own tasks; the assignee filter is
  /// hidden for them and any foreign assigneeId is overridden with their id.
  bool get _isEmployee => _auth.role == 'EMPLOYEE';

  final List<Task> _items = [];
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  int _page = 0;
  Object? _error;

  // P4-8 (D42): the caller's saved quick filters.
  List<SavedFilter> _savedFilters = [];

  @override
  void initState() {
    super.initState();
    _applyArguments();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >
          _scrollController.position.maxScrollExtent - 300) {
        _loadMore();
      }
    });
    _load();
    _loadSavedFilters();
  }

  Future<void> _loadSavedFilters() async {
    try {
      final filters = await _savedFilterService.list();
      if (mounted) setState(() => _savedFilters = filters);
    } catch (_) {
      // Non-fatal: the quick-filter bar just stays empty.
    }
  }

  void _applySaved(SavedFilter saved) {
    final applied = TaskFilters.fromSavedMap(
      saved.filters,
      fallbackSort: _filters.sort,
    );
    if (_fixedProject) applied.projectId = _filters.projectId;
    _searchController.text = applied.search ?? '';
    setState(() => _filters = applied);
    _load();
  }

  Future<void> _saveCurrentFilter() async {
    final l10n = context.l10n;
    _filters.search = _searchController.text.trim();
    final name = await _promptFilterName();
    if (name == null || name.trim().isEmpty) return;
    try {
      final saved = await _savedFilterService.create(
        name: name.trim(),
        filters: _filters.toSavedMap(),
      );
      if (!mounted) return;
      setState(() => _savedFilters = [saved, ..._savedFilters]);
      showSuccess(l10n.savedFiltersSaved);
    } catch (e) {
      showApiError(e, title: l10n.savedFiltersSaveFailed);
    }
  }

  Future<String?> _promptFilterName() {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.savedFiltersSaveCurrent),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 50,
          decoration: InputDecoration(
            labelText: context.l10n.savedFiltersName,
            hintText: context.l10n.savedFiltersNameHint,
          ),
          onSubmitted: (v) => Navigator.of(context).pop(v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.l10n.commonCancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text(context.l10n.commonSave),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteSaved(SavedFilter saved) async {
    final l10n = context.l10n;
    final confirmed = await confirmAction(
      title: l10n.savedFiltersDeleteTitle,
      message: l10n.savedFiltersDeleteConfirm(saved.name),
      confirmLabel: l10n.commonDelete,
      destructive: true,
    );
    if (!confirmed) return;
    try {
      await _savedFilterService.delete(saved.id);
      if (!mounted) return;
      setState(() =>
          _savedFilters = _savedFilters.where((f) => f.id != saved.id).toList());
      showSuccess(l10n.savedFiltersDeleted);
    } catch (e) {
      showApiError(e, title: l10n.commonError);
    }
  }

  void _applyArguments() {
    // Employees are always scoped to their own tasks, regardless of args.
    if (_isEmployee) _filters.assigneeId = _auth.user?.id;

    final args = widget.standalone ? Get.arguments : null;
    if (args is! Map) return;
    _filters.projectId = args['projectId'] as String?;
    _fixedProject = _filters.projectId != null;
    _filters.status = args['status'] as String?;
    if (args['mine'] == true) _filters.assigneeId = _auth.user?.id;
    if (args['assigneeId'] != null) {
      if (_isEmployee && args['assigneeId'] != _auth.user?.id) {
        // Deep-linked to someone else's tasks — deny and stay on our own.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          showApiError(
            ApiException(
              status: 403,
              code: 'FORBIDDEN',
              message: context.l10n.tasksOwnTasksOnly,
            ),
            title: context.l10n.tasksPermissionDenied,
          );
        });
      } else {
        _filters.assigneeId = args['assigneeId'] as String;
        _contextLabel = args['assigneeName'] as String?;
      }
    }
    if (args['overdue'] == true) _filters.overdue = true;
    switch (args['view']) {
      case 'kanban':
        _view = TaskViewMode.kanban;
      case 'calendar':
        _view = TaskViewMode.calendar;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _filters.search = _searchController.text.trim();
      final page = await _service.list(filters: _filters, page: 0);
      setState(() {
        _items
          ..clear()
          ..addAll(page.items);
        _page = 0;
        _hasMore = page.hasMore;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e;
      });
    }
  }

  Future<void> _loadMore() async {
    if (!_hasMore || _loadingMore || _loading || _view != TaskViewMode.list) {
      return;
    }
    setState(() => _loadingMore = true);
    try {
      final page = await _service.list(filters: _filters, page: _page + 1);
      setState(() {
        _page += 1;
        _items.addAll(page.items);
        _hasMore = page.hasMore;
      });
    } catch (_) {
      // Non-fatal; pull-to-refresh recovers.
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _openFilters() async {
    final updated = await TaskFilterSheet.show(
      context,
      filters: _filters,
      showProjectField: !_fixedProject,
      isEmployee: _isEmployee,
    );
    if (updated != null) {
      if (_fixedProject) updated.projectId = _filters.projectId;
      // The sheet hides the assignee field for employees; re-pin it to self
      // so a cleared/edited filter can never widen their scope.
      if (_isEmployee) updated.assigneeId = _auth.user?.id;
      setState(() => _filters = updated);
      _load();
    }
  }

  /// P4-8 (D42, AF-14): horizontal quick-filter bar — tap a saved chip to
  /// apply it, long-press to delete, plus a "save current" chip when any
  /// filter is active. Hidden entirely when there is nothing to show.
  Widget _quickFilterBar() {
    final canSave = !_filters.isEmpty;
    if (_savedFilters.isEmpty && !canSave) return const SizedBox.shrink();
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        children: [
          for (final saved in _savedFilters)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: InputChip(
                label: Text(saved.name),
                avatar: Icon(Icons.bookmark_outline,
                    size: 16, color: context.appColors.primary),
                onPressed: () => _applySaved(saved),
                onDeleted: () => _deleteSaved(saved),
                deleteIconBoxConstraints:
                    const BoxConstraints(minWidth: 22, minHeight: 22),
              ),
            ),
          if (canSave)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ActionChip(
                label: Text(context.l10n.savedFiltersSaveCurrent),
                avatar: Icon(Icons.bookmark_add_outlined,
                    size: 16, color: context.appColors.primary),
                onPressed: _saveCurrentFilter,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appColors.background,
      floatingActionButton: _auth.can(Permissions.taskManage)
          ? FloatingActionButton.extended(
              heroTag: 'fab_tasks',
              backgroundColor: context.appColors.primary,
              foregroundColor: Colors.white,
              onPressed: () async {
                await Get.toNamed('/add-task',
                    arguments: {'projectId': _filters.projectId});
                _load();
              },
              icon: const Icon(Icons.add),
              label: Text(context.l10n.tasksNewTask),
            )
          : null,
      appBar: AppBar(
        title: Text(_contextLabel == null
            ? context.l10n.navTasks
            : context.l10n.tasksOfUser(_contextLabel!)),
        automaticallyImplyLeading: widget.standalone,
        actions: [
          IconButton(
            tooltip: context.l10n.tasksFilters,
            onPressed: _openFilters,
            icon: Badge(
              isLabelVisible: _filters.activeCount > 0,
              label: Text('${_filters.activeCount}'),
              child: const Icon(Icons.filter_list),
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            tooltip: context.l10n.commonSort,
            onSelected: (value) {
              setState(() => _filters.sort = value);
              _load();
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                  value: 'dueDate,asc',
                  child: Text(context.l10n.sortDueDateAsc)),
              PopupMenuItem(
                  value: 'dueDate,desc',
                  child: Text(context.l10n.sortDueDateDesc)),
              PopupMenuItem(
                  value: 'priority,desc',
                  child: Text(context.l10n.commonPriority)),
              PopupMenuItem(
                  value: 'status,asc', child: Text(context.l10n.commonStatus)),
              PopupMenuItem(
                  value: 'createdAt,desc',
                  child: Text(context.l10n.sortNewest)),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          _quickFilterBar(),
          if (_view != TaskViewMode.kanban)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: TextField(
                controller: _searchController,
                onChanged: (_) {
                  _debounce?.cancel();
                  _debounce =
                      Timer(const Duration(milliseconds: 400), _load);
                },
                decoration: InputDecoration(
                  hintText: context.l10n.tasksSearchHint,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            _load();
                          },
                        ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: SegmentedButton<TaskViewMode>(
              segments: [
                ButtonSegment(
                  value: TaskViewMode.list,
                  icon: const Icon(Icons.list),
                  label: Text(context.l10n.viewList),
                ),
                ButtonSegment(
                  value: TaskViewMode.kanban,
                  icon: const Icon(Icons.view_kanban_outlined),
                  label: Text(context.l10n.viewKanban),
                ),
                ButtonSegment(
                  value: TaskViewMode.calendar,
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(context.l10n.viewCalendar),
                ),
              ],
              selected: {_view},
              onSelectionChanged: (selection) =>
                  setState(() => _view = selection.first),
              style: ButtonStyle(
                visualDensity: VisualDensity.compact,
                backgroundColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? context.appColors.primary.withValues(alpha: 0.12)
                      : null,
                ),
              ),
            ),
          ),
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _body() {
    switch (_view) {
      case TaskViewMode.kanban:
        // The kanban board drives its own per-status queries; the shared
        // status filter would be redundant there.
        final kanbanFilters = _filters.copy()..status = null;
        return TaskKanbanView(filters: kanbanFilters);
      case TaskViewMode.calendar:
        return TaskCalendarView(filters: _filters);
      case TaskViewMode.list:
        return _listView();
    }
  }

  Widget _listView() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return ErrorState(error: _error!, onRetry: _load);
    if (_items.isEmpty) {
      return EmptyState(
        icon: Icons.task_alt,
        message: context.l10n.tasksEmptyFiltered,
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        itemCount: _items.length + (_loadingMore ? 1 : 0),
        itemBuilder: (context, i) {
          if (i >= _items.length) return const PaginationLoader();
          return TaskCard(
            task: _items[i],
            showProject: !_fixedProject,
            onChanged: _load,
          );
        },
      ),
    );
  }
}
