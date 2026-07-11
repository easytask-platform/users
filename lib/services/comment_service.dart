import 'package:users/core/api/api_client.dart';
import 'package:users/models/comment.dart';

class CommentService {
  final ApiClient _api;

  CommentService(this._api);

  Future<List<Comment>> list(String taskId) async {
    final json = await _api.get('/tasks/$taskId/comments');
    return ((json['items'] as List?) ?? const [])
        .map((e) => Comment.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Comment> add(String taskId, String text) async =>
      Comment.fromJson(
          await _api.post('/tasks/$taskId/comments', body: {'text': text}));

  Future<Comment> update(String commentId, String text) async =>
      Comment.fromJson(
          await _api.patch('/comments/$commentId', body: {'text': text}));

  Future<void> remove(String commentId) => _api.delete('/comments/$commentId');
}
