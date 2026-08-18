import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import 'package:users/core/theme/app_colors.dart';
import 'package:users/l10n/app_localizations.dart';

/// Display names + colors for contract enum values.
class Labels {
  Labels._();

  /// Localizations resolved from the ambient navigator context. Nullable so
  /// call sites keep working (with English fallbacks) before the first frame.
  static AppLocalizations? get _l10n {
    final ctx = Get.context;
    if (ctx == null) return null;
    return Localizations.of<AppLocalizations>(ctx, AppLocalizations);
  }

  static const statuses = [
    'TO_DO',
    'IN_PROGRESS',
    'IN_REVIEW',
    'APPROVED',
    'REOPENED',
    'CANCELLED',
  ];

  static const priorities = ['LOW', 'MEDIUM', 'HIGH', 'CRITICAL'];

  static const projectStatuses = ['PLANNED', 'ACTIVE', 'COMPLETED', 'CANCELLED'];

  static String status(String value) {
    final l = _l10n;
    switch (value) {
      case 'TO_DO':
        return l?.statusToDo ?? 'To Do';
      case 'IN_PROGRESS':
        return l?.statusInProgress ?? 'In Progress';
      case 'IN_REVIEW':
        return l?.statusInReview ?? 'In Review';
      case 'APPROVED':
        return l?.statusApproved ?? 'Approved';
      case 'REOPENED':
        return l?.statusReopened ?? 'Reopened';
      case 'CANCELLED':
        return l?.statusCancelled ?? 'Cancelled';
      default:
        return _title(value);
    }
  }

  /// P4-2 (D31): resolved against the active brightness so badges stay
  /// readable in dark mode (same ambient-context pattern as [_l10n]).
  static Color statusColor(String value) {
    final p = AppPalette.current;
    switch (value) {
      case 'TO_DO':
        return p.statusToDo;
      case 'IN_PROGRESS':
        return p.statusInProgress;
      case 'IN_REVIEW':
        return p.statusInReview;
      case 'APPROVED':
        return p.statusApproved;
      case 'REOPENED':
        return p.statusReopened;
      case 'CANCELLED':
        return p.statusCancelled;
      default:
        return p.statusToDo;
    }
  }

  static String priority(String value) {
    final l = _l10n;
    switch (value) {
      case 'LOW':
        return l?.priorityLow ?? 'Low';
      case 'MEDIUM':
        return l?.priorityMedium ?? 'Medium';
      case 'HIGH':
        return l?.priorityHigh ?? 'High';
      case 'CRITICAL':
        return l?.priorityCritical ?? 'Critical';
      default:
        return _title(value);
    }
  }

  static Color priorityColor(String value) {
    final p = AppPalette.current;
    switch (value) {
      case 'LOW':
        return p.statusToDo;
      case 'MEDIUM':
        return p.statusInProgress;
      case 'HIGH':
        return p.warning;
      case 'CRITICAL':
        return p.error;
      default:
        return p.statusToDo;
    }
  }

  static String role(String value) {
    final l = _l10n;
    switch (value) {
      // Only the three system enum names get friendly translated labels;
      // custom role names pass through untranslated.
      case 'ORGANIZATION_ADMIN':
        return l?.roleOrganizationAdmin ?? 'Organization Admin';
      case 'MANAGER':
        return l?.roleManager ?? 'Manager';
      case 'EMPLOYEE':
        return l?.roleEmployee ?? 'Employee';
      default:
        return _title(value);
    }
  }

  static String projectStatus(String value) {
    final l = _l10n;
    switch (value) {
      case 'PLANNED':
        return l?.projectStatusPlanned ?? 'Planned';
      case 'ACTIVE':
        return l?.projectStatusActive ?? 'Active';
      case 'COMPLETED':
        return l?.projectStatusCompleted ?? 'Completed';
      case 'CANCELLED':
        return l?.projectStatusCancelled ?? 'Cancelled';
      default:
        return _title(value);
    }
  }

  static String eventType(String value) {
    final l = _l10n;
    switch (value) {
      case 'TASK_CREATED':
        return l?.eventTaskCreated ?? 'Task Created';
      case 'TASK_UPDATED':
        return l?.eventTaskUpdated ?? 'Task Updated';
      case 'STATUS_CHANGED':
        return l?.eventStatusChanged ?? 'Status Changed';
      case 'ASSIGNEE_ADDED':
        return l?.eventAssigneeAdded ?? 'Assignee Added';
      case 'ASSIGNEE_REMOVED':
        return l?.eventAssigneeRemoved ?? 'Assignee Removed';
      case 'COMMENT_ADDED':
        return l?.eventCommentAdded ?? 'Comment Added';
      case 'ATTACHMENT_ADDED':
        return l?.eventAttachmentAdded ?? 'Attachment Added';
      case 'ATTACHMENT_DELETED':
        return l?.eventAttachmentDeleted ?? 'Attachment Deleted';
      case 'TIME_ENTRY_LOGGED':
        return l?.eventTimeEntryLogged ?? 'Time Entry Logged';
      case 'TASK_APPROVED':
        return l?.eventTaskApproved ?? 'Task Approved';
      default:
        return _title(value);
    }
  }

  static IconData eventIcon(String value) {
    switch (value) {
      case 'TASK_CREATED':
        return Icons.add_task;
      case 'TASK_UPDATED':
        return Icons.edit_note;
      case 'STATUS_CHANGED':
        return Icons.swap_horiz;
      case 'ASSIGNEE_ADDED':
        return Icons.person_add_alt;
      case 'ASSIGNEE_REMOVED':
        return Icons.person_remove_alt_1;
      case 'COMMENT_ADDED':
        return Icons.chat_bubble_outline;
      case 'ATTACHMENT_ADDED':
        return Icons.attach_file;
      case 'ATTACHMENT_DELETED':
        return Icons.link_off;
      case 'TIME_ENTRY_LOGGED':
        return Icons.timer_outlined;
      case 'TASK_APPROVED':
        return Icons.verified_outlined;
      default:
        return Icons.history;
    }
  }

  static String date(DateTime? d) =>
      d == null ? '—' : DateFormat('d MMM yyyy').format(d.toLocal());

  static String dateTime(DateTime? d) =>
      d == null ? '—' : DateFormat('d MMM yyyy, HH:mm').format(d.toLocal());

  static String hours(double h) =>
      h == h.roundToDouble() ? '${h.toInt()}h' : '${h.toStringAsFixed(1)}h';

  static String fileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  static String _title(String value) => value
      .split('_')
      .map((w) => w.isEmpty
          ? w
          : w[0].toUpperCase() + w.substring(1).toLowerCase())
      .join(' ');
}
