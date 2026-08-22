import 'package:users/core/util/labels.dart';
import 'package:users/core/util/permissions.dart';

/// Status transition matrix from the API contract, keyed by permission codes
/// (Phase 2). Mirrors the backend TaskStatusTransitions: task:manage is a full
/// override (any status → any other, managers/admins); task:execute drives the
/// employee moves, task:review the approve/reopen, task:cancel the cancel.
class TaskStatusTransitions {
  TaskStatusTransitions._();

  /// All transitions the given permission set allows from [current].
  static List<String> targetsFor(Set<String> permissions, String current) {
    // task:manage holders can move a task to any other status, in any direction.
    if (permissions.contains(Permissions.taskManage)) {
      return Labels.statuses.where((s) => s != current).toList();
    }
    final targets = <String>[];
    if (permissions.contains(Permissions.taskExecute)) {
      switch (current) {
        case 'TO_DO':
          targets.add('IN_PROGRESS');
        case 'IN_PROGRESS':
          targets.add('IN_REVIEW');
        case 'REOPENED':
          targets.addAll(['IN_PROGRESS', 'IN_REVIEW']);
      }
    }
    if (permissions.contains(Permissions.taskReview) && current == 'IN_REVIEW') {
      targets.addAll(['APPROVED', 'REOPENED']);
    }
    if (permissions.contains(Permissions.taskCancel) &&
        current != 'APPROVED' &&
        current != 'CANCELLED') {
      targets.add('CANCELLED');
    }
    // De-duplicate (REOPENED can appear from both execute and review).
    return targets.toSet().toList();
  }

  static bool isAllowed(Set<String> permissions, String from, String to) =>
      targetsFor(permissions, from).contains(to);
}
