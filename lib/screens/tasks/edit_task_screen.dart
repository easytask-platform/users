import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/api/api_exception.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/labels.dart';
import 'package:users/core/util/ui.dart';
import 'package:users/models/project.dart';
import 'package:users/models/tag.dart';
import 'package:users/models/task.dart';
import 'package:users/models/user.dart';
import 'package:users/services/project_service.dart';
import 'package:users/services/tag_service.dart';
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
  final _tagService = Get.find<TagService>();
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
  List<Tag> _tagOptions = [];
  Set<String> _selectedTagIds = {};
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
    _selectedTagIds = (t?.tags ?? const []).map((tag) => tag.id).toSet();
    if (!isEdit) _loadProjects();
    if (_projectId != null) _loadTags(_projectId!);
  }

  Future<void> _loadProjects() async {
    try {
      final page = await _projects.list(size: 50, sort: 'name,asc');
      if (mounted) setState(() => _projectOptions = page.items);
    } catch (e) {
      if (mounted) {
        showApiError(e, title: context.l10n.editTaskLoadProjectsFailed);
      }
    }
  }

  Future<void> _loadTags(String projectId) async {
    try {
      final tags = await _tagService.listForProject(projectId);
      // Ignore stale responses after the project selection changed again.
      if (mounted && _projectId == projectId) {
        setState(() => _tagOptions = tags);
      }
    } catch (_) {
      // The tag chips just stay hidden; the rest of the form still works.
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
      title: context.l10n.taskAssignees,
    );
    if (picked != null) setState(() => _assignees = picked);
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    setState(() => _serverErrors = {});
    if (!_formKey.currentState!.validate()) return;
    if (!isEdit && _projectId == null) {
      showApiError(
        ApiException(
            status: 400,
            code: 'VALIDATION',
            message: l10n.editTaskChooseProject),
        title: l10n.editTaskMissingProject,
      );
      return;
    }

    final hoursText = _hoursController.text.trim();
    // tryParse (not parse) so a stray value never throws an uncaught error.
    final estimatedHours = hoursText.isEmpty ? null : double.tryParse(hoursText);
    if (hoursText.isNotEmpty && estimatedHours == null) {
      setState(() =>
          _serverErrors = {'estimatedHours': l10n.editTaskInvalidNumber});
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
          tagIds: _selectedTagIds.toList(),
        );
        showSuccess(l10n.editTaskUpdated);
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
          tagIds: _selectedTagIds.toList(),
        );
        showSuccess(l10n.editTaskCreated);
      }
      Get.back();
    } on ApiException catch (e) {
      if (e.isValidation) {
        setState(() => _serverErrors = e.fields);
        _formKey.currentState!.validate();
      } else if (e.isConflict) {
        showApiErrorDialog(e, title: l10n.editTaskConflict);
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
      appBar: AppBar(
          title: Text(isEdit
              ? context.l10n.editTaskTitleEdit
              : context.l10n.editTaskTitleNew)),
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
                    decoration:
                        InputDecoration(labelText: context.l10n.commonProject),
                    hint: Text(context.l10n.editTaskProjectHint),
                    items: [
                      for (final p in _projectOptions)
                        DropdownMenuItem(value: p.id, child: Text(p.name)),
                    ],
                    onChanged: (v) => setState(() {
                      _projectId = v;
                      // Tags are project-scoped: previous picks are invalid.
                      _selectedTagIds = {};
                      _tagOptions = [];
                      if (v != null) _loadTags(v);
                    }),
                  ),
                  const SizedBox(height: 18),
                ],
                TextFormField(
                  controller: _titleController,
                  validator: (v) {
                    final server = fieldError(_serverErrors, 'title');
                    if (server != null) return server;
                    if (v == null || v.trim().isEmpty) {
                      return context.l10n.editTaskEnterTitle;
                    }
                    if (v.trim().length < 3) {
                      return context.l10n.editTaskTitleMin;
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                      labelText: context.l10n.editTaskTitleLabel),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 4,
                  validator: (v) => fieldError(_serverErrors, 'description'),
                  decoration: InputDecoration(
                    labelText: context.l10n.commonDescription,
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 18),
                DropdownButtonFormField<String>(
                  initialValue: _priority,
                  decoration:
                      InputDecoration(labelText: context.l10n.commonPriority),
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
                      child: _dateField(context.l10n.commonStartDate,
                          _startDate, (d) => setState(() => _startDate = d)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _dateField(context.l10n.commonDueDate, _dueDate,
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
                      return context.l10n.editTaskHoursPositive;
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                      labelText: context.l10n.editTaskEstimatedHours),
                ),
                const SizedBox(height: 18),
                InkWell(
                  onTap: _pickAssignees,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: InputDecoration(
                        labelText: context.l10n.taskAssignees),
                    child: _assignees.isEmpty
                        ? Text(context.l10n.editTaskTapAssign,
                            style: TextStyle(color: context.appColors.faint))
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
                if (_tagOptions.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  InputDecorator(
                    decoration:
                        InputDecoration(labelText: context.l10n.editTaskTags),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final tag in _tagOptions)
                          FilterChip(
                            label: Text(tag.name,
                                style: TextStyle(
                                    fontSize: 12,
                                    color: tag.toColor(),
                                    fontWeight: FontWeight.w600)),
                            selected: _selectedTagIds.contains(tag.id),
                            selectedColor:
                                tag.toColor().withValues(alpha: 0.18),
                            checkmarkColor: tag.toColor(),
                            visualDensity: VisualDensity.compact,
                            onSelected: (sel) => setState(() => sel
                                ? _selectedTagIds.add(tag.id)
                                : _selectedTagIds.remove(tag.id)),
                          ),
                      ],
                    ),
                  ),
                ],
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
                        : Text(
                            isEdit
                                ? context.l10n.commonSaveChanges
                                : context.l10n.editTaskCreate,
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _isLoading ? null : Get.back,
                  child: Text(context.l10n.commonCancel),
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
