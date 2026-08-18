import 'package:users/core/api/api_client.dart';
import 'package:users/models/saved_filter.dart';

/// P4-8 (D42): per-user saved task filters, stored server-side so they
/// follow the user across the dashboard and this app. The backend returns
/// 409 for a duplicate name and beyond the 20-per-user cap.
class SavedFilterService {
  final ApiClient _api;

  SavedFilterService(this._api);

  Future<List<SavedFilter>> list() async {
    final json = await _api.get('/me/saved-filters');
    return ((json['items'] as List?) ?? const [])
        .map((e) => SavedFilter.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<SavedFilter> create({
    required String name,
    required Map<String, String> filters,
  }) async =>
      SavedFilter.fromJson(await _api.post('/me/saved-filters', body: {
        'name': name,
        'filters': filters,
      }));

  Future<void> delete(String id) => _api.delete('/me/saved-filters/$id');
}
