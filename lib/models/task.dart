import 'user.dart';

class Task {
  final String id;
  final String projectId;
  final String projectName;
  final String title;
  final String description;
  final String status; // TO_DO, IN_PROGRESS, IN_REVIEW, APPROVED, REOPENED, CANCELLED
  final String priority; // LOW, MEDIUM, HIGH, CRITICAL
  final DateTime? startDate;
  final DateTime? dueDate;
  final double? estimatedHours;
  final double totalLoggedHours;
  final bool overdue;
  final List<User> assignees;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Task({
    required this.id,
    required this.projectId,
    required this.projectName,
    required this.title,
    this.description = '',
    required this.status,
    required this.priority,
    this.startDate,
    this.dueDate,
    this.estimatedHours,
    this.totalLoggedHours = 0,
    this.overdue = false,
    this.assignees = const [],
    this.createdAt,
    this.updatedAt,
  });

  /// Parses both the list item shape (GET /tasks) and the detail shape
  /// (GET /tasks/{id}) — the list shape simply lacks description/timestamps.
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] ?? '',
      projectId: json['projectId'] ?? '',
      projectName: json['projectName'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? 'TO_DO',
      priority: json['priority'] ?? 'MEDIUM',
      startDate: _date(json['startDate']),
      dueDate: _date(json['dueDate']),
      estimatedHours: (json['estimatedHours'] as num?)?.toDouble(),
      totalLoggedHours: ((json['totalLoggedHours'] ?? 0) as num).toDouble(),
      overdue: json['overdue'] ?? false,
      assignees: ((json['assignees'] as List?) ?? const [])
          .map((e) => User.simpleFromJson(e))
          .toList(),
      createdAt: _date(json['createdAt']),
      updatedAt: _date(json['updatedAt']),
    );
  }

  static DateTime? _date(dynamic value) =>
      value == null ? null : DateTime.tryParse(value.toString());
}
