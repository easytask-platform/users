import 'package:users/core/api/api_client.dart';
import 'package:users/core/api/page_response.dart';
import 'package:users/models/project.dart';
import 'package:users/models/user.dart';

class ProjectService {
  final ApiClient _api;

  ProjectService(this._api);

  Future<PageResponse<Project>> list({
    String? search,
    String? status,
    String? dueFrom,
    String? dueTo,
    int page = 0,
    int size = 20,
    String? sort,
  }) async {
    final json = await _api.get('/projects', query: {
      if (search != null && search.isNotEmpty) 'search': search,
      'status': ?status,
      'dueFrom': ?dueFrom,
      'dueTo': ?dueTo,
      'page': '$page',
      'size': '$size',
      'sort': ?sort,
    });
    return PageResponse.fromJson(json, Project.fromJson);
  }

  Future<Project> get(String projectId) async =>
      Project.fromJson(await _api.get('/projects/$projectId'));

  Future<Project> create({
    required String name,
    String? description,
    required String status,
    String? startDate,
    String? dueDate,
  }) async =>
      Project.fromJson(await _api.post('/projects', body: {
        'name': name,
        'description': ?description,
        'status': status,
        'startDate': ?startDate,
        'dueDate': ?dueDate,
      }));

  Future<Project> update(
    String projectId, {
    String? name,
    String? description,
    String? status,
    String? startDate,
    String? dueDate,
  }) async =>
      Project.fromJson(await _api.patch('/projects/$projectId', body: {
        'name': ?name,
        'description': ?description,
        'status': ?status,
        'startDate': ?startDate,
        'dueDate': ?dueDate,
      }));

  Future<List<User>> members(String projectId) async {
    final json = await _api.get('/projects/$projectId/members');
    final items = (json is Map ? json['items'] : json) as List? ?? const [];
    return items
        .map((e) => User.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> addMember(String projectId, String userId) =>
      _api.post('/projects/$projectId/members', body: {'userId': userId});

  Future<void> removeMember(String projectId, String userId) =>
      _api.delete('/projects/$projectId/members/$userId');
}
