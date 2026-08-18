import 'user.dart';

class Comment {
  final String id;
  final String taskId;

  /// P4-4 (D34): null for top-level comments; replies (one level deep)
  /// carry their top-level parent's id.
  final String? parentCommentId;
  final User author;
  final String text;
  final DateTime createdAt;
  final DateTime updatedAt;

  Comment({
    required this.id,
    required this.taskId,
    this.parentCommentId,
    required this.author,
    required this.text,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isReply => parentCommentId != null;

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] ?? '',
      taskId: json['taskId'] ?? '',
      parentCommentId: json['parentCommentId'],
      author: User.simpleFromJson(json['author'] ?? {}),
      text: json['text'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }
}
