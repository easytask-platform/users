import 'user.dart';

class Activity {
  final String id;
  final String taskId;
  final User actor;
  final String eventType; // STATUS_CHANGED, TASK_CREATED, إلخ.
  final String? oldValue;
  final String? newValue;
  final DateTime createdAt;

  Activity({
    required this.id,
    required this.taskId,
    required this.actor,
    required this.eventType,
    this.oldValue,
    this.newValue,
    required this.createdAt,
  });

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: json['id'] ?? '',
      taskId: json['taskId'] ?? '',
      actor: User.simpleFromJson(json['actor'] ?? {}),
      eventType: json['eventType'] ?? '',
      oldValue: json['oldValue'],
      newValue: json['newValue'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }
}
