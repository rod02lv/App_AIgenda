// lib/core/constants/app_strings.dart
//
// ⚠️ IMPORTANT CHANGE: these were `static const String`, now they are
// `static String get`. Every existing call site (AppStrings.loginTitle,
// AppStrings.signIn, ...) still compiles and works exactly the same —
// EXCEPT if it was used inside a `const` widget, e.g.:
//   const Text(AppStrings.loginTitle)   // ❌ won't compile anymore
//   Text(AppStrings.loginTitle)         // ✅ just remove the `const`
// Run `flutter analyze` after copying this in; it will point out every
// spot that needs its `const` removed (usually 1-2 lines each).
//
// The actual English/Arabic text now lives in:
//   lib/config/localization/en.json
//   lib/config/localization/ar.json

import '../../config/localization/app_localizations.dart';

class AppStrings {
  static String _t(String key) => AppLocalizations.instance.tr(key);

  // --- Onboarding ---
  static String get obTitle1 => _t('obTitle1');
  static String get obDesc1 => _t('obDesc1');

  static String get obTitle2 => _t('obTitle2');
  static String get obDesc2 => _t('obDesc2');

  static String get obTitle3 => _t('obTitle3');
  static String get obDesc3 => _t('obDesc3');

  // Login
  static String get loginTitle => _t('loginTitle');
  static String get loginSubtitle => _t('loginSubtitle');
  static String get forgotPassword => _t('forgotPassword');
  static String get signIn => _t('signIn');
  static String get dontHaveAccount => _t('dontHaveAccount');

  // Register
  static String get registerTitle => _t('registerTitle');
  static String get registerSubtitle => _t('registerSubtitle');
  static String get signUp => _t('signUp');
  static String get alreadyHaveAccount => _t('alreadyHaveAccount');

  // Validation & Helpers
  static String get emailHint => _t('emailHint');
  static String get passwordHint => _t('passwordHint');
  static String get confirmPasswordHint => _t('confirmPasswordHint');
  static String get passwordHintLabel => _t('passwordHintLabel');
  static String get authFirstName => _t('authFirstName');
  static String get authLastName => _t('authLastName');
  static String get authEmail => _t('authEmail');
  static String get authPassword => _t('authPassword');
  static String get authConfirmPassword => _t('authConfirmPassword');
  static String get authVerificationCode => _t('authVerificationCode');
  static String get authPasteCodeFromEmail => _t('authPasteCodeFromEmail');
  static String get authNewPassword => _t('authNewPassword');
  static String get authPasswordReset => _t('authPasswordReset');
  static String get authPasswordResetSuccess => _t('authPasswordResetSuccess');
  static String get authPasswordChangedSuccess => _t('authPasswordChangedSuccess');
  static String get authBackToSignIn => _t('authBackToSignIn');
  static String get authResendCode => _t('authResendCode');
  static String get authDidntGetCode => _t('authDidntGetCode');
  static String get authVerifyYourEmail => _t('authVerifyYourEmail');
  static String get authConfirm => _t('authConfirm');
  static String get authForgotPassword => _t('authForgotPassword');
  static String get authEnterEmailReset => _t('authEnterEmailReset');
  static String get authSendResetCode => _t('authSendResetCode');
  static String get authRequired => _t('authRequired');
  static String get authPasswordsMismatch => _t('authPasswordsMismatch');
  static String get authCodeResentCheckEmail => _t('authCodeResentCheckEmail');
  static String get authCheckInbox => _t('authCheckInbox');
  static String get authEmailVerified => _t('authEmailVerified');
  static String get authWeSentCodeTo => _t('authWeSentCodeTo');
  static String get ntNoAudio => _t('ntNoAudio');
  static String get ntCaption => _t('ntCaption');
  static String get ntDetectedText => _t('ntDetectedText');
  static String get ntExtractedText => _t('ntExtractedText');
  static String get ntRetry => _t('ntRetry');
  static String get ntSearchNotes => _t('ntSearchNotes');
  static String get chatNewChat => _t('chatNewChat');
  static String get chatAigendaAi => _t('chatAigendaAi');
  static String get chatTypeMessage => _t('chatTypeMessage');

  // Brand / Splash
  static const String appName = 'AiGenda';
  static String get taglineAr => _t('taglineAr');
  static String get taglineEn => _t('taglineEn');

  // Onboarding nav
  static String get skip => _t('skip');
  static String get next => _t('next');
  static String get getStarted => _t('getStarted');

  // Welcome
  static String get welcomeTagline => _t('welcomeTagline');
  static String get welcomeTaglineWithApp => _t('welcomeTaglineWithApp');
  static String get getStartedFree => _t('getStartedFree');
  static String get freeForever => _t('freeForever');

  // Auth — Login
  static String get welcomeBack => _t('welcomeBack');
  static String get welcomeBackSubtitle => _t('welcomeBackSubtitle');
  static String get orContinueWith => _t('orContinueWith');
  static String get orSignUpWith => _t('orSignUpWith');

  // Auth — Register
  static String get getStartedTitle => _t('getStartedTitle');
  static String get firstName => _t('firstName');
  static String get lastName => _t('lastName');
  static String get emailAddress => _t('emailAddress');
  static String get password => _t('password');
  static String get confirmPassword => _t('confirmPassword');

