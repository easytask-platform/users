import 'user.dart';

class Comment {
  final String id;
  final String taskId;
  final User author;
  final String text;
  final DateTime createdAt;
  final DateTime updatedAt;

  Comment({
    required this.id,
    required this.taskId,
    required this.author,
    required this.text,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] ?? '',
      taskId: json['taskId'] ?? '',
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
