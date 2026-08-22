import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/core/util/permissions.dart';
import 'package:users/controllers/auth_controller.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/labels.dart';
import 'package:users/models/project.dart';
import 'package:users/models/tag.dart';
import 'package:users/services/project_service.dart';
import 'package:users/services/tag_service.dart';
import 'package:users/services/task_service.dart';
import 'package:users/widgets/user_picker.dart';

/// Bottom sheet editing a [TaskFilters]. Status/priority are single-select
/// because the backend takes one value per request. Returns the new filters
/// on Apply, or null when dismissed.
class TaskFilterSheet extends StatefulWidget {
  final TaskFilters filters;

  /// Hidden when browsing inside a fixed project.
  final bool showProjectField;

  /// Employees are scoped to their own tasks, so the assignee field is hidden.
  final bool isEmployee;

  const TaskFilterSheet({
    super.key,
    required this.filters,
    this.showProjectField = true,
    this.isEmployee = false,
  });

  static Future<TaskFilters?> show(
    BuildContext context, {
    required TaskFilters filters,
    bool showProjectField = true,
    bool isEmployee = false,
  }) {
    return showModalBottomSheet<TaskFilters>(
      context: context,
      isScrollControlled: true,
      builder: (context) => TaskFilterSheet(
        filters: filters.copy(),
        showProjectField: showProjectField,
        isEmployee: isEmployee,
      ),
    );
  }

  @override
  State<TaskFilterSheet> createState() => _TaskFilterSheetState();
}

class _TaskFilterSheetState extends State<TaskFilterSheet> {
  late TaskFilters _filters;
  final _auth = Get.find<AuthController>();
  final _projects = Get.find<ProjectService>();
  final _tags = Get.find<TagService>();

  List<Project> _projectOptions = [];
  List<Tag> _tagOptions = [];
  String? _assigneeName;

  @override
  void initState() {
    super.initState();
    _filters = widget.filters;
    if (widget.showProjectField) _loadProjects();
    // Tags are project-scoped (D32): only load once a project is chosen.
    if (_filters.projectId != null) _loadTags(_filters.projectId!);
  }

  Future<void> _loadProjects() async {
    try {
      final page = await _projects.list(size: 50, sort: 'name,asc');
      if (mounted) setState(() => _projectOptions = page.items);
    } catch (_) {
      // The dropdown just stays empty; other filters still work.
    }
  }

  Future<void> _loadTags(String projectId) async {
    try {
      final tags = await _tags.listForProject(projectId);
      // Ignore stale responses after the project selection changed again.
      if (mounted && _filters.projectId == projectId) {
        setState(() => _tagOptions = tags);
      }
    } catch (_) {
      // The tag section just stays empty; other filters still work.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        builder: (context, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(context.l10n.tasksFilters,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700)),
                ),
                TextButton(
                  onPressed: () =>
                      Navigator.of(context).pop(TaskFilters(sort: _filters.sort)),
                  child: Text(context.l10n.tasksClearAll),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _label(context.l10n.commonStatus),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final s in Labels.statuses)
                  ChoiceChip(
                    label: Text(Labels.status(s)),
                    selected: _filters.status == s,
                    selectedColor:
                        Labels.statusColor(s).withValues(alpha: 0.2),
                    onSelected: (sel) =>
                        setState(() => _filters.status = sel ? s : null),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            _label(context.l10n.commonPriority),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final p in Labels.priorities)
                  ChoiceChip(
                    label: Text(Labels.priority(p)),
                    selected: _filters.priority == p,
                    selectedColor:
                        Labels.priorityColor(p).withValues(alpha: 0.2),
                    onSelected: (sel) =>
                        setState(() => _filters.priority = sel ? p : null),
                  ),
              ],
            ),
            if (widget.showProjectField) ...[
              const SizedBox(height: 16),
              _label(context.l10n.commonProject),
              DropdownButtonFormField<String>(
                initialValue: _projectOptions
                        .any((p) => p.id == _filters.projectId)
                    ? _filters.projectId
                    : null,
                isExpanded: true,
                hint: Text(context.l10n.tasksAnyProject),
                items: [
                  DropdownMenuItem<String>(
                      value: null, child: Text(context.l10n.tasksAnyProject)),
                  for (final p in _projectOptions)
                    DropdownMenuItem(value: p.id, child: Text(p.name)),
                ],
                onChanged: (v) => setState(() {
                  _filters.projectId = v;
                  // Tag choices belong to the previous project — reset them.
                  _filters.tagId = null;
                  _tagOptions = [];
                  if (v != null) _loadTags(v);
                }),
              ),
            ],
            if (_filters.projectId != null && _tagOptions.isNotEmpty) ...[
              const SizedBox(height: 16),
              _label(context.l10n.tasksTag),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  ChoiceChip(
                    label: Text(context.l10n.tasksAllTags),
                    selected: _filters.tagId == null,
                    onSelected: (_) =>
                        setState(() => _filters.tagId = null),
                  ),
                  for (final tag in _tagOptions)
                    ChoiceChip(
                      label: Text(tag.name),
                      selected: _filters.tagId == tag.id,
                      selectedColor: tag.toColor().withValues(alpha: 0.2),
                      onSelected: (sel) => setState(
                          () => _filters.tagId = sel ? tag.id : null),
                    ),
                ],
              ),
            ],
            if (!widget.isEmployee && _auth.can(Permissions.userRead)) ...[
              const SizedBox(height: 16),
              _label(context.l10n.tasksAssignee),
              InkWell(
                onTap: () async {
                  final user = await UserPicker.pickOne(context,
                      title: context.l10n.tasksFilterByAssignee);
                  if (user != null) {
                    setState(() {
                      _filters.assigneeId = user.id;
                      _assigneeName = user.fullName;
                    });
                  }
                },
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: const InputDecoration(),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _filters.assigneeId == null
                              ? context.l10n.tasksAnyone
                              : (_assigneeName ??
                                  context.l10n.tasksSelectedUser),
                        ),
                      ),
                      if (_filters.assigneeId != null)
                        GestureDetector(
                          onTap: () => setState(() {
                            _filters.assigneeId = null;
                            _assigneeName = null;
                          }),
                          child: const Icon(Icons.clear, size: 18),
                        ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            _label(context.l10n.commonDueDate),
            Row(
              children: [
                Expanded(
                  child: _dateField(context.l10n.commonFrom, _filters.dueFrom,
                      (d) {
                    setState(() => _filters.dueFrom = d);
                  }),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _dateField(context.l10n.commonTo, _filters.dueTo, (d) {
                    setState(() => _filters.dueTo = d);
                  }),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.l10n.tasksOverdueOnly),
              value: _filters.overdue == true,
              activeThumbColor: context.appColors.primary,
              onChanged: (v) =>
                  setState(() => _filters.overdue = v ? true : null),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(_filters),
                child: Text(context.l10n.tasksApplyFilters,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: TextStyle(
                fontWeight: FontWeight.w600, color: context.appColors.inkSoft)),
      );

  Widget _dateField(
      String label, DateTime? value, ValueChanged<DateTime?> onChanged) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: value ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2035),
        );
        if (picked != null) onChanged(picked);
      },
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Row(
          children: [
            Expanded(child: Text(Labels.date(value))),
            if (value != null)
              GestureDetector(
                onTap: () => onChanged(null),
                child: const Icon(Icons.clear, size: 18),
              ),
          ],
        ),
      ),
    );
  }
}