  // Auth — Confirm Email
  static String get checkEmailTitle => _t('checkEmailTitle');
  static String get tapLinkToVerify => _t('tapLinkToVerify');
  static String get pleaseOpenEmail => _t('pleaseOpenEmail');
  static String get emailOnItsWay => _t('emailOnItsWay');
  static String get resendEmail => _t('resendEmail');

  // Auth — Forget Password
  static String get confirmItsYou => _t('confirmItsYou');
  static String get pleaseVerifyEmail => _t('pleaseVerifyEmail');
  static String get continue_ => _t('continue_');

  // Auth — Reset Password
  static String get newPassword => _t('newPassword');
  static String get resetPassword => _t('resetPassword');
  static String get createStrongPwd => _t('createStrongPwd');

  // Validation
  static String get passwordMinLength => _t('passwordMinLength');
  static String get invalidEmail => _t('invalidEmail');
  static String get requiredField => _t('requiredField');
  static String get passwordsNoMatch => _t('passwordsNoMatch');

  // --- Workspace ---
  static String get wsOverview => _t('wsOverview');
  static String get wsSoon => _t('wsSoon');
  static String get wsProductivity => _t('wsProductivity');
  static String get wsTotalTasks => _t('wsTotalTasks');
  static String get wsFocusTime => _t('wsFocusTime');
  static String get wsActiveSpaces => _t('wsActiveSpaces');
  static String get wsInviteMember => _t('wsInviteMember');
  static String get wsInviteMemberSubtitle => _t('wsInviteMemberSubtitle');
  static String get wsEmailAddressLabel => _t('wsEmailAddressLabel');
  static String get wsEmailHint => _t('wsEmailHint');
  static String get wsEnterEmailError => _t('wsEnterEmailError');
  static String get wsInvalidEmailError => _t('wsInvalidEmailError');
  static String get wsMemberRole => _t('wsMemberRole');
  static String get wsSendInvitation => _t('wsSendInvitation');
  static String get wsCreateSpace => _t('wsCreateSpace');
  static String get wsCreateSpaceSubtitle => _t('wsCreateSpaceSubtitle');
  static String get wsSpaceNameHint => _t('wsSpaceNameHint');
  static String get wsSpaceDescHint => _t('wsSpaceDescHint');
  static String get wsSpaceIcon => _t('wsSpaceIcon');
  static String get wsColor => _t('wsColor');
  static String get wsSpaceName => _t('wsSpaceName');
  static String get wsDescription => _t('wsDescription');
  static String get wsVisibility => _t('wsVisibility');
  static String get wsChangeButton => _t('wsChangeButton');
  static String get wsCancelButton => _t('wsCancelButton');
  static String get wsCreateSpaceButton => _t('wsCreateSpaceButton');
  static String get wsQuickRole => _t('wsQuickRole');
  static String get wsRolePresetSubtitle => _t('wsRolePresetSubtitle');
  static String get wsViewer => _t('wsViewer');
  static String get wsViewerSubtitle => _t('wsViewerSubtitle');
  static String get wsEditor => _t('wsEditor');
  static String get wsEditorSubtitle => _t('wsEditorSubtitle');
  static String get wsAdmin => _t('wsAdmin');
  static String get wsAdminSubtitle => _t('wsAdminSubtitle');
  static String get wsCustom => _t('wsCustom');
  static String get wsCustomSubtitle => _t('wsCustomSubtitle');
  static String get wsPermCreate => _t('wsPermCreate');
  static String get wsPermView => _t('wsPermView');
  static String get wsPermEdit => _t('wsPermEdit');
  static String get wsPermDelete => _t('wsPermDelete');
  static String get wsManageMembers => _t('wsManageMembers');
  static String get wsManageMembersSubtitle => _t('wsManageMembersSubtitle');
  static String get wsAnalytics => _t('wsAnalytics');
  static String get wsAnalyticsSubtitle => _t('wsAnalyticsSubtitle');
  static String get wsDeleteWorkspace => _t('wsDeleteWorkspace');
  static String get wsDeleteWorkspaceSubtitle => _t('wsDeleteWorkspaceSubtitle');
  static String get wsLeaveWorkspace => _t('wsLeaveWorkspace');
  static String get wsLeaveWorkspaceSubtitle => _t('wsLeaveWorkspaceSubtitle');
  static String get wsSpaceOptions => _t('wsSpaceOptions');
  static String get wsEditSpace => _t('wsEditSpace');
  static String get wsDeleteSpace => _t('wsDeleteSpace');
  static String get wsWorkspaceSummary => _t('wsWorkspaceSummary');
  static String get wsOverallHealth => _t('wsOverallHealth');
  static String get wsWeeklyFocusTime => _t('wsWeeklyFocusTime');
  static String get wsHTotal => _t('wsHTotal');
  static String get wsNoFocusSessionsYet => _t('wsNoFocusSessionsYet');
  static String get wsAvgFocusHours => _t('wsAvgFocusHours');
  static String get wsFocusSessions => _t('wsFocusSessions');
  static String get wsNewToday => _t('wsNewToday');
  static String get wsCollaborators => _t('wsCollaborators');
  static String get wsTopPriorities => _t('wsTopPriorities');
  static String get wsNoPriorityTasks => _t('wsNoPriorityTasks');
  static String get wsNoDueDate => _t('wsNoDueDate');
  static String get wsProgress => _t('wsProgress');
  static String get wsTasks => _t('wsTasks');
  static String get wsSpaces => _t('wsSpaces');
  static String get wsDeleteWorkspaceDialog => _t('wsDeleteWorkspaceDialog');
  static String get wsDeleteWorkspaceConfirm => _t('wsDeleteWorkspaceConfirm');
  static String get wsDeleteButton => _t('wsDeleteButton');
  static String get wsLeaveWorkspaceDialog => _t('wsLeaveWorkspaceDialog');
  static String get wsLeaveWorkspaceConfirm => _t('wsLeaveWorkspaceConfirm');
  static String get wsLeaveButton => _t('wsLeaveButton');
  static String get wsWorkspaceDeleted => _t('wsWorkspaceDeleted');
  static String get wsDeleteFailed => _t('wsDeleteFailed');
  static String get wsWorkspaceLeft => _t('wsWorkspaceLeft');
  static String get wsLeaveFailed => _t('wsLeaveFailed');
  static String get wsLastEditedRecently => _t('wsLastEditedRecently');
  static String get wsNewWorkspace => _t('wsNewWorkspace');
  static String get wsNoWorkspacesYet => _t('wsNoWorkspacesYet');
  static String get wsCreateFirstWorkspaceMsg => _t('wsCreateFirstWorkspaceMsg');
  static String get wsSomethingWentWrong => _t('wsSomethingWentWrong');
  static String get wsTryAgain => _t('wsTryAgain');
  static String get wsCreateNewWorkspace => _t('wsCreateNewWorkspace');
  static String get wsWorkspaceSetupSubtitle => _t('wsWorkspaceSetupSubtitle');
  static String get wsWorkspaceName => _t('wsWorkspaceName');
  static String get wsWorkspaceNameHint => _t('wsWorkspaceNameHint');
  static String get wsWorkspaceDesc => _t('wsWorkspaceDesc');
  static String get wsWorkspaceDescHint => _t('wsWorkspaceDescHint');
  static String get wsWorkspaceVisibility => _t('wsWorkspaceVisibility');
  static String get wsChooseIcon => _t('wsChooseIcon');
  static String get wsWorkspaceCreated => _t('wsWorkspaceCreated');
  static String get wsCreateFailed => _t('wsCreateFailed');
  static String get wsEditWorkspace => _t('wsEditWorkspace');
  static String get wsWorkspaceNameLabel => _t('wsWorkspaceNameLabel');
  static String get wsEditWorkspaceDesc => _t('wsEditWorkspaceDesc');
  static String get wsWorkspaceUpdated => _t('wsWorkspaceUpdated');
  static String get wsUpdateFailed => _t('wsUpdateFailed');
  static String get wsOwnerBadge => _t('wsOwnerBadge');
  static String get wsMemberBadge => _t('wsMemberBadge');
  static String get wsChangeNameIcon => _t('wsChangeNameIcon');
  static String get wsViewAndInviteTeam => _t('wsViewAndInviteTeam');
  static String get wsCannotBeUndone => _t('wsCannotBeUndone');
  static String get wsViewMembers => _t('wsViewMembers');
  static String get wsSeeWhoInWorkspace => _t('wsSeeWhoInWorkspace');
  static String get wsHeader => _t('wsHeader');
  static String get wsHeaderSubtitle => _t('wsHeaderSubtitle');
  static String get wsCreateWorkspaceButton => _t('wsCreateWorkspaceButton');
  static String get wsNewSpace => _t('wsNewSpace');

