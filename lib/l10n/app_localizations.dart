import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'EasyTask'**
  String get appName;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get commonLoading;

  /// No description provided for @commonError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get commonError;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your workspace'**
  String get loginSubtitle;

  /// No description provided for @loginEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get loginEmail;

  /// No description provided for @loginPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPassword;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginButton;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed'**
  String get loginFailed;

  /// No description provided for @loginForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get loginForgotPassword;

  /// No description provided for @forgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get forgotTitle;

  /// No description provided for @forgotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your account email and we will send you a code.'**
  String get forgotSubtitle;

  /// No description provided for @forgotEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get forgotEmailHint;

  /// No description provided for @forgotSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send Code'**
  String get forgotSendCode;

  /// No description provided for @forgotNoAccount.
  ///
  /// In en, this message translates to:
  /// **'There is no account for this email'**
  String get forgotNoAccount;

  /// No description provided for @forgotEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get forgotEnterEmail;

  /// No description provided for @forgotInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get forgotInvalidEmail;

  /// No description provided for @forgotSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the code'**
  String get forgotSendFailed;

  /// No description provided for @codeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the Code'**
  String get codeTitle;

  /// No description provided for @codeSentToEmail.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to {email}.'**
  String codeSentToEmail(String email);

  /// No description provided for @codeSentGeneric.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to your email.'**
  String get codeSentGeneric;

  /// No description provided for @codeHint.
  ///
  /// In en, this message translates to:
  /// **'000000'**
  String get codeHint;

  /// No description provided for @codeContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get codeContinue;

  /// No description provided for @codeInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code is invalid or expired'**
  String get codeInvalid;

  /// No description provided for @codeEnterDigits.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code from the email'**
  String get codeEnterDigits;

  /// No description provided for @codeSixDigits.
  ///
  /// In en, this message translates to:
  /// **'The code is 6 digits'**
  String get codeSixDigits;

  /// No description provided for @codeVerifyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not verify the code'**
  String get codeVerifyFailed;

  /// No description provided for @codeResend.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t get it? Send a new code'**
  String get codeResend;

  /// No description provided for @codeResent.
  ///
  /// In en, this message translates to:
  /// **'A new code is on its way.'**
  String get codeResent;

  /// No description provided for @codeResendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not resend the code'**
  String get codeResendFailed;

  /// No description provided for @newPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPasswordTitle;

  /// No description provided for @newPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Code verified — choose your new password.'**
  String get newPasswordSubtitle;

  /// No description provided for @newPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPasswordHint;

  /// No description provided for @newPasswordConfirmHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get newPasswordConfirmHint;

  /// No description provided for @newPasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Set New Password'**
  String get newPasswordButton;

  /// No description provided for @newPasswordEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter a new password'**
  String get newPasswordEnter;

  /// No description provided for @newPasswordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get newPasswordMinLength;

  /// No description provided for @newPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get newPasswordMismatch;

  /// No description provided for @newPasswordDone.
  ///
  /// In en, this message translates to:
  /// **'Password set. Log in with your new password.'**
  String get newPasswordDone;

  /// No description provided for @newPasswordFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not set the password'**
  String get newPasswordFailed;

  /// No description provided for @forceTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your own password'**
  String get forceTitle;

  /// No description provided for @forceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your password was set by an administrator. We\'ll email a code to {email} — enter it and pick your own.'**
  String forceSubtitle(String email);

  /// No description provided for @forceEmailMeCode.
  ///
  /// In en, this message translates to:
  /// **'Email me a code'**
  String get forceEmailMeCode;

  /// No description provided for @forceLogout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get forceLogout;

  /// No description provided for @splashUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server'**
  String get splashUnreachable;

  /// No description provided for @splashRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get splashRetry;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navProjects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get navProjects;

  /// No description provided for @navTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get navTasks;

  /// No description provided for @navNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get profileChangePassword;

  /// No description provided for @profileChangePasswordHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll email a code to your address'**
  String get profileChangePasswordHint;

  /// No description provided for @profileCodeSent.
  ///
  /// In en, this message translates to:
  /// **'Code sent to {email}'**
  String profileCodeSent(String email);

  /// No description provided for @profileCodeSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the code'**
  String get profileCodeSendFailed;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @profileLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get profileLogout;

  /// No description provided for @profileLogoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get profileLogoutConfirmTitle;

  /// No description provided for @profileLogoutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in again.'**
  String get profileLogoutConfirmBody;

  /// No description provided for @profileOrganization.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get profileOrganization;

  /// No description provided for @profileRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get profileRole;

  /// No description provided for @loginEmailHint.
  ///
  /// In en, this message translates to:
  /// **'you@company.com'**
  String get loginEmailHint;

  /// No description provided for @loginPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get loginPasswordHint;

  /// No description provided for @loginEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get loginEnterEmail;

  /// No description provided for @loginEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get loginEnterPassword;

  /// No description provided for @commonInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get commonInvalidEmail;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @profileLogoutFailed.
  ///
  /// In en, this message translates to:
  /// **'Logout failed'**
  String get profileLogoutFailed;

  /// No description provided for @profileChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get profileChangePhoto;

  /// No description provided for @profileRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get profileRemovePhoto;

  /// No description provided for @profilePhotoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile photo updated'**
  String get profilePhotoUpdated;

  /// No description provided for @profilePhotoRemoved.
  ///
  /// In en, this message translates to:
  /// **'Profile photo removed'**
  String get profilePhotoRemoved;

  /// No description provided for @profilePhotoUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Photo update failed'**
  String get profilePhotoUpdateFailed;

  /// No description provided for @profilePhotoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Image must be 2 MB or smaller'**
  String get profilePhotoTooLarge;

  /// No description provided for @profileTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get profileTheme;

  /// No description provided for @profileThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get profileThemeSystem;

  /// No description provided for @profileThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get profileThemeLight;

  /// No description provided for @profileThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get profileThemeDark;

  /// No description provided for @profileLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get profileLanguageEnglish;

  /// No description provided for @profileLanguageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get profileLanguageArabic;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonUnexpectedError.
  ///
  /// In en, this message translates to:
  /// **'Unexpected error'**
  String get commonUnexpectedError;

  /// No description provided for @splashCheckConnection.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get splashCheckConnection;

  /// No description provided for @statusToDo.
  ///
  /// In en, this message translates to:
  /// **'To Do'**
  String get statusToDo;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get statusInProgress;

  /// No description provided for @statusInReview.
  ///
  /// In en, this message translates to:
  /// **'In Review'**
  String get statusInReview;

  /// No description provided for @statusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get statusApproved;

  /// No description provided for @statusReopened.
  ///
  /// In en, this message translates to:
  /// **'Reopened'**
  String get statusReopened;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// No description provided for @priorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get priorityMedium;

  /// No description provided for @priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// No description provided for @priorityCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get priorityCritical;

  /// No description provided for @roleOrganizationAdmin.
  ///
  /// In en, this message translates to:
  /// **'Organization Admin'**
  String get roleOrganizationAdmin;

  /// No description provided for @roleManager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get roleManager;

  /// No description provided for @roleEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get roleEmployee;

  /// No description provided for @projectStatusPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get projectStatusPlanned;

  /// No description provided for @projectStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get projectStatusActive;

  /// No description provided for @projectStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get projectStatusCompleted;

  /// No description provided for @projectStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get projectStatusCancelled;

  /// No description provided for @eventTaskCreated.
  ///
  /// In en, this message translates to:
  /// **'Task Created'**
  String get eventTaskCreated;

  /// No description provided for @eventTaskUpdated.
  ///
  /// In en, this message translates to:
  /// **'Task Updated'**
  String get eventTaskUpdated;

  /// No description provided for @eventStatusChanged.
  ///
  /// In en, this message translates to:
  /// **'Status Changed'**
  String get eventStatusChanged;

  /// No description provided for @eventAssigneeAdded.
  ///
  /// In en, this message translates to:
  /// **'Assignee Added'**
  String get eventAssigneeAdded;

  /// No description provided for @eventAssigneeRemoved.
  ///
  /// In en, this message translates to:
  /// **'Assignee Removed'**
  String get eventAssigneeRemoved;

  /// No description provided for @eventCommentAdded.
  ///
  /// In en, this message translates to:
  /// **'Comment Added'**
  String get eventCommentAdded;

  /// No description provided for @eventAttachmentAdded.
  ///
  /// In en, this message translates to:
  /// **'Attachment Added'**
  String get eventAttachmentAdded;

  /// No description provided for @eventAttachmentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Attachment Deleted'**
  String get eventAttachmentDeleted;

  /// No description provided for @eventTimeEntryLogged.
  ///
  /// In en, this message translates to:
  /// **'Time Entry Logged'**
  String get eventTimeEntryLogged;

  /// No description provided for @eventTaskApproved.
  ///
  /// In en, this message translates to:
  /// **'Task Approved'**
  String get eventTaskApproved;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning,'**
  String get homeGreetingMorning;

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon,'**
  String get homeGreetingAfternoon;

  /// No description provided for @homeGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening,'**
  String get homeGreetingEvening;

  /// No description provided for @homeQuickLinks.
  ///
  /// In en, this message translates to:
  /// **'Quick Links'**
  String get homeQuickLinks;

  /// No description provided for @homeUpcomingTasks.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Tasks'**
  String get homeUpcomingTasks;

  /// No description provided for @homeNoTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks assigned to you yet.'**
  String get homeNoTasks;

  /// No description provided for @homeStatAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get homeStatAssigned;

  /// No description provided for @homeStatOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get homeStatOverdue;

  /// No description provided for @homeStatUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get homeStatUnread;

  /// No description provided for @homeStatManaged.
  ///
  /// In en, this message translates to:
  /// **'Managed'**
  String get homeStatManaged;

  /// No description provided for @homeStatToReview.
  ///
  /// In en, this message translates to:
  /// **'To Review'**
  String get homeStatToReview;

  /// No description provided for @homeStatTeamOverdue.
  ///
  /// In en, this message translates to:
  /// **'Team Overdue'**
  String get homeStatTeamOverdue;

  /// No description provided for @homeStatMyTeam.
  ///
  /// In en, this message translates to:
  /// **'My Team'**
  String get homeStatMyTeam;

  /// No description provided for @homeLinkCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get homeLinkCalendar;

  /// No description provided for @homeLinkAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get homeLinkAlerts;

  /// No description provided for @commonAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get commonAll;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get commonRemove;

  /// No description provided for @commonSort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get commonSort;

  /// No description provided for @commonName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get commonName;

  /// No description provided for @commonDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get commonDescription;

  /// No description provided for @commonStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get commonStatus;

  /// No description provided for @commonStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get commonStartDate;

  /// No description provided for @commonDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due Date'**
  String get commonDueDate;

  /// No description provided for @commonSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get commonSaveChanges;

  /// No description provided for @sortDueDateAsc.
  ///
  /// In en, this message translates to:
  /// **'Due date ↑'**
  String get sortDueDateAsc;

  /// No description provided for @sortDueDateDesc.
  ///
  /// In en, this message translates to:
  /// **'Due date ↓'**
  String get sortDueDateDesc;

  /// No description provided for @sortNameAZ.
  ///
  /// In en, this message translates to:
  /// **'Name A–Z'**
  String get sortNameAZ;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get sortNewest;

  /// No description provided for @projectsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search projects…'**
  String get projectsSearchHint;

  /// No description provided for @projectsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No projects found.'**
  String get projectsEmpty;

  /// No description provided for @projectsDue.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String projectsDue(String date);

  /// No description provided for @projectsMembersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} members'**
  String projectsMembersCount(int count);

  /// No description provided for @projDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get projDetailTitle;

  /// No description provided for @projDetailEditTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit project'**
  String get projDetailEditTooltip;

  /// No description provided for @projDetailAddMember.
  ///
  /// In en, this message translates to:
  /// **'Add member'**
  String get projDetailAddMember;

  /// No description provided for @projDetailMemberAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added to the project.'**
  String projDetailMemberAdded(String name);

  /// No description provided for @projDetailRemoveMember.
  ///
  /// In en, this message translates to:
  /// **'Remove member'**
  String get projDetailRemoveMember;

  /// No description provided for @projDetailRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from this project?'**
  String projDetailRemoveConfirm(String name);

  /// No description provided for @projDetailStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get projDetailStart;

  /// No description provided for @projDetailDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get projDetailDue;

  /// No description provided for @projDetailTasksByStatus.
  ///
  /// In en, this message translates to:
  /// **'Tasks by Status'**
  String get projDetailTasksByStatus;

  /// No description provided for @projDetailMembers.
  ///
  /// In en, this message translates to:
  /// **'Members ({count})'**
  String projDetailMembers(int count);

  /// No description provided for @projDetailNoMembers.
  ///
  /// In en, this message translates to:
  /// **'No members yet.'**
  String get projDetailNoMembers;

  /// No description provided for @viewList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get viewList;

  /// No description provided for @viewKanban.
  ///
  /// In en, this message translates to:
  /// **'Kanban'**
  String get viewKanban;

  /// No description provided for @viewCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get viewCalendar;

  /// No description provided for @editProjTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Project'**
  String get editProjTitleEdit;

  /// No description provided for @editProjTitleNew.
  ///
  /// In en, this message translates to:
  /// **'New Project'**
  String get editProjTitleNew;

  /// No description provided for @editProjCheckDates.
  ///
  /// In en, this message translates to:
  /// **'Check the dates'**
  String get editProjCheckDates;

  /// No description provided for @editProjDueBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'Due date must be after the start date'**
  String get editProjDueBeforeStart;

  /// No description provided for @editProjUpdated.
  ///
  /// In en, this message translates to:
  /// **'Project updated.'**
  String get editProjUpdated;

  /// No description provided for @editProjCreated.
  ///
  /// In en, this message translates to:
  /// **'Project created.'**
  String get editProjCreated;

  /// No description provided for @editProjEnterName.
  ///
  /// In en, this message translates to:
  /// **'Enter a project name'**
  String get editProjEnterName;

  /// No description provided for @editProjNameHint.
  ///
  /// In en, this message translates to:
  /// **'Project name'**
  String get editProjNameHint;

  /// No description provided for @editProjDescHint.
  ///
  /// In en, this message translates to:
  /// **'What is this project about?'**
  String get editProjDescHint;

  /// No description provided for @editProjCreate.
  ///
  /// In en, this message translates to:
  /// **'Create Project'**
  String get editProjCreate;

  /// No description provided for @teamSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search team members…'**
  String get teamSearchHint;

  /// No description provided for @teamEmpty.
  ///
  /// In en, this message translates to:
  /// **'No team members visible to you.'**
  String get teamEmpty;

  /// No description provided for @teamInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get teamInactive;

  /// No description provided for @commonPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get commonPriority;

  /// No description provided for @commonProject.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get commonProject;

  /// No description provided for @commonFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get commonFrom;

  /// No description provided for @commonTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get commonTo;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Delete failed'**
  String get commonDeleteFailed;

  /// No description provided for @tasksNewTask.
  ///
  /// In en, this message translates to:
  /// **'New Task'**
  String get tasksNewTask;

  /// No description provided for @tasksOfUser.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s Tasks'**
  String tasksOfUser(String name);

  /// No description provided for @tasksFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get tasksFilters;

  /// No description provided for @tasksSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search tasks…'**
  String get tasksSearchHint;

  /// No description provided for @tasksEmptyFiltered.
  ///
  /// In en, this message translates to:
  /// **'No tasks match your filters.'**
  String get tasksEmptyFiltered;

  /// No description provided for @tasksClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get tasksClearAll;

  /// No description provided for @tasksAnyProject.
  ///
  /// In en, this message translates to:
  /// **'Any project'**
  String get tasksAnyProject;

  /// No description provided for @tasksTag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get tasksTag;

  /// No description provided for @tasksAllTags.
  ///
  /// In en, this message translates to:
  /// **'All tags'**
  String get tasksAllTags;

  /// No description provided for @tasksAssignee.
  ///
  /// In en, this message translates to:
  /// **'Assignee'**
  String get tasksAssignee;

  /// No description provided for @tasksFilterByAssignee.
  ///
  /// In en, this message translates to:
  /// **'Filter by assignee'**
  String get tasksFilterByAssignee;

  /// No description provided for @tasksAnyone.
  ///
  /// In en, this message translates to:
  /// **'Anyone'**
  String get tasksAnyone;

  /// No description provided for @tasksSelectedUser.
  ///
  /// In en, this message translates to:
  /// **'Selected user'**
  String get tasksSelectedUser;

  /// No description provided for @tasksOverdueOnly.
  ///
  /// In en, this message translates to:
  /// **'Overdue only'**
  String get tasksOverdueOnly;

  /// No description provided for @tasksApplyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get tasksApplyFilters;

  /// No description provided for @tasksChangeStatus.
  ///
  /// In en, this message translates to:
  /// **'Change status'**
  String get tasksChangeStatus;

  /// No description provided for @tasksPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission Denied'**
  String get tasksPermissionDenied;

  /// No description provided for @tasksOwnTasksOnly.
  ///
  /// In en, this message translates to:
  /// **'You can only view your own tasks.'**
  String get tasksOwnTasksOnly;

  /// No description provided for @kanbanLoadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load more'**
  String get kanbanLoadMoreFailed;

  /// No description provided for @kanbanEmptyColumn.
  ///
  /// In en, this message translates to:
  /// **'No {status} tasks'**
  String kanbanEmptyColumn(String status);

  /// No description provided for @calMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get calMonth;

  /// No description provided for @calWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get calWeek;

  /// No description provided for @calEmptyDate.
  ///
  /// In en, this message translates to:
  /// **'No tasks on this date.'**
  String get calEmptyDate;

  /// No description provided for @taskDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get taskDetailTitle;

  /// No description provided for @taskDetailEditTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get taskDetailEditTooltip;

  /// No description provided for @taskTabComments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get taskTabComments;

  /// No description provided for @taskTabFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get taskTabFiles;

  /// No description provided for @taskTabTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get taskTabTime;

  /// No description provided for @taskTabActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get taskTabActivity;

  /// No description provided for @taskNowStatus.
  ///
  /// In en, this message translates to:
  /// **'Task is now {status}.'**
  String taskNowStatus(String status);

  /// No description provided for @taskAlreadyChanged.
  ///
  /// In en, this message translates to:
  /// **'Task already changed'**
  String get taskAlreadyChanged;

  /// No description provided for @taskStatusChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Status change failed'**
  String get taskStatusChangeFailed;

  /// No description provided for @taskLogged.
  ///
  /// In en, this message translates to:
  /// **'Logged'**
  String get taskLogged;

  /// No description provided for @taskAssignees.
  ///
  /// In en, this message translates to:
  /// **'Assignees'**
  String get taskAssignees;

  /// No description provided for @taskChecklist.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get taskChecklist;

  /// No description provided for @checklistProgress.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total}'**
  String checklistProgress(int done, int total);

  /// No description provided for @checklistProgressSemantics.
  ///
  /// In en, this message translates to:
  /// **'Checklist: {done} of {total} items done'**
  String checklistProgressSemantics(int done, int total);

  /// No description provided for @checklistAddHint.
  ///
  /// In en, this message translates to:
  /// **'Add checklist item…'**
  String get checklistAddHint;

  /// No description provided for @checklistEmpty.
  ///
  /// In en, this message translates to:
  /// **'No checklist items yet.'**
  String get checklistEmpty;

  /// No description provided for @checklistRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get checklistRename;

  /// No description provided for @checklistRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename item'**
  String get checklistRenameTitle;

  /// No description provided for @checklistMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get checklistMoveUp;

  /// No description provided for @checklistMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get checklistMoveDown;

  /// No description provided for @checklistDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete checklist item?'**
  String get checklistDeleteTitle;

  /// No description provided for @checklistDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will be removed from this task\'s checklist.'**
  String checklistDeleteMessage(String title);

  /// No description provided for @checklistUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Checklist update failed'**
  String get checklistUpdateFailed;

  /// No description provided for @taskBlockedBadge.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get taskBlockedBadge;

  /// No description provided for @taskBlockTooltip.
  ///
  /// In en, this message translates to:
  /// **'Mark as blocked'**
  String get taskBlockTooltip;

  /// No description provided for @taskUnblockTooltip.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get taskUnblockTooltip;

  /// No description provided for @blockSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Block this task'**
  String get blockSheetTitle;

  /// No description provided for @blockSheetHint.
  ///
  /// In en, this message translates to:
  /// **'What\'s blocking this task?'**
  String get blockSheetHint;

  /// No description provided for @blockReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'A reason is required to block a task.'**
  String get blockReasonRequired;

  /// No description provided for @blockConfirm.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get blockConfirm;

  /// No description provided for @unblockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unblock this task?'**
  String get unblockTitle;

  /// No description provided for @unblockMessage.
  ///
  /// In en, this message translates to:
  /// **'The blocker will be cleared and the task marked as workable again.'**
  String get unblockMessage;

  /// No description provided for @taskBlockedNow.
  ///
  /// In en, this message translates to:
  /// **'Task marked as blocked.'**
  String get taskBlockedNow;

  /// No description provided for @taskUnblockedNow.
  ///
  /// In en, this message translates to:
  /// **'Task unblocked.'**
  String get taskUnblockedNow;

  /// No description provided for @taskBlockFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update the blocked flag'**
  String get taskBlockFailed;

  /// No description provided for @homeDailyFocus.
  ///
  /// In en, this message translates to:
  /// **'Daily focus'**
  String get homeDailyFocus;

  /// No description provided for @focusPinTooltip.
  ///
  /// In en, this message translates to:
  /// **'Pin to daily focus'**
  String get focusPinTooltip;

  /// No description provided for @focusUnpinTooltip.
  ///
  /// In en, this message translates to:
  /// **'Unpin from daily focus'**
  String get focusUnpinTooltip;

  /// No description provided for @focusPinFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update pin'**
  String get focusPinFailed;

  /// No description provided for @actionStartTask.
  ///
  /// In en, this message translates to:
  /// **'Start Task'**
  String get actionStartTask;

  /// No description provided for @actionResumeWork.
  ///
  /// In en, this message translates to:
  /// **'Resume Work'**
  String get actionResumeWork;

  /// No description provided for @actionSubmitReview.
  ///
  /// In en, this message translates to:
  /// **'Submit for Review'**
  String get actionSubmitReview;

  /// No description provided for @actionApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get actionApprove;

  /// No description provided for @actionReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get actionReopen;

  /// No description provided for @actionCancelTask.
  ///
  /// In en, this message translates to:
  /// **'Cancel Task'**
  String get actionCancelTask;

  /// No description provided for @statusSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Status'**
  String get statusSheetTitle;

  /// No description provided for @statusSheetReopenHint.
  ///
  /// In en, this message translates to:
  /// **'Why is this task being reopened? (optional)'**
  String get statusSheetReopenHint;

  /// No description provided for @statusSheetCancelHint.
  ///
  /// In en, this message translates to:
  /// **'Why is this task being cancelled? (optional)'**
  String get statusSheetCancelHint;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review Queue'**
  String get reviewTitle;

  /// No description provided for @reviewSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search submitted tasks…'**
  String get reviewSearchHint;

  /// No description provided for @reviewAnyAssignee.
  ///
  /// In en, this message translates to:
  /// **'Any assignee'**
  String get reviewAnyAssignee;

  /// No description provided for @reviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting for review. Great job!'**
  String get reviewEmpty;

  /// No description provided for @reviewApproved.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" approved.'**
  String reviewApproved(String title);

  /// No description provided for @reviewReopened.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" reopened.'**
  String reviewReopened(String title);

  /// No description provided for @reviewActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Review action failed'**
  String get reviewActionFailed;

  /// No description provided for @reviewButton.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reviewButton;

  /// No description provided for @reviewHoursLogged.
  ///
  /// In en, this message translates to:
  /// **'{hours} logged'**
  String reviewHoursLogged(String hours);

  /// No description provided for @reviewNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (required to reopen)'**
  String get reviewNoteLabel;

  /// No description provided for @reviewNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Feedback for the assignees…'**
  String get reviewNoteHint;

  /// No description provided for @reviewNoteRequired.
  ///
  /// In en, this message translates to:
  /// **'Tell the assignees what needs changing'**
  String get reviewNoteRequired;

  /// No description provided for @commentsSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Comment failed'**
  String get commentsSendFailed;

  /// No description provided for @commentsEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Comment'**
  String get commentsEditTitle;

  /// No description provided for @commentsEditFailed.
  ///
  /// In en, this message translates to:
  /// **'Edit failed'**
  String get commentsEditFailed;

  /// No description provided for @commentsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete comment'**
  String get commentsDeleteTitle;

  /// No description provided for @commentsDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This comment will be permanently deleted.'**
  String get commentsDeleteBody;

  /// No description provided for @commentsDeleteBodyWithReplies.
  ///
  /// In en, this message translates to:
  /// **'This comment and its replies will be permanently deleted.'**
  String get commentsDeleteBodyWithReplies;

  /// No description provided for @commentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No comments yet. Start the conversation!'**
  String get commentsEmpty;

  /// No description provided for @commentsAddHint.
  ///
  /// In en, this message translates to:
  /// **'Add a comment…'**
  String get commentsAddHint;

  /// No description provided for @commentsEdited.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get commentsEdited;

  /// No description provided for @commentsReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get commentsReply;

  /// No description provided for @commentsReplyingTo.
  ///
  /// In en, this message translates to:
  /// **'Replying to {name}'**
  String commentsReplyingTo(String name);

  /// No description provided for @commentsCancelReply.
  ///
  /// In en, this message translates to:
  /// **'Cancel reply'**
  String get commentsCancelReply;

  /// No description provided for @commentsMentionSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Mention a member'**
  String get commentsMentionSuggestions;

  /// No description provided for @attachPickerFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the file picker'**
  String get attachPickerFailed;

  /// No description provided for @attachUnreadableTitle.
  ///
  /// In en, this message translates to:
  /// **'File could not be read'**
  String get attachUnreadableTitle;

  /// No description provided for @attachUnreadableMsg.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read {name}. Try a different file or copy it to local storage first.'**
  String attachUnreadableMsg(String name);

  /// No description provided for @attachTooLargeTitle.
  ///
  /// In en, this message translates to:
  /// **'File too large'**
  String get attachTooLargeTitle;

  /// No description provided for @attachTooLargeMsg.
  ///
  /// In en, this message translates to:
  /// **'{name} is {size} — the limit is 10 MB.'**
  String attachTooLargeMsg(String name, String size);

  /// No description provided for @attachUploaded.
  ///
  /// In en, this message translates to:
  /// **'{name} uploaded.'**
  String attachUploaded(String name);

  /// No description provided for @attachUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Upload failed'**
  String get attachUploadFailed;

  /// No description provided for @attachDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get attachDownloaded;

  /// No description provided for @attachSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Saved to {path}'**
  String attachSavedTo(String path);

  /// No description provided for @attachDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get attachDownloadFailed;

  /// No description provided for @attachDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete attachment'**
  String get attachDeleteTitle;

  /// No description provided for @attachDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String attachDeleteConfirm(String name);

  /// No description provided for @attachEmpty.
  ///
  /// In en, this message translates to:
  /// **'No attachments yet.'**
  String get attachEmpty;

  /// No description provided for @attachUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading…'**
  String get attachUploading;

  /// No description provided for @attachUploadButton.
  ///
  /// In en, this message translates to:
  /// **'Upload File (max 10 MB)'**
  String get attachUploadButton;

  /// No description provided for @attachDownloadTooltip.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get attachDownloadTooltip;

  /// No description provided for @timeSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save time entry'**
  String get timeSaveFailed;

  /// No description provided for @timeDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete time entry'**
  String get timeDeleteTitle;

  /// No description provided for @timeDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {hours} on {date}?'**
  String timeDeleteConfirm(String hours, String date);

  /// No description provided for @timeLoggedToast.
  ///
  /// In en, this message translates to:
  /// **'Logged {hours}.'**
  String timeLoggedToast(String hours);

  /// No description provided for @timeLogFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not log time'**
  String get timeLogFailed;

  /// No description provided for @timeEstimated.
  ///
  /// In en, this message translates to:
  /// **'Estimated'**
  String get timeEstimated;

  /// No description provided for @timeEmpty.
  ///
  /// In en, this message translates to:
  /// **'No time logged yet.'**
  String get timeEmpty;

  /// No description provided for @timeManualEntry.
  ///
  /// In en, this message translates to:
  /// **'Manual Entry'**
  String get timeManualEntry;

  /// No description provided for @timeStartTimer.
  ///
  /// In en, this message translates to:
  /// **'Start Timer'**
  String get timeStartTimer;

  /// No description provided for @timeLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Log Time'**
  String get timeLogTitle;

  /// No description provided for @timeEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Time Entry'**
  String get timeEditTitle;

  /// No description provided for @timeWorkDate.
  ///
  /// In en, this message translates to:
  /// **'Work Date'**
  String get timeWorkDate;

  /// No description provided for @timeHoursInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter hours as a positive number'**
  String get timeHoursInvalid;

  /// No description provided for @timeHoursMax.
  ///
  /// In en, this message translates to:
  /// **'Max 24 hours per entry'**
  String get timeHoursMax;

  /// No description provided for @timeHoursSpent.
  ///
  /// In en, this message translates to:
  /// **'Hours Spent'**
  String get timeHoursSpent;

  /// No description provided for @timeNoteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get timeNoteOptional;

  /// No description provided for @timeTimerRunning.
  ///
  /// In en, this message translates to:
  /// **'Timer running…'**
  String get timeTimerRunning;

  /// No description provided for @timeTimerPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get timeTimerPaused;

  /// No description provided for @timeTimerHint.
  ///
  /// In en, this message translates to:
  /// **'What are you working on?'**
  String get timeTimerHint;

  /// No description provided for @timePause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get timePause;

  /// No description provided for @timeResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get timeResume;

  /// No description provided for @timeStopSave.
  ///
  /// In en, this message translates to:
  /// **'Stop & Save'**
  String get timeStopSave;

  /// No description provided for @timeDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get timeDiscard;

  /// No description provided for @activityEmpty.
  ///
  /// In en, this message translates to:
  /// **'No activity recorded yet.'**
  String get activityEmpty;

  /// No description provided for @editTaskLoadProjectsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load projects'**
  String get editTaskLoadProjectsFailed;

  /// No description provided for @editTaskChooseProject.
  ///
  /// In en, this message translates to:
  /// **'Choose a project first'**
  String get editTaskChooseProject;

  /// No description provided for @editTaskMissingProject.
  ///
  /// In en, this message translates to:
  /// **'Missing project'**
  String get editTaskMissingProject;

  /// No description provided for @editTaskInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get editTaskInvalidNumber;

  /// No description provided for @editTaskUpdated.
  ///
  /// In en, this message translates to:
  /// **'Task updated.'**
  String get editTaskUpdated;

  /// No description provided for @editTaskCreated.
  ///
  /// In en, this message translates to:
  /// **'Task created.'**
  String get editTaskCreated;

  /// No description provided for @editTaskConflict.
  ///
  /// In en, this message translates to:
  /// **'Task can no longer be edited'**
  String get editTaskConflict;

  /// No description provided for @editTaskTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Task'**
  String get editTaskTitleEdit;

  /// No description provided for @editTaskTitleNew.
  ///
  /// In en, this message translates to:
  /// **'New Task'**
  String get editTaskTitleNew;

  /// No description provided for @editTaskProjectHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a project'**
  String get editTaskProjectHint;

  /// No description provided for @editTaskEnterTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter a title'**
  String get editTaskEnterTitle;

  /// No description provided for @editTaskTitleMin.
  ///
  /// In en, this message translates to:
  /// **'Title must be at least 3 characters'**
  String get editTaskTitleMin;

  /// No description provided for @editTaskTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get editTaskTitleLabel;

  /// No description provided for @editTaskHoursPositive.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive number of hours'**
  String get editTaskHoursPositive;

  /// No description provided for @editTaskEstimatedHours.
  ///
  /// In en, this message translates to:
  /// **'Estimated Hours'**
  String get editTaskEstimatedHours;

  /// No description provided for @editTaskTapAssign.
  ///
  /// In en, this message translates to:
  /// **'Tap to assign people'**
  String get editTaskTapAssign;

  /// No description provided for @editTaskTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get editTaskTags;

  /// No description provided for @editTaskCreate.
  ///
  /// In en, this message translates to:
  /// **'Create Task'**
  String get editTaskCreate;

  /// No description provided for @attachUnreadableBody.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read {name}. Try a different file or copy it to local storage first.'**
  String attachUnreadableBody(String name);

  /// No description provided for @attachTooLargeBody.
  ///
  /// In en, this message translates to:
  /// **'{name} is {size} — the limit is 10 MB.'**
  String attachTooLargeBody(String name, String size);

  /// No description provided for @attachDownloadedTitle.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get attachDownloadedTitle;

  /// No description provided for @attachDeleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get attachDeleteTooltip;

  /// No description provided for @timeLogged.
  ///
  /// In en, this message translates to:
  /// **'Logged {hours}.'**
  String timeLogged(String hours);

  /// No description provided for @timeLoggedLabel.
  ///
  /// In en, this message translates to:
  /// **'Logged'**
  String get timeLoggedLabel;

  /// No description provided for @timeEstimatedLabel.
  ///
  /// In en, this message translates to:
  /// **'Estimated'**
  String get timeEstimatedLabel;

  /// No description provided for @timerRunning.
  ///
  /// In en, this message translates to:
  /// **'Timer running…'**
  String get timerRunning;

  /// No description provided for @timerPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get timerPaused;

  /// No description provided for @timerNoteHint.
  ///
  /// In en, this message translates to:
  /// **'What are you working on?'**
  String get timerNoteHint;

  /// No description provided for @timerStopSave.
  ///
  /// In en, this message translates to:
  /// **'Stop & Save'**
  String get timerStopSave;

  /// No description provided for @timerDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get timerDiscard;

  /// No description provided for @notifTitleCount.
  ///
  /// In en, this message translates to:
  /// **'Notifications ({count})'**
  String notifTitleCount(int count);

  /// No description provided for @notifFilterTooltip.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get notifFilterTooltip;

  /// No description provided for @notifFilterRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get notifFilterRead;

  /// No description provided for @notifMarkAllTooltip.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get notifMarkAllTooltip;

  /// No description provided for @notifMarkAllDone.
  ///
  /// In en, this message translates to:
  /// **'All notifications marked as read.'**
  String get notifMarkAllDone;

  /// No description provided for @notifMarkReadTooltip.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get notifMarkReadTooltip;

  /// No description provided for @notifMarkReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not mark as read'**
  String get notifMarkReadFailed;

  /// No description provided for @notifEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here — you are all caught up!'**
  String get notifEmpty;

  /// No description provided for @stateServerUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server'**
  String get stateServerUnreachable;

  /// No description provided for @stateTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get stateTryAgain;

  /// No description provided for @stateLoadMoreRetry.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load more — retry'**
  String get stateLoadMoreRetry;

  /// No description provided for @spineCancelledSub.
  ///
  /// In en, this message translates to:
  /// **'This task was stopped before completion.'**
  String get spineCancelledSub;

  /// No description provided for @spineReopened.
  ///
  /// In en, this message translates to:
  /// **'Reopened — back in progress'**
  String get spineReopened;

  /// No description provided for @badgeOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get badgeOverdue;

  /// No description provided for @pickerDoneCount.
  ///
  /// In en, this message translates to:
  /// **'Done ({count})'**
  String pickerDoneCount(int count);

  /// No description provided for @pickerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or email…'**
  String get pickerSearchHint;

  /// No description provided for @pickerNoUsers.
  ///
  /// In en, this message translates to:
  /// **'No users found.'**
  String get pickerNoUsers;

  /// No description provided for @pickerLoadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load more'**
  String get pickerLoadMoreFailed;

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFound;

  /// No description provided for @summaryTitle.
  ///
  /// In en, this message translates to:
  /// **'My week'**
  String get summaryTitle;

  /// No description provided for @summaryPreviousWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get summaryPreviousWeek;

  /// No description provided for @summaryNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get summaryNextWeek;

  /// No description provided for @summaryCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get summaryCompleted;

  /// No description provided for @summaryOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get summaryOverdue;

  /// No description provided for @summaryUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get summaryUpcoming;

  /// No description provided for @summaryNoCompleted.
  ///
  /// In en, this message translates to:
  /// **'Nothing completed this week yet.'**
  String get summaryNoCompleted;

  /// No description provided for @summaryNoOverdue.
  ///
  /// In en, this message translates to:
  /// **'No overdue tasks — nicely done.'**
  String get summaryNoOverdue;

  /// No description provided for @summaryNoUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Nothing due this week.'**
  String get summaryNoUpcoming;

  /// No description provided for @homeLinkMyWeek.
  ///
  /// In en, this message translates to:
  /// **'My week'**
  String get homeLinkMyWeek;

  /// No description provided for @savedFiltersSaveCurrent.
  ///
  /// In en, this message translates to:
  /// **'Save current filters'**
  String get savedFiltersSaveCurrent;

  /// No description provided for @savedFiltersName.
  ///
  /// In en, this message translates to:
  /// **'Filter name'**
  String get savedFiltersName;

  /// No description provided for @savedFiltersNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. High priority in review'**
  String get savedFiltersNameHint;

  /// No description provided for @savedFiltersSaved.
  ///
  /// In en, this message translates to:
  /// **'Filter saved'**
  String get savedFiltersSaved;

  /// No description provided for @savedFiltersSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the filter'**
  String get savedFiltersSaveFailed;

  /// No description provided for @savedFiltersDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete filter'**
  String get savedFiltersDeleteTitle;

  /// No description provided for @savedFiltersDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete the saved filter \"{name}\"?'**
  String savedFiltersDeleteConfirm(String name);

  /// No description provided for @savedFiltersDeleted.
  ///
  /// In en, this message translates to:
  /// **'Filter deleted'**
  String get savedFiltersDeleted;

  /// No description provided for @savedFiltersEmptyName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name for this filter'**
  String get savedFiltersEmptyName;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
