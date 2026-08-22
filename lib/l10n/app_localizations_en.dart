// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'EasyTask';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonSave => 'Save';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonError => 'Something went wrong';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to your workspace';

  @override
  String get loginEmail => 'Email';

  @override
  String get loginPassword => 'Password';

  @override
  String get loginButton => 'Sign in';

  @override
  String get loginFailed => 'Login failed';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get forgotTitle => 'Reset Password';

  @override
  String get forgotSubtitle =>
      'Enter your account email and we will send you a code.';

  @override
  String get forgotEmailHint => 'Email Address';

  @override
  String get forgotSendCode => 'Send Code';

  @override
  String get forgotNoAccount => 'There is no account for this email';

  @override
  String get forgotEnterEmail => 'Enter your email';

  @override
  String get forgotInvalidEmail => 'Enter a valid email address';

  @override
  String get forgotSendFailed => 'Could not send the code';

  @override
  String get codeTitle => 'Enter the Code';

  @override
  String codeSentToEmail(String email) {
    return 'We sent a code to $email.';
  }

  @override
  String get codeSentGeneric => 'We sent a code to your email.';

  @override
  String get codeHint => '000000';

  @override
  String get codeContinue => 'Continue';

  @override
  String get codeInvalid => 'That code is invalid or expired';

  @override
  String get codeEnterDigits => 'Enter the 6-digit code from the email';

  @override
  String get codeSixDigits => 'The code is 6 digits';

  @override
  String get codeVerifyFailed => 'Could not verify the code';

  @override
  String get codeResend => 'Didn\'t get it? Send a new code';

  @override
  String get codeResent => 'A new code is on its way.';

  @override
  String get codeResendFailed => 'Could not resend the code';

  @override
  String get newPasswordTitle => 'New Password';

  @override
  String get newPasswordSubtitle => 'Code verified — choose your new password.';

  @override
  String get newPasswordHint => 'New Password';

  @override
  String get newPasswordConfirmHint => 'Confirm New Password';

  @override
  String get newPasswordButton => 'Set New Password';

  @override
  String get newPasswordEnter => 'Enter a new password';

  @override
  String get newPasswordMinLength => 'Password must be at least 8 characters';

  @override
  String get newPasswordMismatch => 'Passwords do not match';

  @override
  String get newPasswordDone => 'Password set. Log in with your new password.';

  @override
  String get newPasswordFailed => 'Could not set the password';

  @override
  String get forceTitle => 'Choose your own password';

  @override
  String forceSubtitle(String email) {
    return 'Your password was set by an administrator. We\'ll email a code to $email — enter it and pick your own.';
  }

  @override
  String get forceEmailMeCode => 'Email me a code';

  @override
  String get forceLogout => 'Log out';

  @override
  String get splashUnreachable => 'Could not reach the server';

  @override
  String get splashRetry => 'Retry';

  @override
  String get navHome => 'Home';

  @override
  String get navProjects => 'Projects';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navProfile => 'Profile';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileChangePassword => 'Change Password';

  @override
  String get profileChangePasswordHint => 'We\'ll email a code to your address';

  @override
  String profileCodeSent(String email) {
    return 'Code sent to $email';
  }

  @override
  String get profileCodeSendFailed => 'Could not send the code';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileLogout => 'Logout';

  @override
  String get profileLogoutConfirmTitle => 'Log out?';

  @override
  String get profileLogoutConfirmBody => 'You will need to sign in again.';

  @override
  String get profileOrganization => 'Organization';

  @override
  String get profileRole => 'Role';

  @override
  String get loginEmailHint => 'you@company.com';

  @override
  String get loginPasswordHint => 'Your password';

  @override
  String get loginEnterEmail => 'Please enter your email';

  @override
  String get loginEnterPassword => 'Please enter your password';

  @override
  String get commonInvalidEmail => 'Enter a valid email address';

  @override
  String get profileEmail => 'Email';

  @override
  String get profileLogoutFailed => 'Logout failed';

  @override
  String get profileChangePhoto => 'Change photo';

  @override
  String get profileRemovePhoto => 'Remove photo';

  @override
  String get profilePhotoUpdated => 'Profile photo updated';

  @override
  String get profilePhotoRemoved => 'Profile photo removed';

  @override
  String get profilePhotoUpdateFailed => 'Photo update failed';

  @override
  String get profilePhotoTooLarge => 'Image must be 2 MB or smaller';

  @override
  String get profileTheme => 'Theme';

  @override
  String get profileThemeSystem => 'System default';

  @override
  String get profileThemeLight => 'Light';

  @override
  String get profileThemeDark => 'Dark';

  @override
  String get profileLanguageEnglish => 'English';

  @override
  String get profileLanguageArabic => 'العربية';

  @override
  String get commonDone => 'Done';

  @override
  String get commonOk => 'OK';

  @override
  String get commonUnexpectedError => 'Unexpected error';

  @override
  String get splashCheckConnection => 'Check your connection and try again.';

  @override
  String get statusToDo => 'To Do';

  @override
  String get statusInProgress => 'In Progress';

  @override
  String get statusInReview => 'In Review';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusReopened => 'Reopened';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityHigh => 'High';

  @override
  String get priorityCritical => 'Critical';

  @override
  String get roleOrganizationAdmin => 'Organization Admin';

  @override
  String get roleManager => 'Manager';

  @override
  String get roleEmployee => 'Employee';

  @override
  String get projectStatusPlanned => 'Planned';

  @override
  String get projectStatusActive => 'Active';

  @override
  String get projectStatusCompleted => 'Completed';

  @override
  String get projectStatusCancelled => 'Cancelled';

  @override
  String get eventTaskCreated => 'Task Created';

  @override
  String get eventTaskUpdated => 'Task Updated';

  @override
  String get eventStatusChanged => 'Status Changed';

  @override
  String get eventAssigneeAdded => 'Assignee Added';

  @override
  String get eventAssigneeRemoved => 'Assignee Removed';

  @override
  String get eventCommentAdded => 'Comment Added';

  @override
  String get eventAttachmentAdded => 'Attachment Added';

  @override
  String get eventAttachmentDeleted => 'Attachment Deleted';

  @override
  String get eventTimeEntryLogged => 'Time Entry Logged';

  @override
  String get eventTaskApproved => 'Task Approved';

  @override
  String get homeGreetingMorning => 'Good morning,';

  @override
  String get homeGreetingAfternoon => 'Good afternoon,';

  @override
  String get homeGreetingEvening => 'Good evening,';

  @override
  String get homeQuickLinks => 'Quick Links';

  @override
  String get homeUpcomingTasks => 'Upcoming Tasks';

  @override
  String get homeNoTasks => 'No tasks assigned to you yet.';

  @override
  String get homeStatAssigned => 'Assigned';

  @override
  String get homeStatOverdue => 'Overdue';

  @override
  String get homeStatUnread => 'Unread';

  @override
  String get homeStatManaged => 'Managed';

  @override
  String get homeStatToReview => 'To Review';

  @override
  String get homeStatTeamOverdue => 'Team Overdue';

  @override
  String get homeStatMyTeam => 'My Team';

  @override
  String get homeLinkCalendar => 'Calendar';

  @override
  String get homeLinkAlerts => 'Alerts';

  @override
  String get commonAll => 'All';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonRemove => 'Remove';

  @override
  String get commonSort => 'Sort';

  @override
  String get commonName => 'Name';

  @override
  String get commonDescription => 'Description';

  @override
  String get commonStatus => 'Status';

  @override
  String get commonStartDate => 'Start Date';

  @override
  String get commonDueDate => 'Due Date';

  @override
  String get commonSaveChanges => 'Save Changes';

  @override
  String get sortDueDateAsc => 'Due date ↑';

  @override
  String get sortDueDateDesc => 'Due date ↓';

  @override
  String get sortNameAZ => 'Name A–Z';

  @override
  String get sortNewest => 'Newest first';

  @override
  String get projectsSearchHint => 'Search projects…';

  @override
  String get projectsEmpty => 'No projects found.';

  @override
  String projectsDue(String date) {
    return 'Due $date';
  }

  @override
  String projectsMembersCount(int count) {
    return '$count members';
  }

  @override
  String get projDetailTitle => 'Project';

  @override
  String get projDetailEditTooltip => 'Edit project';

  @override
  String get projDetailAddMember => 'Add member';

  @override
  String projDetailMemberAdded(String name) {
    return '$name added to the project.';
  }

  @override
  String get projDetailRemoveMember => 'Remove member';

  @override
  String projDetailRemoveConfirm(String name) {
    return 'Remove $name from this project?';
  }

  @override
  String get projDetailStart => 'Start';

  @override
  String get projDetailDue => 'Due';

  @override
  String get projDetailTasksByStatus => 'Tasks by Status';

  @override
  String projDetailMembers(int count) {
    return 'Members ($count)';
  }

  @override
  String get projDetailNoMembers => 'No members yet.';

  @override
  String get viewList => 'List';

  @override
  String get viewKanban => 'Kanban';

  @override
  String get viewCalendar => 'Calendar';

  @override
  String get editProjTitleEdit => 'Edit Project';

  @override
  String get editProjTitleNew => 'New Project';

  @override
  String get editProjCheckDates => 'Check the dates';

  @override
  String get editProjDueBeforeStart => 'Due date must be after the start date';

  @override
  String get editProjUpdated => 'Project updated.';

  @override
  String get editProjCreated => 'Project created.';

  @override
  String get editProjEnterName => 'Enter a project name';

  @override
  String get editProjNameHint => 'Project name';

  @override
  String get editProjDescHint => 'What is this project about?';

  @override
  String get editProjCreate => 'Create Project';

  @override
  String get teamSearchHint => 'Search team members…';

  @override
  String get teamEmpty => 'No team members visible to you.';

  @override
  String get teamInactive => 'Inactive';

  @override
  String get commonPriority => 'Priority';

  @override
  String get commonProject => 'Project';

  @override
  String get commonFrom => 'From';

  @override
  String get commonTo => 'To';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonDeleteFailed => 'Delete failed';

  @override
  String get tasksNewTask => 'New Task';

  @override
  String tasksOfUser(String name) {
    return '$name\'s Tasks';
  }

  @override
  String get tasksFilters => 'Filters';

  @override
  String get tasksSearchHint => 'Search tasks…';

  @override
  String get tasksEmptyFiltered => 'No tasks match your filters.';

  @override
  String get tasksClearAll => 'Clear all';

  @override
  String get tasksAnyProject => 'Any project';

  @override
  String get tasksTag => 'Tag';

  @override
  String get tasksAllTags => 'All tags';

  @override
  String get tasksAssignee => 'Assignee';

  @override
  String get tasksFilterByAssignee => 'Filter by assignee';

  @override
  String get tasksAnyone => 'Anyone';

  @override
  String get tasksSelectedUser => 'Selected user';

  @override
  String get tasksOverdueOnly => 'Overdue only';

  @override
  String get tasksApplyFilters => 'Apply Filters';

  @override
  String get tasksChangeStatus => 'Change status';

  @override
  String get tasksPermissionDenied => 'Permission Denied';

  @override
  String get tasksOwnTasksOnly => 'You can only view your own tasks.';

  @override
  String get kanbanLoadMoreFailed => 'Could not load more';

  @override
  String kanbanEmptyColumn(String status) {
    return 'No $status tasks';
  }

  @override
  String get calMonth => 'Month';

  @override
  String get calWeek => 'Week';

  @override
  String get calEmptyDate => 'No tasks on this date.';

  @override
  String get taskDetailTitle => 'Task';

  @override
  String get taskDetailEditTooltip => 'Edit task';

  @override
  String get taskTabComments => 'Comments';

  @override
  String get taskTabFiles => 'Files';

  @override
  String get taskTabTime => 'Time';

  @override
  String get taskTabActivity => 'Activity';

  @override
  String taskNowStatus(String status) {
    return 'Task is now $status.';
  }

  @override
  String get taskAlreadyChanged => 'Task already changed';

  @override
  String get taskStatusChangeFailed => 'Status change failed';

  @override
  String get taskLogged => 'Logged';

  @override
  String get taskAssignees => 'Assignees';

  @override
  String get taskChecklist => 'Checklist';

  @override
  String checklistProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String checklistProgressSemantics(int done, int total) {
    return 'Checklist: $done of $total items done';
  }

  @override
  String get checklistAddHint => 'Add checklist item…';

  @override
  String get checklistEmpty => 'No checklist items yet.';

  @override
  String get checklistRename => 'Rename';

  @override
  String get checklistRenameTitle => 'Rename item';

  @override
  String get checklistMoveUp => 'Move up';

  @override
  String get checklistMoveDown => 'Move down';

  @override
  String get checklistDeleteTitle => 'Delete checklist item?';

  @override
  String checklistDeleteMessage(String title) {
    return '\"$title\" will be removed from this task\'s checklist.';
  }

  @override
  String get checklistUpdateFailed => 'Checklist update failed';

  @override
  String get taskBlockedBadge => 'Blocked';

  @override
  String get taskBlockTooltip => 'Mark as blocked';

  @override
  String get taskUnblockTooltip => 'Unblock';

  @override
  String get blockSheetTitle => 'Block this task';

  @override
  String get blockSheetHint => 'What\'s blocking this task?';

  @override
  String get blockReasonRequired => 'A reason is required to block a task.';

  @override
  String get blockConfirm => 'Block';

  @override
  String get unblockTitle => 'Unblock this task?';

  @override
  String get unblockMessage =>
      'The blocker will be cleared and the task marked as workable again.';

  @override
  String get taskBlockedNow => 'Task marked as blocked.';

  @override
  String get taskUnblockedNow => 'Task unblocked.';

  @override
  String get taskBlockFailed => 'Couldn\'t update the blocked flag';

  @override
  String get homeDailyFocus => 'Daily focus';

  @override
  String get focusPinTooltip => 'Pin to daily focus';

  @override
  String get focusUnpinTooltip => 'Unpin from daily focus';

  @override
  String get focusPinFailed => 'Couldn\'t update pin';

  @override
  String get actionStartTask => 'Start Task';

  @override
  String get actionResumeWork => 'Resume Work';

  @override
  String get actionSubmitReview => 'Submit for Review';

  @override
  String get actionApprove => 'Approve';

  @override
  String get actionReopen => 'Reopen';

  @override
  String get actionCancelTask => 'Cancel Task';

  @override
  String get statusSheetTitle => 'Change Status';

  @override
  String get statusSheetReopenHint =>
      'Why is this task being reopened? (optional)';

  @override
  String get statusSheetCancelHint =>
      'Why is this task being cancelled? (optional)';

  @override
  String get reviewTitle => 'Review Queue';

  @override
  String get reviewSearchHint => 'Search submitted tasks…';

  @override
  String get reviewAnyAssignee => 'Any assignee';

  @override
  String get reviewEmpty => 'Nothing waiting for review. Great job!';

  @override
  String reviewApproved(String title) {
    return '\"$title\" approved.';
  }

  @override
  String reviewReopened(String title) {
    return '\"$title\" reopened.';
  }

  @override
  String get reviewActionFailed => 'Review action failed';

  @override
  String get reviewButton => 'Review';

  @override
  String reviewHoursLogged(String hours) {
    return '$hours logged';
  }

  @override
  String get reviewNoteLabel => 'Note (required to reopen)';

  @override
  String get reviewNoteHint => 'Feedback for the assignees…';

  @override
  String get reviewNoteRequired => 'Tell the assignees what needs changing';

  @override
  String get commentsSendFailed => 'Comment failed';

  @override
  String get commentsEditTitle => 'Edit Comment';

  @override
  String get commentsEditFailed => 'Edit failed';

  @override
  String get commentsDeleteTitle => 'Delete comment';

  @override
  String get commentsDeleteBody => 'This comment will be permanently deleted.';

  @override
  String get commentsDeleteBodyWithReplies =>
      'This comment and its replies will be permanently deleted.';

  @override
  String get commentsEmpty => 'No comments yet. Start the conversation!';

  @override
  String get commentsAddHint => 'Add a comment…';

  @override
  String get commentsEdited => 'edited';

  @override
  String get commentsReply => 'Reply';

  @override
  String commentsReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get commentsCancelReply => 'Cancel reply';

  @override
  String get commentsMentionSuggestions => 'Mention a member';

  @override
  String get attachPickerFailed => 'Could not open the file picker';

  @override
  String get attachUnreadableTitle => 'File could not be read';

  @override
  String attachUnreadableMsg(String name) {
    return 'Couldn\'t read $name. Try a different file or copy it to local storage first.';
  }

  @override
  String get attachTooLargeTitle => 'File too large';

  @override
  String attachTooLargeMsg(String name, String size) {
    return '$name is $size — the limit is 10 MB.';
  }

  @override
  String attachUploaded(String name) {
    return '$name uploaded.';
  }

  @override
  String get attachUploadFailed => 'Upload failed';

  @override
  String get attachDownloaded => 'Downloaded';

  @override
  String attachSavedTo(String path) {
    return 'Saved to $path';
  }

  @override
  String get attachDownloadFailed => 'Download failed';

  @override
  String get attachDeleteTitle => 'Delete attachment';

  @override
  String attachDeleteConfirm(String name) {
    return 'Delete $name?';
  }

  @override
  String get attachEmpty => 'No attachments yet.';

  @override
  String get attachUploading => 'Uploading…';

  @override
  String get attachUploadButton => 'Upload File (max 10 MB)';

  @override
  String get attachDownloadTooltip => 'Download';

  @override
  String get timeSaveFailed => 'Could not save time entry';

  @override
  String get timeDeleteTitle => 'Delete time entry';

  @override
  String timeDeleteConfirm(String hours, String date) {
    return 'Delete $hours on $date?';
  }

  @override
  String timeLoggedToast(String hours) {
    return 'Logged $hours.';
  }

  @override
  String get timeLogFailed => 'Could not log time';

  @override
  String get timeEstimated => 'Estimated';

  @override
  String get timeEmpty => 'No time logged yet.';

  @override
  String get timeManualEntry => 'Manual Entry';

  @override
  String get timeStartTimer => 'Start Timer';

  @override
  String get timeLogTitle => 'Log Time';

  @override
  String get timeEditTitle => 'Edit Time Entry';

  @override
  String get timeWorkDate => 'Work Date';

  @override
  String get timeHoursInvalid => 'Enter hours as a positive number';

  @override
  String get timeHoursMax => 'Max 24 hours per entry';

  @override
  String get timeHoursSpent => 'Hours Spent';

  @override
  String get timeNoteOptional => 'Note (optional)';

  @override
  String get timeTimerRunning => 'Timer running…';

  @override
  String get timeTimerPaused => 'Paused';

  @override
  String get timeTimerHint => 'What are you working on?';

  @override
  String get timePause => 'Pause';

  @override
  String get timeResume => 'Resume';

  @override
  String get timeStopSave => 'Stop & Save';

  @override
  String get timeDiscard => 'Discard';

  @override
  String get activityEmpty => 'No activity recorded yet.';

  @override
  String get editTaskLoadProjectsFailed => 'Could not load projects';

  @override
  String get editTaskChooseProject => 'Choose a project first';

  @override
  String get editTaskMissingProject => 'Missing project';

  @override
  String get editTaskInvalidNumber => 'Enter a valid number';

  @override
  String get editTaskUpdated => 'Task updated.';

  @override
  String get editTaskCreated => 'Task created.';

  @override
  String get editTaskConflict => 'Task can no longer be edited';

  @override
  String get editTaskTitleEdit => 'Edit Task';

  @override
  String get editTaskTitleNew => 'New Task';

  @override
  String get editTaskProjectHint => 'Choose a project';

  @override
  String get editTaskEnterTitle => 'Enter a title';

  @override
  String get editTaskTitleMin => 'Title must be at least 3 characters';

  @override
  String get editTaskTitleLabel => 'Title';

  @override
  String get editTaskHoursPositive => 'Enter a positive number of hours';

  @override
  String get editTaskEstimatedHours => 'Estimated Hours';

  @override
  String get editTaskTapAssign => 'Tap to assign people';

  @override
  String get editTaskTags => 'Tags';

  @override
  String get editTaskCreate => 'Create Task';

  @override
  String attachUnreadableBody(String name) {
    return 'Couldn\'t read $name. Try a different file or copy it to local storage first.';
  }

  @override
  String attachTooLargeBody(String name, String size) {
    return '$name is $size — the limit is 10 MB.';
  }

  @override
  String get attachDownloadedTitle => 'Downloaded';

  @override
  String get attachDeleteTooltip => 'Delete';

  @override
  String timeLogged(String hours) {
    return 'Logged $hours.';
  }

  @override
  String get timeLoggedLabel => 'Logged';

  @override
  String get timeEstimatedLabel => 'Estimated';

  @override
  String get timerRunning => 'Timer running…';

  @override
  String get timerPaused => 'Paused';

  @override
  String get timerNoteHint => 'What are you working on?';

  @override
  String get timerStopSave => 'Stop & Save';

  @override
  String get timerDiscard => 'Discard';

  @override
  String notifTitleCount(int count) {
    return 'Notifications ($count)';
  }

  @override
  String get notifFilterTooltip => 'Filter';

  @override
  String get notifFilterRead => 'Read';

  @override
  String get notifMarkAllTooltip => 'Mark all as read';

  @override
  String get notifMarkAllDone => 'All notifications marked as read.';

  @override
  String get notifMarkReadTooltip => 'Mark as read';

  @override
  String get notifMarkReadFailed => 'Could not mark as read';

  @override
  String get notifEmpty => 'Nothing here — you are all caught up!';

  @override
  String get stateServerUnreachable => 'Can\'t reach the server';

  @override
  String get stateTryAgain => 'Try again';

  @override
  String get stateLoadMoreRetry => 'Couldn’t load more — retry';

  @override
  String get spineCancelledSub => 'This task was stopped before completion.';

  @override
  String get spineReopened => 'Reopened — back in progress';

  @override
  String get badgeOverdue => 'Overdue';

  @override
  String pickerDoneCount(int count) {
    return 'Done ($count)';
  }

  @override
  String get pickerSearchHint => 'Search by name or email…';

  @override
  String get pickerNoUsers => 'No users found.';

  @override
  String get pickerLoadMoreFailed => 'Could not load more';

  @override
  String get pageNotFound => 'Page not found';

  @override
  String get summaryTitle => 'My week';

  @override
  String get summaryPreviousWeek => 'Previous week';

  @override
  String get summaryNextWeek => 'Next week';

  @override
  String get summaryCompleted => 'Completed';

  @override
  String get summaryOverdue => 'Overdue';

  @override
  String get summaryUpcoming => 'Upcoming';

  @override
  String get summaryNoCompleted => 'Nothing completed this week yet.';

  @override
  String get summaryNoOverdue => 'No overdue tasks — nicely done.';

  @override
  String get summaryNoUpcoming => 'Nothing due this week.';

  @override
  String get homeLinkMyWeek => 'My week';

  @override
  String get savedFiltersSaveCurrent => 'Save current filters';

  @override
  String get savedFiltersName => 'Filter name';

  @override
  String get savedFiltersNameHint => 'e.g. High priority in review';

  @override
  String get savedFiltersSaved => 'Filter saved';

  @override
  String get savedFiltersSaveFailed => 'Could not save the filter';

  @override
  String get savedFiltersDeleteTitle => 'Delete filter';

  @override
  String savedFiltersDeleteConfirm(String name) {
    return 'Delete the saved filter \"$name\"?';
  }

  @override
  String get savedFiltersDeleted => 'Filter deleted';

  @override
  String get savedFiltersEmptyName => 'Enter a name for this filter';
}