  // --- Home ---
  static String get hGreeting => _t('hGreeting');
  static String get hWelcomeBackSubtitle => _t('hWelcomeBackSubtitle');
  static String get hAiInsightBadge => _t('hAiInsightBadge');
  static String get hFocusMessage => _t('hFocusMessage');
  static String get hDueToday => _t('hDueToday');
  static String get hHighPriority => _t('hHighPriority');
  static String get hFocusLabel => _t('hFocusLabel');
  static String get hDueTodaySection => _t('hDueTodaySection');
  static String get hViewAll => _t('hViewAll');
  static String get hHighBadge => _t('hHighBadge');
  static String get hRecentNotesSection => _t('hRecentNotesSection');
  static String get hViewAllNotes => _t('hViewAllNotes');
  static String get hRecentWorkspacesSection => _t('hRecentWorkspacesSection');
  static String get hSeeAll => _t('hSeeAll');
  static String get hCreateFirstWorkspace => _t('hCreateFirstWorkspace');
  static String get hWorkspaceOverviewSection => _t('hWorkspaceOverviewSection');
  static String get hCompletePercent => _t('hCompletePercent');

  // --- Bottom Navigation ---
  static String get bnHome => _t('bnHome');
  static String get bnAnalytics => _t('bnAnalytics');
  static String get bnWorkspaces => _t('bnWorkspaces');
  static String get bnProfile => _t('bnProfile');

