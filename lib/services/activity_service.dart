import 'package:users/core/api/api_client.dart';
import 'package:users/models/activity.dart';

class ActivityService {
  final ApiClient _api;

  ActivityService(this._api);

  Future<List<Activity>> list(String taskId) async {
    final json = await _api.get('/tasks/$taskId/activity');
    return ((json['items'] as List?) ?? const [])
        .map((e) => Activity.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
