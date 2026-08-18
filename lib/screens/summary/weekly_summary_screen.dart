import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/models/task.dart';
import 'package:users/models/weekly_summary.dart';
import 'package:users/services/summary_service.dart';
import 'package:users/widgets/eyebrow.dart';
import 'package:users/widgets/states.dart';
import 'package:users/widgets/task_card.dart';

/// P4-9 (D38, AF-07): personal weekly summary — completed / overdue /
/// upcoming tasks for one ISO week, with ‹ prev / next › navigation.
class WeeklySummaryScreen extends StatefulWidget {
  const WeeklySummaryScreen({super.key});

  @override
  State<WeeklySummaryScreen> createState() => _WeeklySummaryScreenState();
}

class _WeeklySummaryScreenState extends State<WeeklySummaryScreen> {
  final _service = Get.find<SummaryService>();

  /// Monday of the currently shown week (local); null = current week.
  DateTime? _weekStart;
  WeeklySummary? _summary;
  bool _loading = true;
  Object? _error;

  static DateTime _mondayOf(DateTime d) {
    final day = DateTime(d.year, d.month, d.day);
    return day.subtract(Duration(days: day.weekday - DateTime.monday));
  }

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
      // Send weekStart only when navigated away from the current week.
      final param = _weekStart == null
          ? null
          : DateFormat('yyyy-MM-dd').format(_weekStart!);
      final summary = await _service.weekly(weekStart: param);
      if (!mounted) return;
      setState(() {
        _summary = summary;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  void _shiftWeek(int deltaWeeks) {
    final base = _weekStart ?? _mondayOf(DateTime.now());
    setState(() => _weekStart = base.add(Duration(days: 7 * deltaWeeks)));
    _load();
  }

  String _rangeLabel() {
    final start = _summary?.weekStart?.toLocal() ??
        _weekStart ??
        _mondayOf(DateTime.now());
    final end = _summary?.weekEnd?.toLocal() ?? start.add(const Duration(days: 6));
    final fmt = DateFormat('d MMM');
    return '${fmt.format(start)} – ${fmt.format(end)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(title: Text(context.l10n.summaryTitle)),
      body: Column(
        children: [
          _weekNav(context),
          Expanded(child: _body(context)),
        ],
      ),
    );
  }

  Widget _weekNav(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      color: context.appColors.surface,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            tooltip: context.l10n.summaryPreviousWeek,
            icon: const Icon(Icons.chevron_left),
            onPressed: _loading ? null : () => _shiftWeek(-1),
          ),
          Text(
            _rangeLabel(),
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: context.appColors.ink,
            ),
          ),
          IconButton(
            tooltip: context.l10n.summaryNextWeek,
            icon: const Icon(Icons.chevron_right),
            onPressed: _loading ? null : () => _shiftWeek(1),
          ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return ErrorState(error: _error!, onRetry: _load);
    final summary = _summary;
    if (summary == null) return const SizedBox.shrink();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          _section(
            context,
            title: context.l10n.summaryCompleted,
            icon: Icons.check_circle_outline,
            color: context.appColors.success,
            tasks: summary.completed,
            emptyHint: context.l10n.summaryNoCompleted,
          ),
          const SizedBox(height: 18),
          _section(
            context,
            title: context.l10n.summaryOverdue,
            icon: Icons.error_outline,
            color: context.appColors.error,
            tasks: summary.overdue,
            emptyHint: context.l10n.summaryNoOverdue,
          ),
          const SizedBox(height: 18),
          _section(
            context,
            title: context.l10n.summaryUpcoming,
            icon: Icons.upcoming_outlined,
            color: context.appColors.primary,
            tasks: summary.upcoming,
            emptyHint: context.l10n.summaryNoUpcoming,
          ),
        ],
      ),
    );
  }

  Widget _section(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required List<Task> tasks,
    required String emptyHint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 2, bottom: 8),
          child: Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 7),
              Eyebrow(title),
              const SizedBox(width: 7),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${tasks.length}',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (tasks.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              emptyHint,
              style: TextStyle(
                color: context.appColors.muted,
                fontSize: 13,
              ),
            ),
          )
        else
          for (final task in tasks)
            TaskCard(
              task: task,
              onChanged: _load,
            ),
      ],
    );
  }
}
