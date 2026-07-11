import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/core/api/api_exception.dart';
import 'package:users/core/util/labels.dart';
import 'package:users/core/util/ui.dart';
import 'package:users/models/project.dart';
import 'package:users/services/project_service.dart';

/// Manager-only create/edit project form (decision D3).
/// Pass a [Project] to edit; null creates a new one.
class EditProjectScreen extends StatefulWidget {
  final Project? project;

  const EditProjectScreen({super.key, this.project});

  @override
  State<EditProjectScreen> createState() => _EditProjectScreenState();
}

class _EditProjectScreenState extends State<EditProjectScreen> {
  final _service = Get.find<ProjectService>();
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late String _status;
  DateTime? _startDate;
  DateTime? _dueDate;
  bool _isLoading = false;
  Map<String, String> _serverErrors = {};

  bool get isEdit => widget.project != null;

  @override
  void initState() {
    super.initState();
    final p = widget.project;
    _nameController = TextEditingController(text: p?.name ?? '');
    _descriptionController = TextEditingController(text: p?.description ?? '');
    _status = p?.status ?? 'PLANNED';
    _startDate = p?.startDate;
    _dueDate = p?.dueDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  static String _d(DateTime d) => d.toIso8601String().split('T').first;

  Future<void> _save() async {
    setState(() => _serverErrors = {});
    if (!_formKey.currentState!.validate()) return;
    if (_startDate != null && _dueDate != null && _dueDate!.isBefore(_startDate!)) {
      showApiError(
        ApiException(
            status: 400,
            code: 'VALIDATION',
            message: 'Due date must be after the start date'),
        title: 'Check the dates',
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      if (isEdit) {
        await _service.update(
          widget.project!.id,
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          status: _status,
          startDate: _startDate == null ? null : _d(_startDate!),
          dueDate: _dueDate == null ? null : _d(_dueDate!),
        );
        showSuccess('Project updated.');
      } else {
        await _service.create(
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          status: _status,
          startDate: _startDate == null ? null : _d(_startDate!),
          dueDate: _dueDate == null ? null : _d(_dueDate!),
        );
        showSuccess('Project created.');
      }
      Get.back();
    } on ApiException catch (e) {
      if (e.isValidation) {
        setState(() => _serverErrors = e.fields);
        _formKey.currentState!.validate();
      } else {
        showApiError(e);
      }
    } catch (e) {
      showApiError(e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickDate({required bool start}) async {
    final initial = (start ? _startDate : _dueDate) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => start ? _startDate = picked : _dueDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Project' : 'New Project')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  validator: (v) {
                    final server = fieldError(_serverErrors, 'name');
                    if (server != null) return server;
                    return v == null || v.trim().isEmpty
                        ? 'Enter a project name'
                        : null;
                  },
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    hintText: 'Project name',
                  ),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 4,
                  validator: (v) => fieldError(_serverErrors, 'description'),
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'What is this project about?',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 18),
                DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: [
                    for (final s in Labels.projectStatuses)
                      DropdownMenuItem(
                          value: s, child: Text(Labels.projectStatus(s))),
                  ],
                  onChanged: (v) => setState(() => _status = v ?? _status),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _dateField(
                        label: 'Start Date',
                        value: _startDate,
                        onTap: () => _pickDate(start: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _dateField(
                        label: 'Due Date',
                        value: _dueDate,
                        onTap: () => _pickDate(start: false),
                      ),
                    ),
                  ],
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
                        : Text(isEdit ? 'Save Changes' : 'Create Project',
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

  Widget _dateField({
    required String label,
    required DateTime? value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text(
          Labels.date(value),
          style: const TextStyle(fontSize: 15),
        ),
      ),
    );
  }
}