  // --- Space ---
  static String get spDeleteSpaceTitle => _t('spDeleteSpaceTitle');
  static String get spDeleteSpaceMessage => _t('spDeleteSpaceMessage');
  static String get spCancel => _t('spCancel');
  static String get spDelete => _t('spDelete');
  static String get spNoTasksYet => _t('spNoTasksYet');
  static String get spNoNotesYet => _t('spNoNotesYet');
  static String get spEditSpaceTitle => _t('spEditSpaceTitle');
  static String get spIcon => _t('spIcon');
  static String get spChange => _t('spChange');
  static String get spColor => _t('spColor');
  static String get spSpaceName => _t('spSpaceName');
  static String get spSpaceNameHint => _t('spSpaceNameHint');
  static String get spDescription => _t('spDescription');
  static String get spDescriptionHint => _t('spDescriptionHint');
  static String get spVisibility => _t('spVisibility');
  static String get spSaveChanges => _t('spSaveChanges');
  static String get spChooseSpaceIcon => _t('spChooseSpaceIcon');
  static String get spNoSpacesYet => _t('spNoSpacesYet');
  static String get spCreateFirstSpaceSubtitle => _t('spCreateFirstSpaceSubtitle');
  static String get spCreateFirstSpace => _t('spCreateFirstSpace');
  static String get spNotesLabel => _t('spNotesLabel');
  static String get spTeamLabel => _t('spTeamLabel');
  static String get spDoneLabel => _t('spDoneLabel');
  static String get spEditSpaceAction => _t('spEditSpaceAction');
  static String get spEditSpaceDesc => _t('spEditSpaceDesc');
  static String get spDeleteSpaceAction => _t('spDeleteSpaceAction');
  static String get spDeleteSpaceDesc => _t('spDeleteSpaceDesc');
  static String get spToday => _t('spToday');
  static String get sp1Day => _t('sp1Day');
  static String get spCompletion => _t('spCompletion');
  static String get spOverdue => _t('spOverdue');
  static String get spUrgent => _t('spUrgent');
  static String get spOnTrack => _t('spOnTrack');
  static String get spNearestDue => _t('spNearestDue');
  static String get spNone => _t('spNone');
  static String get spPinned => _t('spPinned');
  static String get spNoPinned => _t('spNoPinned');
  static String get spProgressOverview => _t('spProgressOverview');
  static String get spDone => _t('spDone');
  static String get spToDo => _t('spToDo');
  static String get spInProgress => _t('spInProgress');
  static String get spPriorityDistribution => _t('spPriorityDistribution');
  static String get spHigh => _t('spHigh');
  static String get spMedium => _t('spMedium');
  static String get spLow => _t('spLow');
  static String get spActivityThisWeek => _t('spActivityThisWeek');
  static String get spMon => _t('spMon');
  static String get spTue => _t('spTue');
  static String get spWed => _t('spWed');
  static String get spThu => _t('spThu');
  static String get spFri => _t('spFri');
  static String get spSat => _t('spSat');
  static String get spSun => _t('spSun');
  static String get spActivityPlaceholder => _t('spActivityPlaceholder');
  static String get spQuickStats => _t('spQuickStats');
  static String get spTotalTasks => _t('spTotalTasks');
  static String get spCompleted => _t('spCompleted');
  static String get spPending => _t('spPending');
  static String get spViewAll => _t('spViewAll');
  static String get spNewSpace => _t('spNewSpace');
  static String get spOverallCompletion => _t('spOverallCompletion');
  static String get spTasksSection => _t('spTasksSection');
  static String get spNotesSection => _t('spNotesSection');
  static String get spDays => _t('spDays');

