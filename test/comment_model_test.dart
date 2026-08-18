import 'package:flutter_test/flutter_test.dart';
import 'package:users/models/comment.dart';

void main() {
  group('Comment.fromJson (P4-4)', () {
    test('parses parentCommentId on replies', () {
      final comment = Comment.fromJson({
        'id': 'c2',
        'taskId': 't1',
        'parentCommentId': 'c1',
        'author': {'id': 'u1', 'fullName': 'Sam Employee'},
        'text': 'Agreed!',
        'createdAt': '2026-06-29T10:00:00Z',
        'updatedAt': '2026-06-29T10:00:00Z',
      });
      expect(comment.parentCommentId, 'c1');
      expect(comment.isReply, isTrue);
      expect(comment.author.fullName, 'Sam Employee');
    });

    test('defaults parentCommentId to null for top-level and older payloads',
        () {
      final comment = Comment.fromJson({
        'id': 'c1',
        'taskId': 't1',
        'author': {'id': 'u1', 'fullName': 'Sam Employee'},
        'text': 'I started this task.',
        'createdAt': '2026-06-29T10:00:00Z',
        'updatedAt': '2026-06-29T10:00:00Z',
      });
      expect(comment.parentCommentId, isNull);
      expect(comment.isReply, isFalse);
    });

    test('tolerates explicit null parentCommentId', () {
      final comment = Comment.fromJson({
        'id': 'c1',
        'taskId': 't1',
        'parentCommentId': null,
        'author': {'id': 'u1', 'fullName': 'Sam Employee'},
        'text': 'Top-level.',
        'createdAt': '2026-06-29T10:00:00Z',
        'updatedAt': '2026-06-29T10:00:00Z',
      });
      expect(comment.parentCommentId, isNull);
    });
  });
}
