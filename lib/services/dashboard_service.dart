import 'package:users/core/api/api_client.dart';

/// GET /dashboard/manager — powers the manager-only Home cards.
class ManagerDashboard {
  final int managedTaskCount;
  final int tasksAwaitingReview;
  final int overdueTaskCount;
  final Map<String, int> tasksByStatus;

  ManagerDashboard({
    required this.managedTaskCount,
    required this.tasksAwaitingReview,
    required this.overdueTaskCount,
    required this.tasksByStatus,
  });

  factory ManagerDashboard.fromJson(Map<String, dynamic> json) {
    final byStatus = <String, int>{};
    (json['tasksByStatus'] as Map<String, dynamic>? ?? {})
        .forEach((k, v) => byStatus[k] = (v as num).toInt());
    return ManagerDashboard(
      managedTaskCount: ((json['managedTaskCount'] ?? 0) as num).toInt(),
      tasksAwaitingReview: ((json['tasksAwaitingReview'] ?? 0) as num).toInt(),
      overdueTaskCount: ((json['overdueTaskCount'] ?? 0) as num).toInt(),
      tasksByStatus: byStatus,
    );
  }
}

class DashboardService {
  final ApiClient _api;

  DashboardService(this._api);

  Future<ManagerDashboard> manager() async =>
      ManagerDashboard.fromJson(await _api.get('/dashboard/manager'));
}