  // --- Note ---
  static String get ntCreateNote => _t('ntCreateNote');
  static String get ntCancel => _t('ntCancel');
  static String get ntAdd => _t('ntAdd');
  static String get ntClear => _t('ntClear');
  static String get ntNoNotesYet => _t('ntNoNotesYet');
  static String get ntTapNewNoteFirst => _t('ntTapNewNoteFirst');
  static String get ntTryAgain => _t('ntTryAgain');
  static String get ntNewTag => _t('ntNewTag');
  static String get ntAddAtLeastOneImageFirst => _t('ntAddAtLeastOneImageFirst');
  static String get ntCouldNotSaveNote => _t('ntCouldNotSaveNote');
  static String get ntTapIconToAddImages => _t('ntTapIconToAddImages');
  static String get ntPreviews => _t('ntPreviews');
  static String get ntNoImagesYet => _t('ntNoImagesYet');
  static String get ntNoteCaption => _t('ntNoteCaption');
  static String get ntSuggestedTags => _t('ntSuggestedTags');
  static String get ntAddNew => _t('ntAddNew');
  static String get ntSavingEllipsis => _t('ntSavingEllipsis');
  static String get ntSaveImageNote => _t('ntSaveImageNote');
  static String get ntNoNotesMatchSearch => _t('ntNoNotesMatchSearch');
  static String get ntPinNote => _t('ntPinNote');
  static String get ntUnpinNote => _t('ntUnpinNote');
  static String get ntDeleteNoteTitle => _t('ntDeleteNoteTitle');
  static String get ntMicrophonePermissionRequired => _t('ntMicrophonePermissionRequired');
  static String get ntRecordBeforeSaving => _t('ntRecordBeforeSaving');
  static String get ntGiveNoteTitleFirst => _t('ntGiveNoteTitleFirst');
  static String get ntAttachmentsNeedBackend => _t('ntAttachmentsNeedBackend');
  static String get ntAIAssistNeedsEndpoint => _t('ntAIAssistNeedsEndpoint');
  static String get ntAIAssistLabel => _t('ntAIAssistLabel');
  static String get ntSaveRecording => _t('ntSaveRecording');
  static String get ntSaveNote => _t('ntSaveNote');
  static String get ntSaveCanvas => _t('ntSaveCanvas');
  static String get ntDraft => _t('ntDraft');
  static String get ntInfiniteWorkspace => _t('ntInfiniteWorkspace');
  static String get ntNewCanvas => _t('ntNewCanvas');
  static String get ntDrawBeforeSaving => _t('ntDrawBeforeSaving');
  static String get ntThisCantBeUndone => _t('ntThisCantBeUndone');
  static String get ntDelete => _t('ntDelete');
  static String get ntEditingNotesNotSupported => _t('ntEditingNotesNotSupported');
  static String get ntSharingNeedsTarget => _t('ntSharingNeedsTarget');
  static String get ntAISummarizeNeedsEndpoint => _t('ntAISummarizeNeedsEndpoint');
  static String get ntAISummarizeLabel => _t('ntAISummarizeLabel');
  static String get ntNewNote => _t('ntNewNote');
  static String get ntTapPlusNewNote => _t('ntTapPlusNewNote');

  // --- Task ---
  static String get tkNoTasksInLabel => _t('tkNoTasksInLabel');
  static String get tkAddTask => _t('tkAddTask');
  static String get tkRetry => _t('tkRetry');
  static String get tkDeleteTaskTitle => _t('tkDeleteTaskTitle');
  static String get tkCancel => _t('tkCancel');
  static String get tkDelete => _t('tkDelete');
  static String get tkNewSubtask => _t('tkNewSubtask');
  static String get tkAdd => _t('tkAdd');
  static String get tkEditTask => _t('tkEditTask');
  static String get tkRestoreTask => _t('tkRestoreTask');
  static String get tkUnassigned => _t('tkUnassigned');
  static String get tkDescription => _t('tkDescription');
  static String get tkSubtasks => _t('tkSubtasks');
  static String get tkAddSubtask => _t('tkAddSubtask');
  static String get tkAttachments => _t('tkAttachments');
  static String get tkNotSupported => _t('tkNotSupported');
  static String get tkList => _t('tkList');
  static String get tkBoard => _t('tkBoard');
  static String get tkCreateNewTask => _t('tkCreateNewTask');
  static String get tkTaskTitleRequired => _t('tkTaskTitleRequired');
  static String get tkFailedToSaveTask => _t('tkFailedToSaveTask');
  static String get tkNoMembersFound => _t('tkNoMembersFound');
  static String get tkDraftsNotSupported => _t('tkDraftsNotSupported');
  static String get tkSaveAsDraft => _t('tkSaveAsDraft');
  static String get tkAddNewItem => _t('tkAddNewItem');
  static String get tkFileAttachNotSupported => _t('tkFileAttachNotSupported');
  static String get tkUploadFilesOrDrop => _t('tkUploadFilesOrDrop');
  static String get tkNewCategory => _t('tkNewCategory');
  static String get tkCreateTaskSheet => _t('tkCreateTaskSheet');
  static String get tkSwipeColumnsHint => _t('tkSwipeColumnsHint');
  static String get tkToDo => _t('tkToDo');
  static String get tkInProgress => _t('tkInProgress');
  static String get tkCompleted => _t('tkCompleted');
  static String get tkAddTaskColumn => _t('tkAddTaskColumn');
  static String get tkNoTasksYet => _t('tkNoTasksYet');
  static String get tkStartByCreating => _t('tkStartByCreating');
  static String get tkAddFirstTask => _t('tkAddFirstTask');
  static String get tkAll => _t('tkAll');
  static String get tkDone => _t('tkDone');
  static String get tkEdit => _t('tkEdit');
  static String get tkDel => _t('tkDel');
  static String get tkOverdue => _t('tkOverdue');
  static String get tkCritical => _t('tkCritical');
  static String get tkHigh => _t('tkHigh');
  static String get tkMedium => _t('tkMedium');
  static String get tkLow => _t('tkLow');
  static String get tkCreateTask => _t('tkCreateTask');
  static String get tkSaveChanges => _t('tkSaveChanges');
  static String get tkTaskTitle => _t('tkTaskTitle');
  static String get tkAddDescription => _t('tkAddDescription');
  static String get tkSelectTime => _t('tkSelectTime');
  static String get tkPriority => _t('tkPriority');
  static String get tkStartDate => _t('tkStartDate');
  static String get tkDueDate => _t('tkDueDate');
  static String get tkDueTime => _t('tkDueTime');
  static String get tkAssignTo => _t('tkAssignTo');
  static String get tkStatus => _t('tkStatus');
  static String get tkCancelled => _t('tkCancelled');

