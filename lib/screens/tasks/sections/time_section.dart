import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:users/controllers/auth_controller.dart';
import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/labels.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/core/util/ui.dart';
import 'package:users/models/task.dart';
import 'package:users/models/time_entry.dart';
import 'package:users/services/time_entry_service.dart';
import 'package:users/widgets/states.dart';

class TimeSection extends StatefulWidget {
  final Task task;

  /// Fired after logging time so the parent can refresh totalLoggedHours.
  final VoidCallback? onChanged;

  const TimeSection({super.key, required this.task, this.onChanged});

  @override
  State<TimeSection> createState() => _TimeSectionState();
}

class _TimeSectionState extends State<TimeSection>
    with AutomaticKeepAliveClientMixin {
  final _service = Get.find<TimeEntryService>();
  final _auth = Get.find<AuthController>();

  TimeEntryPage? _page;
  bool _loading = true;
  Object? _error;

  @override
  bool get wantKeepAlive => true;

  /// The contract locks entries after approval; owners edit their own only.
  bool _canModify(TimeEntry entry) =>
      entry.employee.id == _auth.user?.id &&
      widget.task.status != 'APPROVED' &&
      widget.task.status != 'CANCELLED';

  bool get _canLog =>
      widget.task.assignees.any((a) => a.id == _auth.user?.id) &&
      widget.task.status != 'APPROVED' &&
      widget.task.status != 'CANCELLED';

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
      final page = await _service.list(widget.task.id);
      setState(() {
        _page = page;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e;
      });
    }
  }

  Future<void> _addOrEdit({TimeEntry? entry}) async {
    final saved = await _TimeEntrySheet.show(context, entry: entry);
    if (saved == null) return;
    try {
      if (entry == null) {
        await _service.add(
          widget.task.id,
          workDate: saved.workDate,
          hoursSpent: saved.hoursSpent,
          note: saved.note,
        );
      } else {
        await _service.update(
          entry.id,
          workDate: saved.workDate,
          hoursSpent: saved.hoursSpent,
          note: saved.note,
        );
      }
      await _load();
      widget.onChanged?.call();
    } catch (e) {
      if (mounted) showApiError(e, title: context.l10n.timeSaveFailed);
    }
  }

  Future<void> _delete(TimeEntry entry) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.timeDeleteTitle),
        content: Text(l10n.timeDeleteConfirm(
            Labels.hours(entry.hoursSpent), Labels.date(entry.workDate))),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: context.appColors.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _service.remove(entry.id);
      await _load();
      widget.onChanged?.call();
    } catch (e) {
      showApiErrorDialog(e, title: l10n.commonDeleteFailed);
    }
  }

  Future<void> _startTimer() async {
    final l10n = context.l10n;
    final result = await _RunningTimerSheet.show(context);
    if (result == null) return;
    // Stopping the client-side timer submits a normal time entry (contract).
    final hours = (result.elapsed.inSeconds / 3600).clamp(0.01, 24.0);
    try {
      await _service.add(
        widget.task.id,
        workDate: DateTime.now(),
        hoursSpent: double.parse(hours.toStringAsFixed(2)),
        note: result.note,
      );
      showSuccess(l10n.timeLogged(Labels.hours(hours.toDouble())));
      await _load();
      widget.onChanged?.call();
    } catch (e) {
      showApiError(e, title: l10n.timeLogFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return ErrorState(error: _error!, onRetry: _load);
    final page = _page!;
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.appColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.l10n.timeLoggedLabel,
                        style: TextStyle(
                            fontSize: 12, color: context.appColors.muted)),
                    Text(
                      Labels.hours(page.totalLoggedHours),
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              if (page.estimatedHours != null)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.l10n.timeEstimatedLabel,
                          style: TextStyle(
                              fontSize: 12, color: context.appColors.muted)),
                      Text(
                        Labels.hours(page.estimatedHours!),
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              if (page.estimatedHours != null && page.estimatedHours! > 0)
                SizedBox(
                  width: 52,
                  height: 52,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: (page.totalLoggedHours / page.estimatedHours!)
                            .clamp(0.0, 1.0),
                        strokeWidth: 5,
                        backgroundColor: context.appColors.border,
                      ),
                      Center(
                        child: Text(
                          '${(page.totalLoggedHours / page.estimatedHours! * 100).round()}%',
                          style: const TextStyle(
                              fontSize: 11, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: page.items.isEmpty
              ? EmptyState(
                  icon: Icons.timer_outlined,
                  message: context.l10n.timeEmpty,
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: page.items.length,
                    itemBuilder: (context, i) {
                      final entry = page.items[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: context.appColors.surface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            radius: 18,
                            backgroundColor:
                                context.appColors.primary.withValues(alpha: 0.1),
                            child: Text(
                              Labels.hours(entry.hoursSpent),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: context.appColors.primary,
                              ),
                            ),
                          ),
                          title: Text(
                            '${entry.employee.fullName} · ${Labels.date(entry.workDate)}',
                            style: const TextStyle(
                                fontSize: 13.5, fontWeight: FontWeight.w600),
                          ),
                          subtitle: entry.note.isEmpty
                              ? null
                              : Text(entry.note,
                                  style: const TextStyle(fontSize: 12)),
                          trailing: _canModify(entry)
                              ? PopupMenuButton<String>(
                                  iconSize: 18,
                                  onSelected: (action) => action == 'edit'
                                      ? _addOrEdit(entry: entry)
                                      : _delete(entry),
                                  itemBuilder: (context) => [
                                    PopupMenuItem(
                                        value: 'edit',
                                        child: Text(context.l10n.commonEdit)),
                                    PopupMenuItem(
                                        value: 'delete',
                                        child: Text(context.l10n.commonDelete)),
                                  ],
                                )
                              : null,
                        ),
                      );
                    },
                  ),
                ),
        ),
        if (_canLog)
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              color: context.appColors.surface,
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _addOrEdit(),
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(context.l10n.timeManualEntry),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _startTimer,
                      icon: const Icon(Icons.play_arrow, size: 18),
                      label: Text(context.l10n.timeStartTimer),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Manual add/edit sheet
// ---------------------------------------------------------------------------

class _TimeEntryDraft {
  final DateTime workDate;
  final double hoursSpent;
  final String note;

  _TimeEntryDraft(this.workDate, this.hoursSpent, this.note);
}

class _TimeEntrySheet extends StatefulWidget {
  final TimeEntry? entry;

  const _TimeEntrySheet({this.entry});

  static Future<_TimeEntryDraft?> show(BuildContext context,
      {TimeEntry? entry}) {
    return showModalBottomSheet<_TimeEntryDraft>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _TimeEntrySheet(entry: entry),
    );
  }

  @override
  State<_TimeEntrySheet> createState() => _TimeEntrySheetState();
}

