class Project {
  final String id;
  final String name;
  final String description;
  final String status; // ACTIVE, مثلاً (لم يحدد القيم ولكننا نتركها String)
  final DateTime startDate;
  final DateTime? dueDate; // كان endDate -> dueDate
  final int progressPercent; // نسبة مئوية
  final int memberCount;
  final TaskSummary? taskSummary; // كائن مساعد

  Project({
    required this.id,
    required this.name,
    required this.description,
    required this.status,
    required this.startDate,
    this.dueDate,
    required this.progressPercent,
    required this.memberCount,
    this.taskSummary,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? 'ACTIVE',
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate'])
          : DateTime.now(),
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      progressPercent: json['progressPercent'] ?? 0,
      memberCount: json['memberCount'] ?? 0,
      taskSummary: json['taskSummary'] != null
          ? TaskSummary.fromJson(json['taskSummary'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'status': status,
      'startDate': startDate
          .toIso8601String()
          .split('T')
          .first, // API يطلب تاريخ فقط
      'dueDate': dueDate?.toIso8601String().split('T').first,
      'progressPercent': progressPercent,
      'memberCount': memberCount,
    };
  }
}

// كائن مساعد لتلخيص المهام داخل المشروع
class TaskSummary {
  final int toDo;
  final int inProgress;
  final int inReview;
  final int approved;
  final int reopened;
  final int cancelled;

  TaskSummary({
    required this.toDo,
    required this.inProgress,
    required this.inReview,
    required this.approved,
    required this.reopened,
    required this.cancelled,
  });

  factory TaskSummary.fromJson(Map<String, dynamic> json) {
    return TaskSummary(
      toDo: json['toDo'] ?? 0,
      inProgress: json['inProgress'] ?? 0,
      inReview: json['inReview'] ?? 0,
      approved: json['approved'] ?? 0,
      reopened: json['reopened'] ?? 0,
      cancelled: json['cancelled'] ?? 0,
    );
  }
}
