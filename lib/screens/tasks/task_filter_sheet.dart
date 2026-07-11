import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/core/util/permissions.dart';
import 'package:users/controllers/auth_controller.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/labels.dart';
import 'package:users/models/project.dart';
import 'package:users/services/project_service.dart';
import 'package:users/services/task_service.dart';
import 'package:users/widgets/user_picker.dart';

/// Bottom sheet editing a [TaskFilters]. Status/priority are single-select
/// because the backend takes one value per request. Returns the new filters
/// on Apply, or null when dismissed.
class TaskFilterSheet extends StatefulWidget {
  final TaskFilters filters;

  /// Hidden when browsing inside a fixed project.
  final bool showProjectField;

  const TaskFilterSheet({
    super.key,
    required this.filters,
    this.showProjectField = true,
  });

  static Future<TaskFilters?> show(
    BuildContext context, {
    required TaskFilters filters,
    bool showProjectField = true,
  }) {
    return showModalBottomSheet<TaskFilters>(
      context: context,
      isScrollControlled: true,
      builder: (context) => TaskFilterSheet(
        filters: filters.copy(),
        showProjectField: showProjectField,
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

  List<Project> _projectOptions = [];
  String? _assigneeName;

  @override
  void initState() {
    super.initState();
    _filters = widget.filters;
    if (widget.showProjectField) _loadProjects();
  }

  Future<void> _loadProjects() async {
    try {
      final page = await _projects.list(size: 50, sort: 'name,asc');
      if (mounted) setState(() => _projectOptions = page.items);
    } catch (_) {
      // The dropdown just stays empty; other filters still work.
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
                const Expanded(
                  child: Text('Filters',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                ),
                TextButton(
                  onPressed: () =>
                      Navigator.of(context).pop(TaskFilters(sort: _filters.sort)),
                  child: const Text('Clear all'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _label('Status'),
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
            _label('Priority'),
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
              _label('Project'),
              DropdownButtonFormField<String>(
                initialValue: _projectOptions
                        .any((p) => p.id == _filters.projectId)
                    ? _filters.projectId
                    : null,
                isExpanded: true,
                hint: const Text('Any project'),
                items: [
                  const DropdownMenuItem<String>(
                      value: null, child: Text('Any project')),
                  for (final p in _projectOptions)
                    DropdownMenuItem(value: p.id, child: Text(p.name)),
                ],
                onChanged: (v) => setState(() => _filters.projectId = v),
              ),
            ],
            if (_auth.can(Permissions.userRead)) ...[
              const SizedBox(height: 16),
              _label('Assignee'),
              InkWell(
                onTap: () async {
                  final user = await UserPicker.pickOne(context,
                      title: 'Filter by assignee');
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
                              ? 'Anyone'
                              : (_assigneeName ?? 'Selected user'),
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
            _label('Due date'),
            Row(
              children: [
                Expanded(
                  child: _dateField('From', _filters.dueFrom, (d) {
                    setState(() => _filters.dueFrom = d);
                  }),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _dateField('To', _filters.dueTo, (d) {
                    setState(() => _filters.dueTo = d);
                  }),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Overdue only'),
              value: _filters.overdue == true,
              activeThumbColor: AppColors.primary,
              onChanged: (v) =>
                  setState(() => _filters.overdue = v ? true : null),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(_filters),
                child: const Text('Apply Filters',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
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
                fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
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