  // --- Note Labels ---
  static String get ntTakePhoto => _t('ntTakePhoto');
  static String get ntGallery => _t('ntGallery');
  static String get ntViewNote => _t('ntViewNote');
  static String get ntEditNote => _t('ntEditNote');
  static String get ntPause => _t('ntPause');
  static String get ntStop => _t('ntStop');
  static String get ntResume => _t('ntResume');
  static String get ntPin => _t('ntPin');
  static String get ntUnpin => _t('ntUnpin');
  static String get ntAddTextDialog => _t('ntAddTextDialog');
  static String get ntAddedText => _t('ntAddedText');

  // --- Analytics Labels ---
  static String get anToDoStatus => _t('anToDoStatus');
  static String get anInProgressStatus => _t('anInProgressStatus');
  static String get anDoneStatus => _t('anDoneStatus');

  // --- Profile ---
  static String get prPersonalInformation => _t('prPersonalInformation');
  static String get prEditProfile => _t('prEditProfile');
  static String get prConnectApps => _t('prConnectApps');
  static String get prSignOut => _t('prSignOut');
  static String get prChangePhoto => _t('prChangePhoto');
  static String get prUploadNewProfilePicture => _t('prUploadNewProfilePicture');
  static String get prLeavingAlready => _t('prLeavingAlready');
  static String get prSignOutWarning => _t('prSignOutWarning');
  static String get prWaveEmoji => _t('prWaveEmoji');
  static String get prStayLoggedIn => _t('prStayLoggedIn');
  static String get prSaveChanges => _t('prSaveChanges');
  static String get prWorkspaces => _t('prWorkspaces');
  static String get prSpaces => _t('prSpaces');
  static String get prTasks => _t('prTasks');
  static String get prNotes => _t('prNotes');
  static String get prYourName => _t('prYourName');
  static String get prVerified => _t('prVerified');
  static String get prAccounts => _t('prAccounts');
  static String get prManageYourAccounts => _t('prManageYourAccounts');
  static String get prLanguage => _t('prLanguage');
  static String get prYouCanChangeAppLanguage => _t('prYouCanChangeAppLanguage');
  static String get prScreenLock => _t('prScreenLock');
  static String get prManageBiometricLock => _t('prManageBiometricLock');
  static String get prLightMode => _t('prLightMode');
  static String get prCancel => _t('prCancel');
  static String get prDone => _t('prDone');
  static String get prUnknownUser => _t('prUnknownUser');
  static String get prFirstNameLabel => _t('prFirstNameLabel');
  static String get prLastNameLabel => _t('prLastNameLabel');
  static String get prJobTitleLabel => _t('prJobTitleLabel');
  static String get prDateOfBirthLabel => _t('prDateOfBirthLabel');
  static String get prNotSetYet => _t('prNotSetYet');
  static String get prNotSet => _t('prNotSet');
  static String get prJobTitleHint => _t('prJobTitleHint');
  static String get prSelectDateOfBirth => _t('prSelectDateOfBirth');
  static String get prSelectDobRequired => _t('prSelectDobRequired');
  static String get prProfileUpdatedSuccess => _t('prProfileUpdatedSuccess');
  static String get prDiscardChanges => _t('prDiscardChanges');

  static String get prSwitchLightDarkMode => _t('prSwitchLightDarkMode');
  static String get prRate => _t('prRate');
  static String get prRateSuffix => _t('prRateSuffix');
  static String get prLogOut => _t('prLogOut');

  // --- App Connections ---
  static String get acConnectAppsTitle => _t('acConnectAppsTitle');
  static String get acConnectAppsDescription => _t('acConnectAppsDescription');
  static String get acGoogleCalendarGmail => _t('acGoogleCalendarGmail');
  static String get acGoogleDescription => _t('acGoogleDescription');
  static String get acProductivityTag => _t('acProductivityTag');
  static String get acGithub => _t('acGithub');
  static String get acGithubDescription => _t('acGithubDescription');
  static String get acDevelopmentTag => _t('acDevelopmentTag');
  static String get acNotion => _t('acNotion');
  static String get acNotionDescription => _t('acNotionDescription');
  static String get acSlack => _t('acSlack');
  static String get acSlackDescription => _t('acSlackDescription');
  static String get acOutlook => _t('acOutlook');
  static String get acOutlookDescription => _t('acOutlookDescription');
  static String get acTrello => _t('acTrello');
  static String get acTrelloDescription => _t('acTrelloDescription');
  static String get acComingSoonBadge => _t('acComingSoonBadge');
  static String get acConnectedBadge => _t('acConnectedBadge');
  static String get acNotConnectedBadge => _t('acNotConnectedBadge');
  static String get acNotifyMe => _t('acNotifyMe');
  static String get acDisconnect => _t('acDisconnect');
  static String get acConnect => _t('acConnect');
  static String get acRetry => _t('acRetry');

