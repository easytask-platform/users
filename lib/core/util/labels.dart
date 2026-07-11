import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:users/core/theme/app_colors.dart';

/// Display names + colors for contract enum values.
class Labels {
  Labels._();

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
    switch (value) {
      case 'TO_DO':
        return 'To Do';
      case 'IN_PROGRESS':
        return 'In Progress';
      case 'IN_REVIEW':
        return 'In Review';
      case 'APPROVED':
        return 'Approved';
      case 'REOPENED':
        return 'Reopened';
      case 'CANCELLED':
        return 'Cancelled';
      default:
        return _title(value);
    }
  }

  static Color statusColor(String value) {
    switch (value) {
      case 'TO_DO':
        return AppColors.statusToDo;
      case 'IN_PROGRESS':
        return AppColors.statusInProgress;
      case 'IN_REVIEW':
        return AppColors.statusInReview;
      case 'APPROVED':
        return AppColors.statusApproved;
      case 'REOPENED':
        return AppColors.statusReopened;
      case 'CANCELLED':
        return AppColors.statusCancelled;
      default:
        return AppColors.statusToDo;
    }
  }

  static String priority(String value) => _title(value);

  static Color priorityColor(String value) {
    switch (value) {
      case 'LOW':
        return AppColors.statusToDo;
      case 'MEDIUM':
        return AppColors.statusInProgress;
      case 'HIGH':
        return AppColors.warning;
      case 'CRITICAL':
        return AppColors.error;
      default:
        return AppColors.statusToDo;
    }
  }

  static String role(String value) {
    switch (value) {
      case 'ORGANIZATION_ADMIN':
        return 'Organization Admin';
      case 'MANAGER':
        return 'Manager';
      case 'EMPLOYEE':
        return 'Employee';
      default:
        return _title(value);
    }
  }

  static String projectStatus(String value) => _title(value);

  static String eventType(String value) => _title(value);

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