class _TimeEntrySheetState extends State<_TimeEntrySheet> {
  late DateTime _workDate;
  late final TextEditingController _hoursController;
  late final TextEditingController _noteController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _workDate = widget.entry?.workDate ?? DateTime.now();
    _hoursController = TextEditingController(
        text: widget.entry == null ? '' : '${widget.entry!.hoursSpent}');
    _noteController = TextEditingController(text: widget.entry?.note ?? '');
  }

  @override
  void dispose() {
    _hoursController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.entry == null ? context.l10n.timeLogTitle : context.l10n.timeEditTitle,
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _workDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (picked != null) setState(() => _workDate = picked);
              },
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: InputDecoration(labelText: context.l10n.timeWorkDate),
                child: Text(Labels.date(_workDate)),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _hoursController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              autofocus: true,
              validator: (v) {
                final parsed = double.tryParse((v ?? '').trim());
                if (parsed == null || parsed <= 0) {
                  return 'Enter hours as a positive number';
                }
                if (parsed > 24) return 'Max 24 hours per entry';
                return null;
              },
              decoration: InputDecoration(labelText: context.l10n.timeHoursSpent),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _noteController,
              maxLines: 2,
              decoration:
                  InputDecoration(labelText: context.l10n.timeNoteOptional),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(context.l10n.commonCancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      if (!_formKey.currentState!.validate()) return;
                      Navigator.of(context).pop(_TimeEntryDraft(
                        _workDate,
                        double.parse(_hoursController.text.trim()),
                        _noteController.text.trim(),
                      ));
                    },
                    child: Text(context.l10n.commonSave),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Client-side running timer (contract: stopping creates a normal time entry)
// ---------------------------------------------------------------------------

class _TimerResult {
  final Duration elapsed;
  final String note;

  _TimerResult(this.elapsed, this.note);
}

class _RunningTimerSheet extends StatefulWidget {
  const _RunningTimerSheet();

  static Future<_TimerResult?> show(BuildContext context) {
    return showModalBottomSheet<_TimerResult>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      builder: (context) => const _RunningTimerSheet(),
    );
  }

  @override
  State<_RunningTimerSheet> createState() => _RunningTimerSheetState();
}

class _RunningTimerSheetState extends State<_RunningTimerSheet> {
  final _noteController = TextEditingController();
  final Stopwatch _stopwatch = Stopwatch()..start();
  late final Timer _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(
        const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _ticker.cancel();
    _stopwatch.stop();
    _noteController.dispose();
    super.dispose();
  }

  String get _display {
    final d = _stopwatch.elapsed;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Text(
              _display,
              style: TextStyle(
                fontSize: 44,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
                color: context.appColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              _stopwatch.isRunning ? context.l10n.timerRunning : context.l10n.timerPaused,
              style: TextStyle(color: context.appColors.muted),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _noteController,
            decoration: InputDecoration(
                labelText: context.l10n.timeNoteOptional,
                hintText: context.l10n.timerNoteHint),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() {
                    _stopwatch.isRunning
                        ? _stopwatch.stop()
                        : _stopwatch.start();
                  }),
                  icon: Icon(
                      _stopwatch.isRunning ? Icons.pause : Icons.play_arrow,
                      size: 18),
                  label: Text(_stopwatch.isRunning ? 'Pause' : 'Resume'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _stopwatch.elapsed.inSeconds < 36
                      ? null // below 0.01h there is nothing meaningful to save
                      : () => Navigator.of(context).pop(_TimerResult(
                          _stopwatch.elapsed, _noteController.text.trim())),
                  icon: const Icon(Icons.stop, size: 18),
                  label: Text(context.l10n.timerStopSave),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.l10n.timerDiscard,
                style: TextStyle(color: context.appColors.error)),
          ),
        ],
      ),
    );
  }
}