  // --- Analytics ---
  static String get anAnalyticsTitle => _t('anAnalyticsTitle');
  static String get anYourWorkspaces => _t('anYourWorkspaces');
  static String get anPreview => _t('anPreview');
  static String get anTopPriorities => _t('anTopPriorities');
  static String get anNoPriorityTasks => _t('anNoPriorityTasks');
  static String get anWeeklyFocusTime => _t('anWeeklyFocusTime');
  static String get anHTotal => _t('anHTotal');
  static String get anNoFocusSessionsThisWeek => _t('anNoFocusSessionsThisWeek');
  static String get anAvgFocusHours => _t('anAvgFocusHours');
  static String get anFocusSessions => _t('anFocusSessions');
  static String get anRecentActivity => _t('anRecentActivity');
  static String get anViewAll => _t('anViewAll');
  static String get anNoRecentActivityYet => _t('anNoRecentActivityYet');
  static String get anTotalTasks => _t('anTotalTasks');
  static String get anCompleted => _t('anCompleted');
  static String get anInProgress => _t('anInProgress');
  static String get anOverdue => _t('anOverdue');
  static String get anRetry => _t('anRetry');
  static String get anTaskBreakdown => _t('anTaskBreakdown');
  static String get anNoTasksYetCreate => _t('anNoTasksYetCreate');
  static String get anCrushingIt => _t('anCrushingIt');
  static String get anSolidProgress => _t('anSolidProgress');
  static String get anLetsGetMoreDone => _t('anLetsGetMoreDone');
  static String get anTotalTasksCaps => _t('anTotalTasksCaps');
  static String get anToDo => _t('anToDo');
  static String get anDone => _t('anDone');
  static String get anTasksOverdueSingle => _t('anTasksOverdueSingle');
  static String get anTasksOverduePlural => _t('anTasksOverduePlural');
  static String get anAllCaughtUp => _t('anAllCaughtUp');
  static String get anNoDueDate => _t('anNoDueDate');
  static String get anDueInHours => _t('anDueInHours');
  static String get anTomorrow => _t('anTomorrow');
  static String get anInDays => _t('anInDays');
  static String get anJustNow => _t('anJustNow');
  static String get anMinutesAgo => _t('anMinutesAgo');
  static String get anHoursAgo => _t('anHoursAgo');
  static String get anYesterday => _t('anYesterday');
  static String get anDaysAgo => _t('anDaysAgo');


  // --- Settings ---
  static String get stSettings => _t('stSettings');
  static String get stGeneral => _t('stGeneral');
  static String get stLanguage => _t('stLanguage');
  static String get stAppearance => _t('stAppearance');
  static String get stNotifications => _t('stNotifications');
  static String get stPushNotifications => _t('stPushNotifications');
  static String get stEmailNotifications => _t('stEmailNotifications');
  static String get stSmartReminders => _t('stSmartReminders');
  static String get stAccountSecurity => _t('stAccountSecurity');
  static String get stPasswordSecurity => _t('stPasswordSecurity');
  static String get stActiveDevices => _t('stActiveDevices');
  static String get stAIPreferences => _t('stAIPreferences');
  static String get stAITaskGeneration => _t('stAITaskGeneration');
  static String get stDefaultAssistant => _t('stDefaultAssistant');
  static String get stHelpCenter => _t('stHelpCenter');
  static String get stTermsPrivacy => _t('stTermsPrivacy');
  static String get stAboutAigenda => _t('stAboutAigenda');
  static String get stTwoActive => _t('stTwoActive');
  static String get stVersionLabel => _t('stVersionLabel');
  static String get stCopyright => _t('stCopyright');
  static String get stGlobeEmoji => _t('stGlobeEmoji');
  static String get stChoosePreferredLanguage => _t('stChoosePreferredLanguage');
  static String get stApplyLanguage => _t('stApplyLanguage');
  static String get stEnglish => _t('stEnglish');
  static String get stArabic => _t('stArabic');
  static String get stEnglishRecommended => _t('stEnglishRecommended');
  static String get stArabicSubtitle => _t('stArabicSubtitle');
  static String get stChangeEmail => _t('stChangeEmail');
  static String get stEnterNewEmailAddress => _t('stEnterNewEmailAddress');
  static String get stEnterValidEmailAddress => _t('stEnterValidEmailAddress');
  static String get stCurrentEmail => _t('stCurrentEmail');
  static String get stNewEmail => _t('stNewEmail');
  static String get stVerificationCodeSentInfo => _t('stVerificationCodeSentInfo');
  static String get stSendVerificationCode => _t('stSendVerificationCode');
  static String get stNeedHelp => _t('stNeedHelp');
  static String get stContactSupport => _t('stContactSupport');
  static String get stLoading => _t('stLoading');
  static String get stEmailUpdatedPleaseSignInAgain => _t('stEmailUpdatedPleaseSignInAgain');
  static String get stVerifyEmail => _t('stVerifyEmail');
  static String get stCheckYourInbox => _t('stCheckYourInbox');
  static String get stWeveSentACodeTo => _t('stWeveSentACodeTo');
  static String get stEnterVerificationCode => _t('stEnterVerificationCode');
  static String get stCodeExpired => _t('stCodeExpired');
  static String get stResendCodeIn => _t('stResendCodeIn');
  static String get stResendCode => _t('stResendCode');
  static String get stVerifyAndUpdateEmail => _t('stVerifyAndUpdateEmail');
  static String get stPasswordHidden => _t('stPasswordHidden');
  static String get stAboutTitle => _t('stAboutTitle');
  static String get stAboutSection => _t('stAboutSection');
  static String get stBuiltBy => _t('stBuiltBy');
  static String get stFindUs => _t('stFindUs');
  static String get stFacebook => _t('stFacebook');
  static String get stByteVerse => _t('stByteVerse');
  static String get stAboutCopyrightFull => _t('stAboutCopyrightFull');

