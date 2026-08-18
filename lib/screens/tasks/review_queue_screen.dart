import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/labels.dart';
import 'package:users/core/util/ui.dart';
import 'package:users/models/project.dart';
import 'package:users/models/task.dart';
import 'package:users/services/project_service.dart';
import 'package:users/services/task_service.dart';
import 'package:users/widgets/badges.dart';
import 'package:users/widgets/states.dart';
import 'package:users/widgets/user_picker.dart';

/// Manager review queue: IN_REVIEW tasks with approve/reopen straight from
/// the list via the review action sheet.
class ReviewQueueScreen extends StatefulWidget {
  const ReviewQueueScreen({super.key});

  @override
  State<ReviewQueueScreen> createState() => _ReviewQueueScreenState();
}

class _ReviewQueueScreenState extends State<ReviewQueueScreen> {
  final _service = Get.find<TaskService>();
  final _projects = Get.find<ProjectService>();
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounce;

  final List<Task> _items = [];
  List<Project> _projectOptions = [];
  String? _projectId;
  String? _assigneeId;
  String? _assigneeName;
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  int _page = 0;
  Object? _error;

  TaskFilters get _filters => TaskFilters(
        search: _searchController.text.trim(),
        status: 'IN_REVIEW',
        projectId: _projectId,
        assigneeId: _assigneeId,
        sort: 'updatedAt,asc', // oldest submissions first
      );

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >
          _scrollController.position.maxScrollExtent - 300) {
        _loadMore();
      }
    });
    _load();
    _loadProjects();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadProjects() async {
    try {
      final page = await _projects.list(size: 50, sort: 'name,asc');
      if (mounted) setState(() => _projectOptions = page.items);
    } catch (_) {
      // Filter dropdown stays empty; queue itself still works.
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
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
    if (!_hasMore || _loadingMore || _loading) return;
    setState(() => _loadingMore = true);
    try {
      final page = await _service.list(filters: _filters, page: _page + 1);
      setState(() {
        _page += 1;
        _items.addAll(page.items);
        _hasMore = page.hasMore;
      });
    } catch (_) {
      // Non-fatal.
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _review(Task task) async {
    final l10n = context.l10n;
    final action = await _ReviewActionSheet.show(context, task: task);
    if (action == null) return;
    try {
      await _service.changeStatus(task.id, action.status, note: action.note);
      showSuccess(action.status == 'APPROVED'
          ? l10n.reviewApproved(task.title)
          : l10n.reviewReopened(task.title));
      _load();
    } catch (e) {
      showApiErrorDialog(e, title: l10n.reviewActionFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(title: Text(context.l10n.reviewTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchController,
              onChanged: (_) {
                _debounce?.cancel();
                _debounce = Timer(const Duration(milliseconds: 400), _load);
              },
              decoration: InputDecoration(
                hintText: context.l10n.reviewSearchHint,
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _projectOptions
                            .any((p) => p.id == _projectId)
                        ? _projectId
                        : null,
                    isExpanded: true,
                    hint: Text(context.l10n.tasksAnyProject),
                    decoration: const InputDecoration(
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: [
                      DropdownMenuItem<String>(
                          value: null,
                          child: Text(context.l10n.tasksAnyProject)),
                      for (final p in _projectOptions)
                        DropdownMenuItem(value: p.id, child: Text(p.name)),
                    ],
                    onChanged: (v) {
                      setState(() => _projectId = v);
                      _load();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12)),
                    onPressed: () async {
                      final user = await UserPicker.pickOne(context,
                          title: context.l10n.tasksFilterByAssignee);
                      if (user != null) {
                        setState(() {
                          _assigneeId = user.id;
                          _assigneeName = user.fullName;
                        });
                        _load();
                      }
                    },
                    icon: const Icon(Icons.person_search, size: 18),
                    label: Text(
                      _assigneeName ?? context.l10n.reviewAnyAssignee,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (_assigneeId != null)
                  IconButton(
                    icon: const Icon(Icons.clear, size: 18),
                    onPressed: () {
                      setState(() {
                        _assigneeId = null;
                        _assigneeName = null;
                      });
                      _load();
                    },
                  ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? ErrorState(error: _error!, onRetry: _load)
                    : _items.isEmpty
                        ? EmptyState(
                            icon: Icons.task_alt,
                            message: context.l10n.reviewEmpty,
                          )
                        : RefreshIndicator(
                            onRefresh: _load,
                            child: ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.all(16),
                              itemCount:
                                  _items.length + (_loadingMore ? 1 : 0),
                              itemBuilder: (context, i) {
                                if (i >= _items.length) {
                                  return const PaginationLoader();
                                }
                                return _queueCard(_items[i]);
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _queueCard(Task task) {
    return Card(
      color: context.appColors.surface,
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () async {
          await Get.toNamed('/task-details', arguments: {'taskId': task.id});
          _load();
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.title,
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                task.projectName,
                style: TextStyle(fontSize: 12, color: context.appColors.muted),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  PriorityBadge(task.priority),
                  const SizedBox(width: 8),
                  Icon(Icons.event, size: 14, color: context.appColors.faint),
                  const SizedBox(width: 3),
                  Text(
                    context.l10n.projectsDue(Labels.date(task.dueDate)),
                    style:
                        TextStyle(fontSize: 12, color: context.appColors.muted),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      task.assignees.map((a) => a.fullName).join(', '),
                      textAlign: TextAlign.end,
                      style:
                          TextStyle(fontSize: 12, color: context.appColors.muted),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.appColors.statusInReview,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  onPressed: () => _review(task),
                  icon: const Icon(Icons.rate_review_outlined, size: 18),
                  label: Text(context.l10n.reviewButton),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewAction {
  final String status;
  final String? note;

  _ReviewAction(this.status, this.note);
}

/// Review action sheet: task summary + approve / reopen (with note).
class _ReviewActionSheet extends StatefulWidget {
  final Task task;

  const _ReviewActionSheet({required this.task});

  static Future<_ReviewAction?> show(BuildContext context,
      {required Task task}) {
    return showModalBottomSheet<_ReviewAction>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _ReviewActionSheet(task: task),
    );
  }

  @override
  State<_ReviewActionSheet> createState() => _ReviewActionSheetState();
}

class _ReviewActionSheetState extends State<_ReviewActionSheet> {
  final _noteController = TextEditingController();
  String? _noteError;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(task.title,
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
            '${task.projectName} · ${task.assignees.map((a) => a.fullName).join(', ')}',
            style: TextStyle(fontSize: 13, color: context.appColors.muted),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const StatusBadge('IN_REVIEW'),
              const SizedBox(width: 8),
              Text(
                context.l10n
                    .reviewHoursLogged(Labels.hours(task.totalLoggedHours)),
                style: TextStyle(fontSize: 12, color: context.appColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _noteController,
            maxLines: 2,
            onChanged: (_) {
              if (_noteError != null) setState(() => _noteError = null);
            },
            decoration: InputDecoration(
              labelText: context.l10n.reviewNoteLabel,
              hintText: context.l10n.reviewNoteHint,
              errorText: _noteError,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.appColors.statusReopened,
                    side: BorderSide(color: context.appColors.statusReopened),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () {
                    final note = _noteController.text.trim();
                    if (note.isEmpty) {
                      setState(
                          () => _noteError = context.l10n.reviewNoteRequired);
                      return;
                    }
                    Navigator.of(context).pop(_ReviewAction('REOPENED', note));
                  },
                  icon: const Icon(Icons.replay, size: 18),
                  label: Text(context.l10n.actionReopen),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.appColors.statusApproved,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () => Navigator.of(context).pop(_ReviewAction(
                      'APPROVED',
                      _noteController.text.trim().isEmpty
                          ? null
                          : _noteController.text.trim())),
                  icon: const Icon(Icons.check, size: 18),
                  label: Text(context.l10n.actionApprove),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.l10n.commonCancel),
          ),
        ],
      ),
    );
  }
}
