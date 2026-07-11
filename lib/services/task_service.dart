import 'package:users/core/api/api_client.dart';
import 'package:users/core/api/page_response.dart';
import 'package:users/models/task.dart';

/// Filter set for GET /tasks — mirrors the contract's query params.
/// Note: the backend takes a single status/priority value per request
/// (typed enum params), so filters are single-select per dimension.
class TaskFilters {
  String? search;
  String? status;
  String? priority;
  String? projectId;
  String? assigneeId;
  DateTime? dueFrom;
  DateTime? dueTo;
  bool? overdue;
  String? sort;

  TaskFilters({
    this.search,
    this.status,
    this.priority,
    this.projectId,
    this.assigneeId,
    this.dueFrom,
    this.dueTo,
    this.overdue,
    this.sort,
  });

  bool get isEmpty =>
      (search == null || search!.isEmpty) &&
      status == null &&
      priority == null &&
      projectId == null &&
      assigneeId == null &&
      dueFrom == null &&
      dueTo == null &&
      overdue == null;

  int get activeCount =>
      (status == null ? 0 : 1) +
      (priority == null ? 0 : 1) +
      (projectId == null ? 0 : 1) +
      (assigneeId == null ? 0 : 1) +
      (dueFrom == null ? 0 : 1) +
      (dueTo == null ? 0 : 1) +
      (overdue == null ? 0 : 1);

  TaskFilters copy() => TaskFilters(
        search: search,
        status: status,
        priority: priority,
        projectId: projectId,
        assigneeId: assigneeId,
        dueFrom: dueFrom,
        dueTo: dueTo,
        overdue: overdue,
        sort: sort,
      );

  static String _d(DateTime d) => d.toIso8601String().split('T').first;

  Map<String, String> toQuery() => {
        if (search != null && search!.isNotEmpty) 'search': search!,
        'status': ?status,
        'priority': ?priority,
        'projectId': ?projectId,
        'assigneeId': ?assigneeId,
        if (dueFrom != null) 'dueFrom': _d(dueFrom!),
        if (dueTo != null) 'dueTo': _d(dueTo!),
        if (overdue != null) 'overdue': '$overdue',
        'sort': ?sort,
      };
}

class TaskService {
  final ApiClient _api;

  TaskService(this._api);

  Future<PageResponse<Task>> list({
    TaskFilters? filters,
    int page = 0,
    int size = 20,
  }) async {
    final json = await _api.get('/tasks', query: {
      ...?filters?.toQuery(),
      'page': '$page',
      'size': '$size',
    });
    return PageResponse.fromJson(json, Task.fromJson);
  }

  Future<Task> get(String taskId) async =>
      Task.fromJson(await _api.get('/tasks/$taskId'));

  Future<Task> create({
    required String projectId,
    required String title,
    String? description,
    String? priority,
    String? startDate,
    String? dueDate,
    double? estimatedHours,
    List<String>? assigneeIds,
  }) async =>
      Task.fromJson(await _api.post('/tasks', body: {
        'projectId': projectId,
        'title': title,
        'description': ?description,
        'priority': ?priority,
        'startDate': ?startDate,
        'dueDate': ?dueDate,
        'estimatedHours': ?estimatedHours,
        'assigneeIds': ?assigneeIds,
      }));

  Future<Task> update(
    String taskId, {
    String? title,
    String? description,
    String? priority,
    String? startDate,
    String? dueDate,
    double? estimatedHours,
    List<String>? assigneeIds,
  }) async =>
      Task.fromJson(await _api.patch('/tasks/$taskId', body: {
        'title': ?title,
        'description': ?description,
        'priority': ?priority,
        'startDate': ?startDate,
        'dueDate': ?dueDate,
        'estimatedHours': ?estimatedHours,
        'assigneeIds': ?assigneeIds,
      }));

  Future<Task> changeStatus(String taskId, String status, {String? note}) async =>
      Task.fromJson(await _api.patch('/tasks/$taskId/status', body: {
        'status': status,
        if (note != null && note.isNotEmpty) 'note': note,
      }));
}
