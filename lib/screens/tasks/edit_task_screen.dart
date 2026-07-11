import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/core/api/api_exception.dart';
import 'package:users/core/util/labels.dart';
import 'package:users/core/util/ui.dart';
import 'package:users/models/project.dart';
import 'package:users/models/task.dart';
import 'package:users/models/user.dart';
import 'package:users/services/project_service.dart';
import 'package:users/services/task_service.dart';
import 'package:users/widgets/user_picker.dart';

/// Manager-only task form. Pass a [Task] to edit (D: flows doc), or a
/// projectId (optional) to create (decision D4).
class EditTaskScreen extends StatefulWidget {
  final Task? task;
  final String? projectId;

  const EditTaskScreen({super.key, this.task, this.projectId});

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen> {
  final _tasks = Get.find<TaskService>();
  final _projects = Get.find<ProjectService>();
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _hoursController;
  String _priority = 'MEDIUM';
  DateTime? _startDate;
  DateTime? _dueDate;
  String? _projectId;
  List<User> _assignees = [];
  List<Project> _projectOptions = [];
  bool _isLoading = false;
  Map<String, String> _serverErrors = {};

  bool get isEdit => widget.task != null;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _titleController = TextEditingController(text: t?.title ?? '');
    _descriptionController = TextEditingController(text: t?.description ?? '');
    _hoursController = TextEditingController(
        text: t?.estimatedHours == null ? '' : '${t!.estimatedHours}');
    _priority = t?.priority ?? 'MEDIUM';
    _startDate = t?.startDate;
    _dueDate = t?.dueDate;
    _projectId = t?.projectId ?? widget.projectId;
    _assignees = List.of(t?.assignees ?? const []);
    if (!isEdit) _loadProjects();
  }

  Future<void> _loadProjects() async {
    try {
      final page = await _projects.list(size: 50, sort: 'name,asc');
      if (mounted) setState(() => _projectOptions = page.items);
    } catch (e) {
      showApiError(e, title: 'Could not load projects');
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  static String _d(DateTime d) => d.toIso8601String().split('T').first;

  Future<void> _pickAssignees() async {
    final picked = await UserPicker.pickMany(
      context,
      initiallySelectedIds: _assignees.map((a) => a.id).toSet(),
      title: 'Assignees',
    );
    if (picked != null) setState(() => _assignees = picked);
  }

  Future<void> _save() async {
    setState(() => _serverErrors = {});
    if (!_formKey.currentState!.validate()) return;
    if (!isEdit && _projectId == null) {
      showApiError(
        ApiException(
            status: 400, code: 'VALIDATION', message: 'Choose a project first'),
        title: 'Missing project',
      );
      return;
    }

    final hoursText = _hoursController.text.trim();
    // tryParse (not parse) so a stray value never throws an uncaught error.
    final estimatedHours = hoursText.isEmpty ? null : double.tryParse(hoursText);
    if (hoursText.isNotEmpty && estimatedHours == null) {
      setState(() => _serverErrors = {'estimatedHours': 'Enter a valid number'});
      _formKey.currentState!.validate();
      return;
    }

    setState(() => _isLoading = true);
    try {
      if (isEdit) {
        await _tasks.update(
          widget.task!.id,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          priority: _priority,
          startDate: _startDate == null ? null : _d(_startDate!),
          dueDate: _dueDate == null ? null : _d(_dueDate!),
          estimatedHours: estimatedHours,
          assigneeIds: _assignees.map((a) => a.id).toList(),
        );
        showSuccess('Task updated.');
      } else {
        await _tasks.create(
          projectId: _projectId!,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          priority: _priority,
          startDate: _startDate == null ? null : _d(_startDate!),
          dueDate: _dueDate == null ? null : _d(_dueDate!),
          estimatedHours: estimatedHours,
          assigneeIds: _assignees.map((a) => a.id).toList(),
        );
        showSuccess('Task created.');
      }
      Get.back();
    } on ApiException catch (e) {
      if (e.isValidation) {
        setState(() => _serverErrors = e.fields);
        _formKey.currentState!.validate();
      } else if (e.isConflict) {
        showApiErrorDialog(e, title: 'Task can no longer be edited');
      } else {
        showApiError(e);
      }
    } catch (e) {
      showApiError(e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Task' : 'New Task')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!isEdit) ...[
                  DropdownButtonFormField<String>(
                    initialValue: _projectOptions
                            .any((p) => p.id == _projectId)
                        ? _projectId
                        : null,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Project'),
                    hint: const Text('Choose a project'),
                    items: [
                      for (final p in _projectOptions)
                        DropdownMenuItem(value: p.id, child: Text(p.name)),
                    ],
                    onChanged: (v) => setState(() => _projectId = v),
                  ),
                  const SizedBox(height: 18),
                ],
                TextFormField(
                  controller: _titleController,
                  validator: (v) {
                    final server = fieldError(_serverErrors, 'title');
                    if (server != null) return server;
                    if (v == null || v.trim().isEmpty) return 'Enter a title';
                    if (v.trim().length < 3) {
                      return 'Title must be at least 3 characters';
                    }
                    return null;
                  },
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 4,
                  validator: (v) => fieldError(_serverErrors, 'description'),
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 18),
                DropdownButtonFormField<String>(
                  initialValue: _priority,
                  decoration: const InputDecoration(labelText: 'Priority'),
                  items: [
                    for (final p in Labels.priorities)
                      DropdownMenuItem(
                          value: p, child: Text(Labels.priority(p))),
                  ],
                  onChanged: (v) => setState(() => _priority = v ?? _priority),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _dateField('Start Date', _startDate,
                          (d) => setState(() => _startDate = d)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _dateField('Due Date', _dueDate,
                          (d) => setState(() => _dueDate = d)),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _hoursController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) {
                    final server =
                        fieldError(_serverErrors, 'estimatedHours');
                    if (server != null) return server;
                    if (v == null || v.trim().isEmpty) return null;
                    final parsed = double.tryParse(v.trim());
                    if (parsed == null || parsed <= 0) {
                      return 'Enter a positive number of hours';
                    }
                    return null;
                  },
                  decoration:
                      const InputDecoration(labelText: 'Estimated Hours'),
                ),
                const SizedBox(height: 18),
                InkWell(
                  onTap: _pickAssignees,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'Assignees'),
                    child: _assignees.isEmpty
                        ? Text('Tap to assign people',
                            style: TextStyle(color: Colors.grey.shade500))
                        : Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final a in _assignees)
                                Chip(
                                  label: Text(a.fullName,
                                      style: const TextStyle(fontSize: 12)),
                                  visualDensity: VisualDensity.compact,
                                  onDeleted: () => setState(
                                      () => _assignees.remove(a)),
                                ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _save,
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : Text(isEdit ? 'Save Changes' : 'Create Task',
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _isLoading ? null : Get.back,
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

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
        child: Text(Labels.date(value), style: const TextStyle(fontSize: 15)),
      ),
    );
  }
}
