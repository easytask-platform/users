import 'package:users/core/api/api_client.dart';
import 'package:users/models/task.dart';

/// P4-7 (D33): personal daily-focus pins. Invisible to other users, never
/// touches the task lifecycle; the backend caps pins at 20 (409 beyond).
class FocusService {
  final ApiClient _api;

  FocusService(this._api);

  /// Pinned tasks in the standard task list-item shape, newest pin first.
  Future<List<Task>> list() async {
    final json = await _api.get('/me/focus');
    return ((json['items'] as List?) ?? const [])
        .map((e) => Task.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> pin(String taskId) => _api.post('/me/focus/$taskId');

  Future<void> unpin(String taskId) => _api.delete('/me/focus/$taskId');
}
