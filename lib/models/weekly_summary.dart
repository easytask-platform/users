import 'task.dart';

/// P4-9 (D38): personal weekly summary — three task lists in the standard
/// task list-item shape, computed on the fly by the backend for one ISO week.
class WeeklySummary {
  final DateTime? weekStart;
  final DateTime? weekEnd;

  /// Moved to APPROVED during the week.
  final List<Task> completed;

  /// Assigned, past due and not closed.
  final List<Task> overdue;

  /// Assigned, due within the week, still open.
  final List<Task> upcoming;

  WeeklySummary({
    this.weekStart,
    this.weekEnd,
    this.completed = const [],
    this.overdue = const [],
    this.upcoming = const [],
  });

  factory WeeklySummary.fromJson(Map<String, dynamic> json) {
    List<Task> tasks(String key) => ((json[key] as List?) ?? const [])
        .map((e) => Task.fromJson(e as Map<String, dynamic>))
        .toList();
    return WeeklySummary(
      weekStart: DateTime.tryParse(json['weekStart'] ?? ''),
      weekEnd: DateTime.tryParse(json['weekEnd'] ?? ''),
      completed: tasks('completed'),
      overdue: tasks('overdue'),
      upcoming: tasks('upcoming'),
    );
  }
}
