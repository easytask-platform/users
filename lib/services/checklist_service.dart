import 'package:users/core/api/api_client.dart';
import 'package:users/models/checklist_item.dart';

/// P4-5 (D36): task checklist sub-resource. Add/rename/reorder/delete need
/// `task:manage`; `done` may also be toggled by the task's assignees.
class ChecklistService {
  final ApiClient _api;

  ChecklistService(this._api);

  Future<List<ChecklistItem>> list(String taskId) async {
    final json = await _api.get('/tasks/$taskId/checklist');
    return ((json['items'] as List?) ?? const [])
        .map((e) => ChecklistItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ChecklistItem> add(String taskId, String title) async =>
      ChecklistItem.fromJson(await _api
          .post('/tasks/$taskId/checklist', body: {'title': title}));

  Future<ChecklistItem> update(
    String itemId, {
    String? title,
    bool? done,
    int? position,
  }) async =>
      ChecklistItem.fromJson(await _api.patch('/checklist-items/$itemId', body: {
        'title': ?title,
        'done': ?done,
        'position': ?position,
      }));

  Future<void> remove(String itemId) => _api.delete('/checklist-items/$itemId');
}
