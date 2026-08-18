import 'package:users/core/api/api_client.dart';
import 'package:users/models/tag.dart';

/// Read-only tag access (P4-3). Tag CRUD is dashboard-only; the app just
/// lists a project's tags for filtering and for task create/update chips.
class TagService {
  final ApiClient _api;

  TagService(this._api);

  Future<List<Tag>> listForProject(String projectId) async {
    final json = await _api.get('/projects/$projectId/tags');
    return ((json['items'] as List?) ?? const [])
        .map((e) => Tag.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
