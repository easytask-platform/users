/// P4-5 (D36): one row of a task's checklist, ordered by [position].
class ChecklistItem {
  final String id;
  final String taskId;
  final String title;
  final bool done;
  final int position;

  ChecklistItem({
    required this.id,
    this.taskId = '',
    required this.title,
    this.done = false,
    this.position = 0,
  });

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    return ChecklistItem(
      id: json['id'] ?? '',
      taskId: json['taskId'] ?? '',
      title: json['title'] ?? '',
      done: json['done'] ?? false,
      position: ((json['position'] ?? 0) as num).toInt(),
    );
  }
}
