import 'package:users/core/api/api_client.dart';
import 'package:users/models/time_entry.dart';

class TimeEntryPage {
  final List<TimeEntry> items;
  final double totalLoggedHours;
  final double? estimatedHours;

  TimeEntryPage({
    required this.items,
    required this.totalLoggedHours,
    this.estimatedHours,
  });
}

class TimeEntryService {
  final ApiClient _api;

  TimeEntryService(this._api);

  Future<TimeEntryPage> list(String taskId) async {
    final json = await _api.get('/tasks/$taskId/time-entries');
    return TimeEntryPage(
      items: ((json['items'] as List?) ?? const [])
          .map((e) => TimeEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalLoggedHours: ((json['totalLoggedHours'] ?? 0) as num).toDouble(),
      estimatedHours: (json['estimatedHours'] as num?)?.toDouble(),
    );
  }

  static String _d(DateTime d) => d.toIso8601String().split('T').first;

  Future<TimeEntry> add(
    String taskId, {
    required DateTime workDate,
    required double hoursSpent,
    String? note,
  }) async =>
      TimeEntry.fromJson(await _api.post('/tasks/$taskId/time-entries', body: {
        'workDate': _d(workDate),
        'hoursSpent': hoursSpent,
        if (note != null && note.isNotEmpty) 'note': note,
      }));

  Future<TimeEntry> update(
    String timeEntryId, {
    DateTime? workDate,
    double? hoursSpent,
    String? note,
  }) async =>
      TimeEntry.fromJson(await _api.patch('/time-entries/$timeEntryId', body: {
        if (workDate != null) 'workDate': _d(workDate),
        'hoursSpent': ?hoursSpent,
        'note': ?note,
      }));

  Future<void> remove(String timeEntryId) =>
      _api.delete('/time-entries/$timeEntryId');
}
