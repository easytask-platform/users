import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/theme/dimens.dart';
import 'package:users/core/util/checklist_reorder.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/ui.dart';
import 'package:users/models/checklist_item.dart';
import 'package:users/services/checklist_service.dart';
import 'package:users/widgets/eyebrow.dart';

/// P4-5 (D36): checklist block on the task detail header. Toggling `done`
/// is open to the task's assignees and `task:manage`; add/rename/reorder/
/// delete are `task:manage` only — mirroring the backend gates so the UI
/// never offers a guaranteed 403.
class ChecklistSection extends StatefulWidget {
  final String taskId;

  /// Current user may tick/untick items (assignee or task:manage).
  final bool canToggle;

  /// Current user may add/rename/reorder/delete items (task:manage).
  final bool canManage;

  const ChecklistSection({
    super.key,
    required this.taskId,
    required this.canToggle,
    required this.canManage,
  });

  @override
  State<ChecklistSection> createState() => _ChecklistSectionState();
}

class _ChecklistSectionState extends State<ChecklistSection> {
  final _service = Get.find<ChecklistService>();
  final _addController = TextEditingController();

  List<ChecklistItem> _items = [];
  bool _loading = true;
  bool _busy = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _addController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await _service.list(widget.taskId);
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e;
      });
    }
  }

  /// Runs one mutation with the shared busy-guard, then reloads from the
  /// server so positions/order always reflect backend truth.
  Future<void> _mutate(Future<void> Function() action) async {
    if (_busy) return;
    final failTitle = context.l10n.checklistUpdateFailed;
    setState(() => _busy = true);
    try {
      await action();
      await _load();
    } catch (e) {
      showApiError(e, title: failTitle);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _add() async {
    final title = _addController.text.trim();
    if (title.isEmpty) return;
    await _mutate(() async {
      await _service.add(widget.taskId, title);
      _addController.clear();
    });
  }

  Future<void> _toggle(ChecklistItem item, bool done) =>
      _mutate(() => _service.update(item.id, done: done));

  Future<void> _moveBy(int index, int delta) async {
    final patch = ChecklistReorder.move(_items, index, delta);
    if (patch == null) return;
    await _mutate(
        () => _service.update(patch.itemId, position: patch.newPosition));
  }

  Future<void> _rename(ChecklistItem item) async {
    final controller = TextEditingController(text: item.title);
    final l10n = context.l10n;
    final title = await Get.dialog<String>(
      AlertDialog(
        title: Text(l10n.checklistRenameTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 150,
          decoration: const InputDecoration(counterText: ''),
          onSubmitted: (v) => Get.back(result: v.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back<String>(),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: AppPalette.current.primary),
            onPressed: () => Get.back(result: controller.text.trim()),
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    if (title == null || title.isEmpty || title == item.title) return;
    await _mutate(() => _service.update(item.id, title: title));
  }

  Future<void> _delete(ChecklistItem item) async {
    final l10n = context.l10n;
    final ok = await confirmAction(
      title: l10n.checklistDeleteTitle,
      message: l10n.checklistDeleteMessage(item.title),
      confirmLabel: l10n.commonDelete,
      destructive: true,
    );
    if (!ok) return;
    await _mutate(() => _service.remove(item.id));
  }

  @override
  Widget build(BuildContext context) {
    // Nothing to show and nothing addable: keep the header clean.
    if (!_loading &&
        _error == null &&
        _items.isEmpty &&
        !widget.canManage) {
      return const SizedBox.shrink();
    }

    final done = _items.where((i) => i.done).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Eyebrow(context.l10n.taskChecklist),
        const SizedBox(height: 8),
        if (_loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          )
        else if (_error != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(context.l10n.stateTryAgain),
            ),
          )
        else ...[
          if (_items.isNotEmpty) ...[
            _progressRow(done),
            const SizedBox(height: 6),
            for (int i = 0; i < _items.length; i++) _itemRow(i),
          ] else
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                context.l10n.checklistEmpty,
                style: TextStyle(
                    fontSize: 12.5, color: context.appColors.muted),
              ),
            ),
          if (widget.canManage) ...[
            const SizedBox(height: 8),
            _addRow(),
          ],
        ],
      ],
    );
  }

  Widget _progressRow(int done) {
    final total = _items.length;
    final complete = total > 0 && done >= total;
    final color =
        complete ? context.appColors.success : context.appColors.primary;
    return Semantics(
      label: context.l10n.checklistProgressSemantics(done, total),
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : done / total,
                minHeight: 6,
                color: color,
                backgroundColor: context.appColors.fieldFill,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            context.l10n.checklistProgress(done, total),
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: complete ? color : context.appColors.muted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemRow(int index) {
    final item = _items[index];
    return Row(
      children: [
        SizedBox(
          width: 34,
          height: 38,
          child: Checkbox(
            value: item.done,
            visualDensity: VisualDensity.compact,
            activeColor: context.appColors.success,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5)),
            side: BorderSide(color: context.appColors.faint, width: 1.6),
            onChanged: widget.canToggle && !_busy
                ? (v) => _toggle(item, v ?? false)
                : null,
          ),
        ),
        const SizedBox(width: 2),
        Expanded(
          child: Text(
            item.title,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.3,
              color: item.done
                  ? context.appColors.faint
                  : context.appColors.inkSoft,
              decoration: item.done ? TextDecoration.lineThrough : null,
              decorationColor: context.appColors.faint,
            ),
          ),
        ),
        if (widget.canManage)
          PopupMenuButton<String>(
            enabled: !_busy,
            icon: Icon(Icons.more_vert_rounded,
                size: 18, color: context.appColors.faint),
            padding: EdgeInsets.zero,
            shape:
                RoundedRectangleBorder(borderRadius: Dimens.fieldRadius),
            onSelected: (action) => switch (action) {
              'rename' => _rename(item),
              'up' => _moveBy(index, -1),
              'down' => _moveBy(index, 1),
              'delete' => _delete(item),
              _ => null,
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                  value: 'rename',
                  child: Text(context.l10n.checklistRename)),
              if (index > 0)
                PopupMenuItem(
                    value: 'up',
                    child: Text(context.l10n.checklistMoveUp)),
              if (index < _items.length - 1)
                PopupMenuItem(
                    value: 'down',
                    child: Text(context.l10n.checklistMoveDown)),
              PopupMenuItem(
                value: 'delete',
                child: Text(
                  context.l10n.commonDelete,
                  style: TextStyle(color: context.appColors.error),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _addRow() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _addController,
            maxLength: 150,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _add(),
            decoration: InputDecoration(
              hintText: context.l10n.checklistAddHint,
              counterText: '',
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filled(
          onPressed: _busy ? null : _add,
          style: IconButton.styleFrom(
            backgroundColor: context.appColors.primary,
            foregroundColor: Colors.white,
          ),
          icon: const Icon(Icons.add_rounded, size: 20),
          tooltip: context.l10n.commonAdd,
        ),
      ],
    );
  }
}
