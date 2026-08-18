import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:table_calendar/table_calendar.dart';

import 'package:users/core/theme/app_colors.dart';
import 'package:users/core/util/l10n.dart';
import 'package:users/models/task.dart';
import 'package:users/services/task_service.dart';
import 'package:users/widgets/states.dart';
import 'package:users/widgets/task_card.dart';

/// Month/week calendar with task markers on start and due dates.
/// Loads the visible month via a dueFrom/dueTo window (page size 200 —
/// logged as a bounded fetch; a month with more due tasks truncates).
class TaskCalendarView extends StatefulWidget {
  final TaskFilters filters;

  const TaskCalendarView({super.key, required this.filters});

  @override
  State<TaskCalendarView> createState() => _TaskCalendarViewState();
}

class _TaskCalendarViewState extends State<TaskCalendarView> {
  final _service = Get.find<TaskService>();

  CalendarFormat _format = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  List<Task> _monthTasks = [];
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(TaskCalendarView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filters.toQuery().toString() !=
        widget.filters.toQuery().toString()) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final monthStart = DateTime(_focusedDay.year, _focusedDay.month, 1);
      final monthEnd = DateTime(_focusedDay.year, _focusedDay.month + 1, 0);
      final filters = widget.filters.copy()
        ..dueFrom = monthStart
        ..dueTo = monthEnd;
      final page = await _service.list(filters: filters, size: 200);
      setState(() {
        _monthTasks = page.items;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e;
      });
    }
  }

  bool _sameDay(DateTime? a, DateTime b) =>
      a != null && a.year == b.year && a.month == b.month && a.day == b.day;

  List<Task> _tasksFor(DateTime day) => _monthTasks
      .where((t) => _sameDay(t.dueDate, day) || _sameDay(t.startDate, day))
      .toList();

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return ErrorState(error: _error!, onRetry: _load);
    }
    final selectedTasks = _tasksFor(_selectedDay);
    return Column(
      children: [
        Card(
          color: context.appColors.surface,
          elevation: 0.5,
          margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: TableCalendar<Task>(
            firstDay: DateTime(2020),
            lastDay: DateTime(2035),
            focusedDay: _focusedDay,
            calendarFormat: _format,
            availableCalendarFormats: {
              CalendarFormat.month: context.l10n.calMonth,
              CalendarFormat.week: context.l10n.calWeek,
            },
            selectedDayPredicate: (day) => isSameDay(day, _selectedDay),
            eventLoader: _tasksFor,
            onFormatChanged: (f) => setState(() => _format = f),
            onDaySelected: (selected, focused) => setState(() {
              _selectedDay = selected;
              _focusedDay = focused;
            }),
            onPageChanged: (focused) {
              _focusedDay = focused;
              _load();
            },
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: context.appColors.primaryLight.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                color: context.appColors.primary,
                shape: BoxShape.circle,
              ),
              markerDecoration: BoxDecoration(
                color: context.appColors.secondary,
                shape: BoxShape.circle,
              ),
              markersMaxCount: 3,
            ),
            headerStyle: const HeaderStyle(
              titleCentered: true,
              formatButtonShowsNext: false,
            ),
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : selectedTasks.isEmpty
                  ? EmptyState(
                      icon: Icons.event_available,
                      message: context.l10n.calEmptyDate,
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: selectedTasks.length,
                      itemBuilder: (context, i) => TaskCard(
                        task: selectedTasks[i],
                        onChanged: _load,
                      ),
                    ),
        ),
      ],
    );
  }
}
