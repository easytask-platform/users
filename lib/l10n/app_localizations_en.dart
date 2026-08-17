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
}
