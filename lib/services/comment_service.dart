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

  /// P4-4: [parentCommentId] makes this a reply to a top-level comment
  /// (D34); [mentionedUserIds] triggers COMMENT_MENTION notifications (D35).
  Future<Comment> add(
    String taskId,
    String text, {
    String? parentCommentId,
    List<String>? mentionedUserIds,
  }) async =>
      Comment.fromJson(await _api.post('/tasks/$taskId/comments', body: {
        'text': text,
        'parentCommentId': ?parentCommentId,
        if (mentionedUserIds != null && mentionedUserIds.isNotEmpty)
          'mentionedUserIds': mentionedUserIds,
      }));

  Future<Comment> update(String commentId, String text) async =>
      Comment.fromJson(
          await _api.patch('/comments/$commentId', body: {'text': text}));

  Future<void> remove(String commentId) => _api.delete('/comments/$commentId');
}