  // --- Help Center ---
  static String get stHowCanWeHelp => _t('stHowCanWeHelp');
  static String get stFindAnswersBelow => _t('stFindAnswersBelow');
  static String get stFaqQ1 => _t('stFaqQ1');
  static String get stFaqA1 => _t('stFaqA1');
  static String get stFaqQ2 => _t('stFaqQ2');
  static String get stFaqA2 => _t('stFaqA2');
  static String get stFaqQ3 => _t('stFaqQ3');
  static String get stFaqA3 => _t('stFaqA3');
  static String get stFaqQ4 => _t('stFaqQ4');
  static String get stFaqA4 => _t('stFaqA4');
  static String get stFaqQ5 => _t('stFaqQ5');
  static String get stFaqA5 => _t('stFaqA5');
  static String get stFaqQ6 => _t('stFaqQ6');
  static String get stFaqA6 => _t('stFaqA6');
  static String get stFaqQ7 => _t('stFaqQ7');
  static String get stFaqA7 => _t('stFaqA7');
  static String get stFrequentlyAskedQuestions => _t('stFrequentlyAskedQuestions');
  static String get stStillNeedHelp => _t('stStillNeedHelp');
  static String get stEmailSupport => _t('stEmailSupport');
  static String get stSupportEmail => _t('stSupportEmail');

  // --- Terms & Privacy ---
  static String get stTermsOfUse => _t('stTermsOfUse');
  static String get stPrivacyPolicy => _t('stPrivacyPolicy');
  static String get stLastUpdatedDate => _t('stLastUpdatedDate');

  static String get stTerms1Title => _t('stTerms1Title');
  static String get stTerms1Body => _t('stTerms1Body');
  static String get stTerms2Title => _t('stTerms2Title');
  static String get stTerms2Body => _t('stTerms2Body');
  static String get stTerms3Title => _t('stTerms3Title');
  static String get stTerms3Body => _t('stTerms3Body');
  static String get stTerms4Title => _t('stTerms4Title');
  static String get stTerms4Body => _t('stTerms4Body');
  static String get stTerms5Title => _t('stTerms5Title');
  static String get stTerms5Body => _t('stTerms5Body');
  static String get stTerms6Title => _t('stTerms6Title');
  static String get stTerms6Body => _t('stTerms6Body');
  static String get stTerms7Title => _t('stTerms7Title');
  static String get stTerms7Body => _t('stTerms7Body');
  static String get stTerms8Title => _t('stTerms8Title');
  static String get stTerms8Body => _t('stTerms8Body');

  static String get stPrivacy1Title => _t('stPrivacy1Title');
  static String get stPrivacy1Body => _t('stPrivacy1Body');
  static String get stPrivacy2Title => _t('stPrivacy2Title');
  static String get stPrivacy2Body => _t('stPrivacy2Body');
  static String get stPrivacy3Title => _t('stPrivacy3Title');
  static String get stPrivacy3Body => _t('stPrivacy3Body');
  static String get stPrivacy4Title => _t('stPrivacy4Title');
  static String get stPrivacy4Body => _t('stPrivacy4Body');
  static String get stPrivacy5Title => _t('stPrivacy5Title');
  static String get stPrivacy5Body => _t('stPrivacy5Body');
  static String get stPrivacy6Title => _t('stPrivacy6Title');
  static String get stPrivacy6Body => _t('stPrivacy6Body');
  static String get stPrivacy7Title => _t('stPrivacy7Title');
  static String get stPrivacy7Body => _t('stPrivacy7Body');
  static String get stPrivacy8Title => _t('stPrivacy8Title');
  static String get stPrivacy8Body => _t('stPrivacy8Body');
  static String get stPrivacy9Title => _t('stPrivacy9Title');
  static String get stPrivacy9Body => _t('stPrivacy9Body');

  // --- AI Chat ---
  static String get aiAssistant => _t('aiAssistant');
  static String get aiAskPlaceholder => _t('aiAskPlaceholder');
  static String get aiStartChatting => _t('aiStartChatting');
  static String get aiPrompt1 => _t('aiPrompt1');
  static String get aiPrompt2 => _t('aiPrompt2');
  static String get aiPrompt3 => _t('aiPrompt3');
  static String get aiPrompt4 => _t('aiPrompt4');
  static String get aiWelcomeTitle => _t('aiWelcomeTitle');
  static String get aiWelcomeSubtitle => _t('aiWelcomeSubtitle');
  static String get aiLoadingWelcome => _t('aiLoadingWelcome');
  static String get aiChatHistoryTitle => _t('aiChatHistoryTitle');
  static String get aiNoPastChats => _t('aiNoPastChats');
  static String get aiJustNow => _t('aiJustNow');
  static String get aiAttachPdfTooltip => _t('aiAttachPdfTooltip');
}
