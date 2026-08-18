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

  /// P4-3 (D32): tag filter — only meaningful alongside [projectId] since
  /// tags are project-scoped.
  String? tagId;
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
    this.tagId,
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
      tagId == null &&
      dueFrom == null &&
      dueTo == null &&
      overdue == null;

  int get activeCount =>
      (status == null ? 0 : 1) +
      (priority == null ? 0 : 1) +
      (projectId == null ? 0 : 1) +
      (assigneeId == null ? 0 : 1) +
      (tagId == null ? 0 : 1) +
      (dueFrom == null ? 0 : 1) +
      (dueTo == null ? 0 : 1) +
      (overdue == null ? 0 : 1);

  TaskFilters copy() => TaskFilters(
        search: search,
        status: status,
        priority: priority,
        projectId: projectId,
        assigneeId: assigneeId,
        tagId: tagId,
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
        'tagId': ?tagId,
        if (dueFrom != null) 'dueFrom': _d(dueFrom!),
        if (dueTo != null) 'dueTo': _d(dueTo!),
        if (overdue != null) 'overdue': '$overdue',
        'sort': ?sort,
      };

  /// P4-8 (D42): the flat string map persisted as a saved filter — the same
  /// shape the dashboard stores, so filters follow the user across apps.
  /// Empty values are omitted and dates serialize as yyyy-MM-dd, which is
  /// exactly the query-param encoding.
  Map<String, String> toSavedMap() => toQuery();

  /// Rebuilds filters from a saved-filter map, applying only the keys this
  /// app understands and ignoring the rest (the dashboard may store a
  /// superset). [fallbackSort] keeps the caller's sort when the saved map
  /// has none.
  static TaskFilters fromSavedMap(
    Map<String, String> map, {
    String? fallbackSort,
  }) {
    String? value(String key) {
      final v = map[key];
      return (v == null || v.isEmpty) ? null : v;
    }

    return TaskFilters(
      search: value('search'),
      status: value('status'),
      priority: value('priority'),
      projectId: value('projectId'),
      assigneeId: value('assigneeId'),
      tagId: value('tagId'),
      dueFrom: DateTime.tryParse(value('dueFrom') ?? ''),
      dueTo: DateTime.tryParse(value('dueTo') ?? ''),
      overdue: value('overdue') == 'true' ? true : null,
      sort: value('sort') ?? fallbackSort,
    );
  }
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
    List<String>? tagIds,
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
        'tagIds': ?tagIds,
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
    List<String>? tagIds,
  }) async =>
      Task.fromJson(await _api.patch('/tasks/$taskId', body: {
        'title': ?title,
        'description': ?description,
        'priority': ?priority,
        'startDate': ?startDate,
        'dueDate': ?dueDate,
        'estimatedHours': ?estimatedHours,
        'assigneeIds': ?assigneeIds,
        'tagIds': ?tagIds,
      }));

  Future<Task> changeStatus(String taskId, String status, {String? note}) async =>
      Task.fromJson(await _api.patch('/tasks/$taskId/status', body: {
        'status': status,
        if (note != null && note.isNotEmpty) 'note': note,
      }));

  /// P4-6 (D37): toggle the blocked/waiting flag. [reason] is required by
  /// the backend when blocking (≤ 300 chars); allowed for assignees and
  /// anyone with task:manage. Returns the updated task detail payload.
  Future<Task> setBlocked(
    String taskId, {
    required bool blocked,
    String? reason,
  }) async =>
      Task.fromJson(await _api.patch('/tasks/$taskId/blocked', body: {
        'blocked': blocked,
        'reason': ?reason,
      }));
}
