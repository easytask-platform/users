import 'user.dart';

class TimeEntry {
  final String id;
  final String taskId;
  final User employee;
  final DateTime workDate;
  final double hoursSpent;
  final String note;
  final DateTime createdAt;

  TimeEntry({
    required this.id,
    required this.taskId,
    required this.employee,
    required this.workDate,
    required this.hoursSpent,
    required this.note,
    required this.createdAt,
  });

  factory TimeEntry.fromJson(Map<String, dynamic> json) {
    return TimeEntry(
      id: json['id'] ?? '',
      taskId: json['taskId'] ?? '',
      employee: User.simpleFromJson(json['employee'] ?? {}),
      workDate: json['workDate'] != null
          ? DateTime.parse(json['workDate'])
          : DateTime.now(),
      hoursSpent: (json['hoursSpent'] ?? 0).toDouble(),
      note: json['note'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }
}
