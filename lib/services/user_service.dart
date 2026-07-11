import 'package:users/core/api/api_client.dart';
import 'package:users/core/api/page_response.dart';
import 'package:users/models/user.dart';

class UserService {
  final ApiClient _api;

  UserService(this._api);

  /// Manager: read-only users in managed teams or projects.
  Future<PageResponse<User>> list({
    String? search,
    String? role,
    bool? active,
    int page = 0,
    int size = 20,
    String? sort,
  }) async {
    final json = await _api.get('/users', query: {
      if (search != null && search.isNotEmpty) 'search': search,
      'role': ?role,
      if (active != null) 'active': '$active',
      'page': '$page',
      'size': '$size',
      'sort': ?sort,
    });
    return PageResponse.fromJson(json, User.fromJson);
  }
}
