import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/core/util/permissions.dart';
import 'package:users/controllers/auth_controller.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/labels.dart';
import 'package:users/core/util/ui.dart';
import 'package:users/models/project.dart';
import 'package:users/models/user.dart';
import 'package:users/services/project_service.dart';
import 'package:users/widgets/states.dart';
import 'package:users/widgets/user_picker.dart';

class ProjectDetailsScreen extends StatefulWidget {
  final String projectId;

  const ProjectDetailsScreen({super.key, required this.projectId});

  @override
  State<ProjectDetailsScreen> createState() => _ProjectDetailsScreenState();
}

class _ProjectDetailsScreenState extends State<ProjectDetailsScreen> {
  final _service = Get.find<ProjectService>();
  final _auth = Get.find<AuthController>();

  Project? _project;
  List<User> _members = [];
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _service.get(widget.projectId),
        _service.members(widget.projectId),
      ]);
      setState(() {
        _project = results[0] as Project;
        _members = results[1] as List<User>;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e;
      });
    }
  }

  Future<void> _addMember() async {
    final l10n = context.l10n;
    final user = await UserPicker.pickOne(
      context,
      excludeIds: _members.map((m) => m.id).toSet(),
      title: l10n.projDetailAddMember,
    );
    if (user == null) return;
    try {
      await _service.addMember(widget.projectId, user.id);
      showSuccess(l10n.projDetailMemberAdded(user.fullName));
      _load();
    } catch (e) {
      showApiError(e);
    }
  }

  Future<void> _removeMember(User user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.projDetailRemoveMember),
        content: Text(context.l10n.projDetailRemoveConfirm(user.fullName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: context.appColors.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.commonRemove),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _service.removeMember(widget.projectId, user.id);
      _load();
    } catch (e) {
      showApiError(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Text(_project?.name ?? context.l10n.projDetailTitle),
        actions: [
          if (_auth.can(Permissions.projectManage) && _project != null)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: context.l10n.projDetailEditTooltip,
              onPressed: () async {
                await Get.toNamed('/edit-project', arguments: {
                  'project': _project,
                });
                _load();
              },
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? ErrorState(error: _error!, onRetry: _load)
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _headerCard(),
                      const SizedBox(height: 12),
                      _taskSummaryCard(),
                      const SizedBox(height: 12),
                      _membersCard(),
                      const SizedBox(height: 12),
                      _viewShortcuts(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
    );
  }

  Widget _headerCard() {
    final p = _project!;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  p.name,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: context.appColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  Labels.projectStatus(p.status),
                  style: TextStyle(
                    color: context.appColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (p.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              p.description,
              style: TextStyle(color: context.appColors.inkSoft),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              _dateChip(context.l10n.projDetailStart, p.startDate),
              const SizedBox(width: 10),
              _dateChip(context.l10n.projDetailDue, p.dueDate),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: p.progressPercent / 100.0,
                    minHeight: 8,
                    backgroundColor: context.appColors.border,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${p.progressPercent}%',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dateChip(String label, DateTime? date) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: context.appColors.background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: TextStyle(fontSize: 11, color: context.appColors.muted)),
            const SizedBox(height: 2),
            Text(
              Labels.date(date),
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _taskSummaryCard() {
    final summary = _project!.taskSummary;
    final counts = <String, int>{
      'TO_DO': summary?.toDo ?? 0,
      'IN_PROGRESS': summary?.inProgress ?? 0,
      'IN_REVIEW': summary?.inReview ?? 0,
      'APPROVED': summary?.approved ?? 0,
      'REOPENED': summary?.reopened ?? 0,
      'CANCELLED': summary?.cancelled ?? 0,
    };
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.projDetailTasksByStatus,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in counts.entries)
                InkWell(
                  onTap: () => Get.toNamed('/tasks', arguments: {
                    'projectId': _project!.id,
                    'status': entry.key,
                  }),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Labels.statusColor(entry.key)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${Labels.status(entry.key)}  ${entry.value}',
                      style: TextStyle(
                        color: Labels.statusColor(entry.key),
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _membersCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(context.l10n.projDetailMembers(_members.length),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const Spacer(),
              if (_auth.can(Permissions.projectManage))
                TextButton.icon(
                  onPressed: _addMember,
                  icon: const Icon(Icons.person_add_alt, size: 18),
                  label: Text(context.l10n.commonAdd),
                ),
            ],
          ),
          if (_members.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(context.l10n.projDetailNoMembers,
                  style: TextStyle(color: context.appColors.muted)),
            )
          else
            ..._members.map(
              (m) => ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: CircleAvatar(
                  radius: 16,
                  backgroundColor: context.appColors.primaryLight,
                  child: Text(
                    m.fullName.isEmpty ? '?' : m.fullName[0].toUpperCase(),
                    style: const TextStyle(fontSize: 13, color: Colors.white),
                  ),
                ),
                title: Text(m.fullName),
                subtitle: Text(Labels.role(m.role),
                    style: const TextStyle(fontSize: 12)),
                trailing: _auth.can(Permissions.projectManage)
                    ? IconButton(
                        icon: Icon(Icons.remove_circle_outline,
                            color: context.appColors.error, size: 20),
                        onPressed: () => _removeMember(m),
                      )
                    : null,
              ),
            ),
        ],
      ),
    );
  }

  Widget _viewShortcuts() {
    Widget shortcut(String label, IconData icon, String view) {
      return Expanded(
        child: OutlinedButton.icon(
          onPressed: () => Get.toNamed('/tasks', arguments: {
            'projectId': _project!.id,
            'view': view,
          }),
          icon: Icon(icon, size: 18),
          label: Text(label),
        ),
      );
    }

    return Row(
      children: [
        shortcut(context.l10n.viewList, Icons.list, 'list'),
        const SizedBox(width: 8),
        shortcut(context.l10n.viewKanban, Icons.view_kanban_outlined, 'kanban'),
        const SizedBox(width: 8),
        shortcut(context.l10n.viewCalendar, Icons.calendar_month_outlined,
            'calendar'),
      ],
    );
  }

  Widget _card({required Widget child}) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.appColors.surface,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: child,
      );
}
