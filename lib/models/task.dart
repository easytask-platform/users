import 'tag.dart';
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

  /// P4-6 (D37): blocked/waiting flag — orthogonal to [status].
  final bool blocked;
  final String? blockedReason;

  /// P4-5 (D36): checklist progress, denormalized onto list + detail
  /// payloads so cards can show `2/5` without an extra request.
  final int checklistDone;
  final int checklistTotal;

  /// P4-7 (D33): whether the CALLER pinned this task to their daily focus.
  final bool pinned;
  final List<User> assignees;
  final List<Tag> tags;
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
    this.blocked = false,
    this.blockedReason,
    this.checklistDone = 0,
    this.checklistTotal = 0,
    this.pinned = false,
    this.assignees = const [],
    this.tags = const [],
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
      blocked: json['blocked'] ?? false,
      blockedReason: json['blockedReason'] as String?,
      checklistDone: ((json['checklistDone'] ?? 0) as num).toInt(),
      checklistTotal: ((json['checklistTotal'] ?? 0) as num).toInt(),
      pinned: json['pinned'] ?? false,
      assignees: ((json['assignees'] as List?) ?? const [])
          .map((e) => User.simpleFromJson(e))
          .toList(),
      tags: ((json['tags'] as List?) ?? const [])
          .map((e) => Tag.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: _date(json['createdAt']),
      updatedAt: _date(json['updatedAt']),
    );
  }

  static DateTime? _date(dynamic value) =>
      value == null ? null : DateTime.tryParse(value.toString());
}
