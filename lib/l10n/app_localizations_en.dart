// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get habitTypeLockedHint =>
      'Habit type cannot be changed after creation';

  @override
  String get settingsTitle => 'Account & settings';

  @override
  String get account => 'Account';

  @override
  String get profile => 'Profile';

  @override
  String get appearance => 'Appearance';

  @override
  String get system => 'System';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get russian => 'Russian';

  @override
  String get kazakh => 'Kazakh';

  @override
  String get accentColor => 'Accent color';

  @override
  String get buttonPreview => 'Button';

  @override
  String get accentColorDescription => 'Customize your primary color';

  @override
  String get preview => 'Preview';

  @override
  String get textExample => 'Text example';

  @override
  String get customColor => 'Custom color';

  @override
  String get hue => 'Hue';

  @override
  String get saturation => 'Saturation';

  @override
  String get lightness => 'Lightness';

  @override
  String get presets => 'Presets';

  @override
  String get defaultPreset => 'Default';

  @override
  String get rosePreset => 'Rose';

  @override
  String get emeraldPreset => 'Emerald';

  @override
  String get indigoPreset => 'Indigo';

  @override
  String get coralPreset => 'Coral';

  @override
  String get tealPreset => 'Teal';

  @override
  String get createPreset => 'Create preset';

  @override
  String get presetName => 'Preset name';

  @override
  String get lettersOnly => 'Letters and spaces only';

  @override
  String get max16Symbols => 'Max 16 symbols';

  @override
  String get deletePreset => 'Delete preset';

  @override
  String get presetLimitReached => 'Preset limit reached (22)';

  @override
  String get weekStartsOn => 'Week starts on';

  @override
  String get displayTotalStudyTime => 'Study time per course';

  @override
  String get displayProgressBar => 'Progress bar';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsSessions => 'Study sessions';

  @override
  String get notificationsSessionsHint => 'Session controls while recording';

  @override
  String get notificationsGroups => 'Nudges from groups';

  @override
  String get notificationsGroupsHint => 'Members can remind you to study';

  @override
  String get notificationsCampus => 'Campus reminders';

  @override
  String get notificationsCampusHint => 'Bookings and events you follow';

  @override
  String get quickNotes => 'Quick notes';

  @override
  String get eisenhowerMatrix => 'Eisenhower matrix';

  @override
  String get quickNotesDescription => 'Ask for a note after each session';

  @override
  String get eisenhowerMatrixDescription =>
      'Sort habits by urgency and importance';

  @override
  String get eisenhowerQuadrant1 => 'Urgent & Important';

  @override
  String get eisenhowerQuadrant2 => 'Not urgent & Important';

  @override
  String get eisenhowerQuadrant3 => 'Urgent & Not important';

  @override
  String get eisenhowerQuadrant4 => 'Not urgent & Not important';

  @override
  String get eisenhowerHint => 'Drag habits into the matrix to organize them';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get data => 'Data';

  @override
  String get exportToCalendar => 'Export to calendar';

  @override
  String exportWillStartIn(int seconds) {
    return 'Export will start in $seconds seconds';
  }

  @override
  String get exportToCalendarSubtitle =>
      'Save your sessions as calendar events';

  @override
  String get allCourses => 'All courses';

  @override
  String get courseFallback => 'Course';

  @override
  String get export => 'Export';

  @override
  String get exporting => 'Exporting...';

  @override
  String exportFailedMessage(String error) {
    return 'Export failed: $error';
  }

  @override
  String sessionsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions found',
      one: '1 session found',
      zero: 'No sessions found',
    );
    return '$_temp0';
  }

  @override
  String habitReportDownloadCountdown(int seconds) {
    return 'Report generation will start in $seconds seconds';
  }

  @override
  String get fileSavedSuccessfully => 'File generated successfully';

  @override
  String get fileSavedAt => 'The file is saved at:';

  @override
  String get unknownPath => 'Unknown path';

  @override
  String get nextSteps => 'Next steps:';

  @override
  String get exportCalendarNextStepsBody =>
      '• Open this file and import it into your calendar app,\n• OR open your calendar app settings and import the file manually.';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountSubtitle =>
      'Permanently delete your account and all data';

  @override
  String get deleteAccountHoldConfirmDetail =>
      'Hold Delete for 5 seconds to continue.';

  @override
  String get studyTimePeriod => 'Period';

  @override
  String get deleteAccountPermanent =>
      'This action is permanent and cannot be undone.';

  @override
  String get deleteAccountRemovesIntro => 'Deleting your account removes:';

  @override
  String get deleteAccountRemovesStudy =>
      'Study sessions, courses and habit progress';

  @override
  String get deleteAccountRemovesGroups =>
      'Your group membership and any group you created';

  @override
  String get deleteAccountRemovesProfile => 'Your profile and settings';

  @override
  String get deleteAccountRemovesModules =>
      'Marketplace listings, Piano room bookings and Events requests';

  @override
  String get deleteAccountFinalTitle => 'Final confirmation';

  @override
  String get deleteAccountTypePrompt => 'To confirm deletion, type:';

  @override
  String get deleteAccountPhrase => 'I really want to delete my account';

  @override
  String get deleteAccountPhraseHint => 'Type the phrase above';

  @override
  String get deleteAccountPhraseMismatch => 'Phrase does not match';

  @override
  String get deleteAccountForever => 'Delete forever';

  @override
  String get deletingAccount => 'Deleting account...';

  @override
  String get deleteAccountPasswordTitle =>
      'Enter your password to delete the account';

  @override
  String get deleteAccountWrongPassword => 'Wrong password. Try again.';

  @override
  String get deleteAccountNetworkError => 'No connection. Try again.';

  @override
  String get deleteAccountFailed => 'Could not delete the account. Try again.';

  @override
  String get accountDeleted => 'Account deleted';

  @override
  String get pleaseSignInToViewAccount =>
      'Please sign in to view your account.';

  @override
  String get signOut => 'Sign out';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncing => 'Syncing';

  @override
  String get home => 'Home';

  @override
  String get statistics => 'Statistics';

  @override
  String get groups => 'Groups';

  @override
  String get addCourse => 'Add course';

  @override
  String get addTime => 'Add time';

  @override
  String get courseName => 'Course name';

  @override
  String get required => 'Required';

  @override
  String get color => 'Color';

  @override
  String get experienceLevel => 'Experience level';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String timeSavedMessage(String courseName) {
    return 'Time for \"$courseName\" saved';
  }

  @override
  String get aiAnalysisComingSoon => 'Course analysis is coming soon.';

  @override
  String get courseAnalysis => 'Course analysis';

  @override
  String get noCoursesAvailable => 'No courses available.';

  @override
  String get selectCourse => 'Select course';

  @override
  String get sixMonths => '6 months';

  @override
  String get analysisUpdatesEveryPeriod =>
      'Your analysis updates every new period.';

  @override
  String get analysisAlreadyGenerated =>
      'You\'ve already generated an analysis for this period.';

  @override
  String get daily => 'Daily';

  @override
  String get weekly => 'Weekly';

  @override
  String get noCoursesYet => 'No courses yet';

  @override
  String get chooseACourse => 'Choose a course';

  @override
  String get start => 'Start';

  @override
  String get stop => 'Stop';

  @override
  String get reset => 'Reset';

  @override
  String get ok => 'OK';

  @override
  String anotherSessionRunning(String sessionType) {
    return 'A $sessionType is already running';
  }

  @override
  String anotherSessionRunningOn(String sessionType, String courseName) {
    return 'A $sessionType is already running for $courseName';
  }

  @override
  String get alreadyStudiedThisPeriod =>
      'You already studied during this time period.';

  @override
  String get friendJoinPrompt =>
      'Your friend can join by typing your group’s name into the search bar.';

  @override
  String get enterTimeFirst => 'Enter time first';

  @override
  String get nothingToSave => 'Nothing to save';

  @override
  String get maxTimeCapped => '3 h is the longest session';

  @override
  String get studiedLabel => 'Studied';

  @override
  String get goalsUpdated => 'Goals updated';

  @override
  String get studiedToday => 'Studied today';

  @override
  String get studiedThisWeek => 'Studied this week';

  @override
  String get studiedThisMonth => 'Studied this month';

  @override
  String get studiedThisYear => 'Studied this year';

  @override
  String get studiedOverall => 'Studied overall';

  @override
  String get timer => 'timer';

  @override
  String get stopwatch => 'stopwatch';

  @override
  String get pomodoro => 'pomodoro';

  @override
  String get session => 'session';

  @override
  String get editCourse => 'Edit course';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get upcomingTitle => 'Upcoming';

  @override
  String get edit => 'Edit';

  @override
  String get timerTab => 'Timer';

  @override
  String get stopwatchTab => 'Stopwatch';

  @override
  String get pomodoroTab => 'Pomodoro';

  @override
  String get sessionHours => 'hours';

  @override
  String get sessionMinutes => 'minutes';

  @override
  String get sessionSeconds => 'seconds';

  @override
  String sessionLeftOf(String duration) {
    return 'left of $duration';
  }

  @override
  String sessionSpent(String spent, String total) {
    return '$spent of $total';
  }

  @override
  String sessionClock(String name, String clock) {
    return '$name $clock';
  }

  @override
  String sessionClockLeft(String name, String clock) {
    return '$name $clock left';
  }

  @override
  String get pomodoroReset => 'Reset';

  @override
  String get pomodoroResetDone => 'Pomodoro reset';

  @override
  String get longBreakShorter => 'Shorter long break';

  @override
  String get longBreakLonger => 'Longer long break';

  @override
  String get unknownCourse => 'Unknown course';

  @override
  String get maxTime => 'Up to 3 h';

  @override
  String completedPomodoros(int completed) {
    return '$completed of 4 rounds done';
  }

  @override
  String get work => 'Work';

  @override
  String get shortBreak => 'Short break';

  @override
  String get longBreak => 'Long break';

  @override
  String get paused => 'paused';

  @override
  String get resume => 'Resume';

  @override
  String get pause => 'Pause';

  @override
  String get skipBreak => 'Skip break';

  @override
  String get exitAnyway => 'Exit anyway';

  @override
  String get expLevel1 => 'Complete noob';

  @override
  String get expLevel2 => 'Know some basics';

  @override
  String get expLevel3 => 'Comfortable with the subject';

  @override
  String get expLevel4 => 'Advanced level of knowledge';

  @override
  String get expLevel5 => 'Broad experience';

  @override
  String get expLevelDefault => 'Comfortable';

  @override
  String get tip => 'Tip';

  @override
  String get nextDay => 'Next day';

  @override
  String get history => 'History';

  @override
  String get week => 'Week';

  @override
  String get month => 'Month';

  @override
  String get year => 'Year';

  @override
  String get previousWeek => 'Previous week';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get previousYear => 'Previous year';

  @override
  String get nextWeek => 'Next week';

  @override
  String get nextMonth => 'Next month';

  @override
  String get nextYear => 'Next year';

  @override
  String get hours => 'Hours';

  @override
  String get minutes => 'Minutes';

  @override
  String totalThisPeriod(String period) {
    return 'Total this $period';
  }

  @override
  String get targetPerDay => 'A day';

  @override
  String semester(int weeks) {
    return 'Semester, $weeks weeks';
  }

  @override
  String get createGroup => 'Create group';

  @override
  String get createGroupTitle => 'Create a group';

  @override
  String get joinGroup => 'Join group';

  @override
  String get groupName => 'Group name';

  @override
  String get description => 'Description';

  @override
  String get privacy => 'Privacy';

  @override
  String get public => 'Public';

  @override
  String get private => 'Private';

  @override
  String get accessCode => 'Access code';

  @override
  String get members => 'Members';

  @override
  String get leaveGroup => 'Leave group';

  @override
  String get deleteGroup => 'Delete group';

  @override
  String get groupSettings => 'Group settings';

  @override
  String get noGroupsYet => 'You\'re not in any groups yet';

  @override
  String get noSearchResults => 'No groups found.';

  @override
  String get groupsEmpty => 'You are not in a group yet.';

  @override
  String get publicGroupsEmpty => 'No public groups yet.';

  @override
  String get groupsLoadError => 'Could not load groups.';

  @override
  String get createOrJoinPrompt =>
      'Create a new group or join an existing one to collaborate with others';

  @override
  String get signInPrompt => 'Sign in to explore groups.';

  @override
  String errorLoadingMemberships(String error) {
    return 'Error loading memberships: $error';
  }

  @override
  String get findPublicGroupHint => 'Find a group...';

  @override
  String get searchResults => 'Search results';

  @override
  String get joinedSuccessfully => 'Joined group successfully';

  @override
  String get joinedPrivateSuccessfully => 'Joined private group successfully';

  @override
  String joinGroupDialogTitle(String groupName) {
    return 'Join $groupName';
  }

  @override
  String get joinGroupDialogMessage =>
      'Enter the join code to access this private group.';

  @override
  String get joinCodeHint => 'e.g. ABC123';

  @override
  String get publicGroups => 'Public groups';

  @override
  String get joinLimitReached =>
      'You can join up to 10 groups a day. Try again tomorrow.';

  @override
  String get joinTooManyAttempts =>
      'Too many join attempts for this group. Try again later.';

  @override
  String groupComplaint(String email) {
    return 'Report a group to $email';
  }

  @override
  String joinError(String error) {
    return 'Could not join group: $error';
  }

  @override
  String get noDescription => 'No description provided.';

  @override
  String membersCount(int count) {
    return '$count members';
  }

  @override
  String get yourGroup => 'Your group';

  @override
  String get administrator => 'Admin';

  @override
  String get memberLabel => 'Member';

  @override
  String get unableToLoadGroup => 'Unable to load group data';

  @override
  String get checkConnection => 'Please check your internet connection';

  @override
  String get retry => 'Retry';

  @override
  String get groupNotFound => 'Group not found or was deleted.';

  @override
  String get signInToManage => 'You need to be signed in to manage this group.';

  @override
  String get noLongerMember => 'You are no longer a member of this group.';

  @override
  String get groupNameHint => 'Enter group name';

  @override
  String get visibility => 'Visibility';

  @override
  String get descriptionHint => 'Describe your group in a few words';

  @override
  String get codeRequired => 'Code is required';

  @override
  String get codeJoinPrompt => 'This code is required for new members to join.';

  @override
  String get onlyAdminVisibility => 'Only administrators can change settings.';

  @override
  String get saving => 'Saving...';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get membersTitle => 'Members';

  @override
  String get unableToLoadMembers => 'Unable to load member list';

  @override
  String get checkConnectionTryAgain =>
      'Please check your connection and try again';

  @override
  String get noMembersYetLabel => 'No members yet.';

  @override
  String get youAdmin => 'You (admin)';

  @override
  String get youMember => 'You';

  @override
  String get youOwner => 'You (owner)';

  @override
  String get removeMemberTitle => 'Remove member?';

  @override
  String get removeMemberMessage =>
      'Remove this member from the group? They will lose access immediately.';

  @override
  String get memberRemoved => 'Member removed';

  @override
  String get groupUpdated => 'Group updated';

  @override
  String failedToUpdateGroup(String error) {
    return 'Failed to update group: $error';
  }

  @override
  String failedToDeleteGroup(String error) {
    return 'Failed to delete group: $error';
  }

  @override
  String failedToLeaveGroup(String error) {
    return 'Failed to leave group: $error';
  }

  @override
  String failedToRemoveMember(String error) {
    return 'Failed to remove member: $error';
  }

  @override
  String get groupCodeLabel => 'Group code';

  @override
  String get dailyGoal => 'Daily';

  @override
  String get hUnit => 'h';

  @override
  String get mUnit => 'm';

  @override
  String get sUnit => 's';

  @override
  String errorLoadingLeaderboard(String error) {
    return 'Error loading leaderboard: $error';
  }

  @override
  String get courseHiddenFromLeaderboard =>
      'Course is hidden from the leaderboard.';

  @override
  String get courseVisibleInLeaderboard =>
      'Course is visible in the leaderboard.';

  @override
  String get hideFromLeaderboard => 'Hide from Leaderboard';

  @override
  String get unhideFromLeaderboard => 'Unhide from Leaderboard';

  @override
  String get noDataAvailable => 'No data available for this period';

  @override
  String get groupLeaderboard => 'Group leaderboard';

  @override
  String rankLabel(int rank) {
    return '#$rank';
  }

  @override
  String failedToLoadUserData(String error) {
    return 'Failed to load user data: $error';
  }

  @override
  String get sun => 'Sun';

  @override
  String get mon => 'Mon';

  @override
  String get sunday => 'Sunday';

  @override
  String get monday => 'Monday';

  @override
  String get tuesday => 'Tuesday';

  @override
  String get wednesday => 'Wednesday';

  @override
  String get thursday => 'Thursday';

  @override
  String get friday => 'Friday';

  @override
  String get saturday => 'Saturday';

  @override
  String get may => 'May';

  @override
  String get june => 'June';

  @override
  String get august => 'August';

  @override
  String get total => 'Total';

  @override
  String get groupSummary => 'Group summary';

  @override
  String get average => 'Average';

  @override
  String get leader => 'Leader';

  @override
  String get lowest => 'Lowest';

  @override
  String get vsAverage => 'vs. average';

  @override
  String get studyTimeComparison => 'Study time comparison';

  @override
  String get performanceVsGroup => 'Performance vs. group';

  @override
  String get ofAverage => 'of average';

  @override
  String get studyTimeByDay => 'Study time by day';

  @override
  String get bestDay => 'Best day';

  @override
  String get avgDay => 'Average/day';

  @override
  String get member => 'Member';

  @override
  String get todayDataTable => 'Today';

  @override
  String get monthDataTable => 'Month';

  @override
  String get hour => 'hour';

  @override
  String get minute => 'minute';

  @override
  String get second => 'second';

  @override
  String get via => 'via';

  @override
  String get startTime => 'Start';

  @override
  String get endTime => 'End';

  @override
  String get duration => 'Duration';

  @override
  String get reflection => 'Reflection';

  @override
  String get overThis => 'over this';

  @override
  String get credits => 'Credit';

  @override
  String get deleteSession => 'Delete session?';

  @override
  String get deleteSessionMessage =>
      'This will remove the session from your history and statistics.';

  @override
  String get sessionDeleted => 'Session deleted';

  @override
  String get leaveGroupTitle => 'Leave group?';

  @override
  String get leaveGroupMessage => 'Are you sure you want to leave this group?';

  @override
  String get leave => 'Leave';

  @override
  String get deleteGroupTitle => 'Delete group?';

  @override
  String get deleteGroupMessage =>
      'This will permanently delete the group for all members.';

  @override
  String get manageGroup => 'Manage group';

  @override
  String get admin => 'Admin';

  @override
  String get removeMember => 'Remove member';

  @override
  String get makeAdmin => 'Make admin';

  @override
  String get removeAdmin => 'Remove admin';

  @override
  String get owner => 'Owner';

  @override
  String get memberPromoted => 'Member promoted to admin';

  @override
  String get adminDemoted => 'Admin demoted to member';

  @override
  String get failedToPromote => 'Failed to promote member';

  @override
  String get failedToDemote => 'Failed to demote member';

  @override
  String get demoteTooltip => 'Demote to member';

  @override
  String get makeAdminTooltip => 'Make admin';

  @override
  String get cannotEnterFutureTime => 'You cannot enter future time.';

  @override
  String get startTimeLaterThanEndTime =>
      'Start time can’t be later than end time.';

  @override
  String timeAddedToCourse(String courseName) {
    return 'Time added to $courseName';
  }

  @override
  String get currentDay => 'Today';

  @override
  String get thisWeekShort => 'This week';

  @override
  String get thisMonthShort => 'This month';

  @override
  String get thisYearShort => 'This year';

  @override
  String get overall => 'All time';

  @override
  String get dayGoalLabel => 'Day goal';

  @override
  String get weekGoalLabel => 'Week goal';

  @override
  String get off => 'Off';

  @override
  String get customPhotosUnavailable =>
      'Custom photos are temporarily unavailable.';

  @override
  String get unableToPickImage => 'Unable to pick that image.';

  @override
  String get couldNotSaveProfile => 'Could not save profile. Please try again.';

  @override
  String get yourName => 'Your name';

  @override
  String get addPersonalGoal => 'Add a personal goal';

  @override
  String get nameLabel => 'Name';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get majorLabel => 'Major';

  @override
  String get majorRequired => 'Major is required';

  @override
  String get contactLabel => 'How to contact you';

  @override
  String get contactHint => 'Phone number or tg username idk';

  @override
  String get personalGoalLabel => 'Personal goal';

  @override
  String get personalGoalHint => 'Become better';

  @override
  String get chooseAvatar => 'Choose an avatar';

  @override
  String get photoLibraryUnavailable => 'Photo library unavailable';

  @override
  String get iconColor => 'Icon color';

  @override
  String get saved => 'Saved';

  @override
  String get done => 'Done';

  @override
  String get leavePomodoroTitle => 'Leave Pomodoro?';

  @override
  String get leavePomodoroMessage =>
      'The rounds start over. Your time is saved.';

  @override
  String get timeFormatHint => 'HH:MM:SS';

  @override
  String get addCourseFirst => 'Add a course first';

  @override
  String invalidTimeFormat(String format) {
    return 'Enter times as $format';
  }

  @override
  String get signIn => 'Sign in';

  @override
  String get register => 'Register';

  @override
  String get loginSubtitle => 'We missed you pal';

  @override
  String get registerSubtitle => '<3';

  @override
  String get emailAddress => 'Email address';

  @override
  String get password => 'Password';

  @override
  String get displayName => 'Display name';

  @override
  String get createAccount => 'Create account';

  @override
  String get afterCreatingAccount =>
      'After creating an account, you\'ll need to verify your email to start using the app.';

  @override
  String get signedInSuccessfully => 'Signed in successfully';

  @override
  String get enterEmail => 'Please enter your email address.';

  @override
  String get invalidEmail => 'Please enter a valid email address.';

  @override
  String get enterPassword => 'Enter your password.';

  @override
  String get displayNameLength => 'Display name must be at least 2 characters.';

  @override
  String get passwordLength => 'Password must be at least 8 characters.';

  @override
  String get passwordInvalidChars =>
      'Only A–Z, a–z, 0–9 and allowed symbols are supported.';

  @override
  String get displayNameInvalidChars =>
      'Display name can contain only letters and numbers.';

  @override
  String get min8Chars => 'Minimum 8 characters.';

  @override
  String get loadingProfile => 'Loading your profile';

  @override
  String get loggingOut => 'Logging out of account...';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get resetPasswordTitle => 'Reset password';

  @override
  String get resetPasswordSubtitle =>
      'Enter your email. We will send a 6-digit code.';

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String get invalidEmailFormat => 'Enter a valid email address.';

  @override
  String get sessionNotesHint => 'Add notes for this session';

  @override
  String get notesSaved => 'Notes saved';

  @override
  String get failedToPrepareData => 'Failed to prepare offline data.';

  @override
  String sessionFinished(String duration) {
    return 'Session finished: $duration';
  }

  @override
  String get whatDidYouWorkOn => 'What did you work on?';

  @override
  String failedToSaveReflection(String error) {
    return 'Failed to save reflection: $error';
  }

  @override
  String get skip => 'Skip';

  @override
  String get noStreakYet => 'No streak yet';

  @override
  String homeTourTip(int step, int total) {
    return 'Tip $step of $total';
  }

  @override
  String get homeTourStreakTitle => 'Your streak';

  @override
  String get homeTourStreakBody =>
      'Each day you study adds one. Your first session starts it.';

  @override
  String get homeTourWidgetsTitle => 'Your widgets';

  @override
  String get homeTourWidgetsBody =>
      'Each widget shows one part of your day. Tap one to open it.';

  @override
  String get homeTourHoldTitle => 'Make Home yours';

  @override
  String get homeTourHoldBody =>
      'Press and hold this widget, then drag it to a new spot.';

  @override
  String get homeTourMoveTitle => 'Now move it';

  @override
  String get homeTourMoveBody => 'Drag it to a new spot, then let go.';

  @override
  String get homeTourAddTitle => 'Add a widget';

  @override
  String get homeTourAddBody =>
      'Tap + to pick one from the gallery. You can change Home any time.';

  @override
  String get homeTourKeepHolding => 'Keep holding until the ring fills.';

  @override
  String get homeTourNotMoved => 'Not moved yet. Drag it onto another widget.';

  @override
  String get homeTourMoveForMe => 'Move this widget for me';

  @override
  String get homeTourClosed => 'Tips closed. Edit Home is below your widgets.';

  @override
  String nudgeWaitMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'minutes',
      one: 'minute',
    );
    return 'Please wait $minutes $_temp0 before nudging again.';
  }

  @override
  String nudgeWaitSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'seconds',
      one: 'second',
    );
    return 'Please wait $seconds $_temp0 before nudging again.';
  }

  @override
  String get memberCannotReceiveNudges =>
      'This member cannot receive nudges yet.';

  @override
  String get nudgeSent => 'Nudge sent.';

  @override
  String failedToSendNudge(String error) {
    return 'Failed to send nudge: $error';
  }

  @override
  String get cannotNudgeSelf => 'You cannot nudge yourself.';

  @override
  String get userProhibitedNudge => 'This user has disabled nudges.';

  @override
  String get leaderboardHintMessage =>
      '• You can tap any user in the leaderboard to view their study time.\n• Tap the hand icon next to a friend’s avatar to nudge him.';

  @override
  String get habitsNavLabel => 'Habits';

  @override
  String get habitStatistics => 'Habit statistics';

  @override
  String get habitsTabProgress => 'Progress';

  @override
  String get habitsTabList => 'My habits';

  @override
  String get habitsPleaseSignIn => 'Please sign in';

  @override
  String get habitsEmptyToday => 'Nothing due today.';

  @override
  String get habitsEmptyDay => 'Nothing due on this day.';

  @override
  String habitsListError(String error) {
    return 'Error: $error';
  }

  @override
  String get habitsEmptyListTitle => 'No habits yet.';

  @override
  String get habitsAddHabit => 'Add habit';

  @override
  String get habitsEmptyListCta => 'Create your first';

  @override
  String get habitRequirementMarkDone => 'Mark as done';

  @override
  String habitRequirementToday(String current, String target, String unit) {
    return '$current / $target $unit today';
  }

  @override
  String habitRequirementTodayNoUnit(String current, String target) {
    return '$current / $target today';
  }

  @override
  String get habitFrequencyEveryDay => 'Every day';

  @override
  String get habitFrequencySpecificMonth => 'Specific days of month';

  @override
  String get habitFrequencySpecificDates => 'Specific dates';

  @override
  String habitFrequencyDaysLabel(String days) {
    return 'Days: $days';
  }

  @override
  String habitFrequencyInterval(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return 'Every $days $_temp0';
  }

  @override
  String habitFrequencyTimesPerPeriod(int count, String period) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times per $period',
      one: '$count time per $period',
    );
    return '$_temp0';
  }

  @override
  String get habitPeriodWeek => 'Week';

  @override
  String get habitPeriodMonth => 'Month';

  @override
  String get habitPeriodYear => 'Year';

  @override
  String get habitDailyOverview => 'Daily overview';

  @override
  String get habitNoHabitsThisDay => 'No habits completed on this day.';

  @override
  String get habitMinutesShort => 'min';

  @override
  String get habitLogSetTotal => 'Set total';

  @override
  String get habitLogAddMore => 'Add more';

  @override
  String get habitUpdateProgress => 'Update progress';

  @override
  String get habitLogSetValueTitle => 'Set value';

  @override
  String get habitClearTime => 'Clear time';

  @override
  String habitProgressLabel(String date) {
    return 'Progress, $date';
  }

  @override
  String habitLogSettingTotal(String total) {
    return 'Setting total to $total';
  }

  @override
  String habitLogAdding(String value, String existing) {
    return 'Adding $value to $existing';
  }

  @override
  String habitGoalLabel(String goal) {
    return 'Goal: $goal';
  }

  @override
  String get habitCreateTitle => 'Create new habit';

  @override
  String get habitTrackingTitle => 'Tracking type';

  @override
  String get habitExplainHabit => 'Explain your habit';

  @override
  String get habitNameLabel => 'Habit name';

  @override
  String get habitNameHint => '';

  @override
  String get habitCategoryLabel => 'Category';

  @override
  String get habitCategoryNew => 'New category';

  @override
  String get habitCategoryNameLabel => 'Category name';

  @override
  String get habitCategoryNameHint => 'e.g. reading';

  @override
  String get habitCategoryDeleteTitle => 'Delete category';

  @override
  String habitCategoryDeleteMessage(String name) {
    return 'Delete \"$name\"? This cannot be undone.';
  }

  @override
  String get habitCategoryCreateAction => 'Create custom';

  @override
  String get habitBack => 'Back';

  @override
  String get habitNext => 'Next';

  @override
  String get habitYesNo => 'Yes / No';

  @override
  String get habitNumeric => 'Numeric';

  @override
  String get habitTime => 'Time';

  @override
  String get habitTrackingYesNoDescription =>
      'Mark whether you completed the habit or not.';

  @override
  String get habitTrackingNumericDescription =>
      'Set a specific number to reach each day.';

  @override
  String get habitTrackingTimeDescription =>
      'Set a time duration as your daily goal.';

  @override
  String get habitComparatorAtLeast => 'At least';

  @override
  String get habitComparatorLessThan => 'Less than';

  @override
  String get habitComparatorExactly => 'Exactly';

  @override
  String get habitComparatorAny => 'Any value';

  @override
  String get habitValueLabel => 'Value';

  @override
  String get habitUnitLabel => 'Unit';

  @override
  String get habitUnitHint => 'Unit, such as pages';

  @override
  String get habitPerDay => 'per day';

  @override
  String get habitTimeLabel => 'hours : minutes : seconds';

  @override
  String get habitTimePlaceholder => '00:00:00';

  @override
  String get habitFrequencyPrompt => 'Choose how often the habit should repeat';

  @override
  String get habitFrequencySpecificTitle => 'Specific days';

  @override
  String get habitFrequencyDailyDescription =>
      'Do the habit daily without skipping.';

  @override
  String get habitFrequencySpecificDescription =>
      'Choose exact weekdays or dates.';

  @override
  String get habitFrequencyPeriodWeekLabel => 'Week';

  @override
  String get habitFrequencyPeriodMonthLabel => 'Month';

  @override
  String get habitFrequencyPeriodYearLabel => 'Year';

  @override
  String get habitFrequencyTimesPerPeriodTitle => 'Days per period';

  @override
  String get habitFrequencyTimesPerPeriodDescription =>
      'Set how many days within a week, month, or year.';

  @override
  String get habitTimesPerLabel => 'times per';

  @override
  String get habitFrequencyWorkRestTitle => 'Work / Rest';

  @override
  String get habitFrequencyWorkRestDescription =>
      'Set a repeating cycle. Work is days when you do the habit, rest is days off.';

  @override
  String get habitWorkLabel => 'Work';

  @override
  String get habitRestLabel => 'Rest';

  @override
  String get habitChooseTimeRangeTitle =>
      'Choose the time range when you want to start';

  @override
  String get habitSchedulingTitle => 'Scheduling';

  @override
  String get habitStartDateLabel => 'Start date';

  @override
  String get habitEndDateLabel => 'End date (optional)';

  @override
  String get habitNoEndDate => 'No end date';

  @override
  String get habitCreateAction => 'Create habit';

  @override
  String get habitForever => 'Forever';

  @override
  String get habitAddDateAction => 'Add date';

  @override
  String get habitScheduleTitle => 'Schedule';

  @override
  String get habitFrequencySectionTitle => 'Frequency';

  @override
  String get habitSelectDatePlaceholder => 'Select';

  @override
  String get habitDeleteTitle => 'Delete habit?';

  @override
  String get habitDeleteMessage => 'This action cannot be undone.';

  @override
  String get habitEditTitle => 'Edit habit';

  @override
  String get habitGeneralSection => 'General';

  @override
  String get habitAdvancedSection => 'Advanced';

  @override
  String get habitConnectCourse => 'Connect course';

  @override
  String get habitCourseSyncHint =>
      'Syncs progress when you study for these courses.';

  @override
  String get habitCourseNumericWarning =>
      'Switch to Yes/No or Time to connect courses.';

  @override
  String get habitReminderDisabledTitle => 'Remind me';

  @override
  String get habitReminderDisabledSubtitle => 'Coming soon';

  @override
  String get habitArchiveTitle => 'Archive habit';

  @override
  String get habitArchivedLabel => 'Archived';

  @override
  String get habitResetProgressTitle => 'Reset habit progress';

  @override
  String get habitResetProgressSubtitle => 'Clears all history';

  @override
  String get habitResetProgressConfirmTitle => 'Reset habit progress?';

  @override
  String get habitResetProgressConfirmMessage =>
      'This will delete all completion history for this habit.';

  @override
  String get habitUnarchived => 'Habit unarchived';

  @override
  String get connectionsTabLabel => 'People';

  @override
  String get addPersonTitle => 'Add Person';

  @override
  String get editPersonTitle => 'Edit Person';

  @override
  String get personNameLabel => 'Name';

  @override
  String get personNameHint => 'Enter full name';

  @override
  String get groupsLabel => 'Groups';

  @override
  String get tagsLabel => 'Tags';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get emailLabel => 'Email';

  @override
  String get notesLabel => 'Notes';

  @override
  String get lastContactedLabel => 'Last contacted';

  @override
  String get remindMeLabel => 'Remind me to reach out';

  @override
  String get manageGroupsTitle => 'Manage Groups';

  @override
  String get interactionLogTitle => 'Interaction Log';

  @override
  String get markContactedToday => 'Mark contacted today';

  @override
  String get noConnectionsPlaceholder => 'No people yet';

  @override
  String get searchConnectionsHint => 'Search people...';

  @override
  String get filterAll => 'All';

  @override
  String get sortByRecent => 'Recent';

  @override
  String get sortByName => 'Name';

  @override
  String get sortByPriority => 'Priority';

  @override
  String get deleteContactTitle => 'Delete Contact?';

  @override
  String deleteContactMessage(String name) {
    return 'Are you sure you want to delete \"$name\"?';
  }

  @override
  String get deleteConnectionGroupTitle => 'Delete Group?';

  @override
  String deleteConnectionGroupMessage(String name) {
    return 'This will remove \"$name\" from all contacts. This action cannot be undone.';
  }

  @override
  String get renameGroup => 'Rename';

  @override
  String get newGroup => 'New Group';

  @override
  String get editGroup => 'Edit Group';

  @override
  String get groupNameLabel => 'Group name';

  @override
  String get noInteractionsYet => 'No interactions recorded yet';

  @override
  String get addInteractionHint => 'What did you discuss?';

  @override
  String get habitUnarchiveAction => 'Unarchive';

  @override
  String get archivedHabitsTitle => 'Archived habits';

  @override
  String get archivedHabitsEmpty => 'No archived habits';

  @override
  String get habitsCalendarTitle => 'Calendar';

  @override
  String get habitTimeHourShort => 'H';

  @override
  String get habitTimeMinuteShort => 'M';

  @override
  String get habitTimeSecondShort => 'S';

  @override
  String get habitCategoryStudy => 'Study';

  @override
  String get habitCategorySports => 'Sports';

  @override
  String get habitCategoryQuitBadHabit => 'Quit a bad habit';

  @override
  String get habitCategoryHome => 'Home';

  @override
  String get habitCategoryHealth => 'Health';

  @override
  String get habitCategoryWork => 'Work';

  @override
  String get habitResetProgressMessage =>
      'All progress history for this habit will be deleted. This cannot be undone.';

  @override
  String get habitResetProgressAction => 'Reset';

  @override
  String get habitFrequencyRepeatsTitle => 'Repeats';

  @override
  String habitFrequencyEveryXDays(int count) {
    return 'Every $count days';
  }

  @override
  String get habitDragToCategorize => 'Drag to categorize';

  @override
  String get habitStatsEmptyState =>
      'No habits found. Add a habit to start tracking your progress. It is cool trust me!';

  @override
  String get habitStatsCompletionRate => 'Completion rate';

  @override
  String get habitStatsCompleted => 'Completed';

  @override
  String get habitStatsMissed => 'Missed';

  @override
  String get habitReportDownload => 'Download Report';

  @override
  String get habitReportTitle => 'Download report';

  @override
  String get habitReportDownloadAction => 'Download';

  @override
  String get shareFile => 'Share file';

  @override
  String habitReportSaved(String path) {
    return 'Saved to: $path';
  }

  @override
  String habitReportFileName(String month, int year) {
    return 'habits_${month}_$year';
  }

  @override
  String habitReportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get csvDay => 'Day';

  @override
  String get csvTotalCompleted => 'Total completed';

  @override
  String get csvTarget => 'Target';

  @override
  String get csvRate => 'Rate';

  @override
  String get exportFormat => 'Export format';

  @override
  String get exportFormatCSV => 'CSV';

  @override
  String get exportFormatExcel => 'Excel';

  @override
  String get exportSuccess => 'Export successful';

  @override
  String get exportSuccessMessage => 'Your file has been saved successfully';

  @override
  String get openFile => 'Open file';

  @override
  String get close => 'Close';

  @override
  String get interactionCalendarTitle => 'Interaction Calendar';

  @override
  String get signInToViewConnections => 'Please sign in to view your people.';

  @override
  String get personNotFound => 'Person not found';

  @override
  String errorSaving(String error) {
    return 'Error saving: $error';
  }

  @override
  String get add => 'Add';

  @override
  String get habitWeekNext => 'Next week';

  @override
  String get habitWeekLast => 'Last week';

  @override
  String get habitWeeksAgo => 'weeks ago';

  @override
  String get habitWeekCurrent => 'This week';

  @override
  String get habitCategoryTaken => 'You already have this category';

  @override
  String get habitUndo => 'Undo';

  @override
  String get habitNothingDue => 'Nothing due this day';

  @override
  String get habitReorder => 'Reorder habits';

  @override
  String get habitArchive => 'Archive';

  @override
  String get habitRestore => 'Restore';

  @override
  String habitRestoreNamed(String name) {
    return 'Restore $name';
  }

  @override
  String habitDeleteNamed(String name) {
    return 'Delete $name';
  }

  @override
  String habitDeleteNamedTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get habitDeleteBody => 'Its history goes too. Archive keeps it.';

  @override
  String get habitDeleteArchivedBody => 'Its history goes too.';

  @override
  String habitWasArchived(String name) {
    return '$name archived';
  }

  @override
  String habitWasRestored(String name) {
    return '$name restored';
  }

  @override
  String habitWasDeleted(String name) {
    return '$name deleted';
  }

  @override
  String habitWasReset(String name) {
    return '$name reset';
  }

  @override
  String habitAdded(String name) {
    return '$name added';
  }

  @override
  String habitAddedFirstOn(String date) {
    return 'Added, first on $date';
  }

  @override
  String habitLimit(int count) {
    return 'You can have up to $count habits';
  }

  @override
  String habitAmountOf(String done, String target) {
    return '$done of $target';
  }

  @override
  String habitOfTarget(String target) {
    return 'of $target';
  }

  @override
  String get habitStateDone => 'Done';

  @override
  String get habitStateNotDone => 'Not done';

  @override
  String get habitStateTodo => 'To do';

  @override
  String get habitStateRest => 'Rest';

  @override
  String get habitStateToday => 'today';

  @override
  String get habitStreak => 'Streak';

  @override
  String get habitBest => 'Best';

  @override
  String get habitKept => 'Kept';

  @override
  String get habitKeptNew => 'New';

  @override
  String habitDateRange(String start, String end) {
    return '$start to $end';
  }

  @override
  String habitTodayNamed(String day) {
    return 'Today, $day';
  }

  @override
  String habitMarkNamed(String name) {
    return 'Mark $name done';
  }

  @override
  String habitUnmarkNamed(String name) {
    return 'Undo $name';
  }

  @override
  String habitLogNamed(String name) {
    return 'Log $name';
  }

  @override
  String habitLessNamed(String amount) {
    return 'Take away $amount';
  }

  @override
  String habitMoreNamed(String amount) {
    return 'Add $amount';
  }

  @override
  String habitCycle(int work, int rest) {
    String _temp0 = intl.Intl.pluralLogic(
      work,
      locale: localeName,
      other: '$work days on',
      one: '$work day on',
    );
    return '$_temp0, $rest off';
  }

  @override
  String habitMonthDays(int count, String days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Days $days each month',
      one: 'Day $days each month',
    );
    return '$_temp0';
  }

  @override
  String habitMonthDayCount(int count) {
    return '$count days each month';
  }

  @override
  String habitYearDayCount(int count) {
    return '$count dates a year';
  }

  @override
  String habitTimesAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times a week',
      one: 'Once a week',
    );
    return '$_temp0';
  }

  @override
  String habitTimesAMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times a month',
      one: 'Once a month',
    );
    return '$_temp0';
  }

  @override
  String habitTimesAYear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times a year',
      one: 'Once a year',
    );
    return '$_temp0';
  }

  @override
  String get habitTimesPerWeek => 'times per week';

  @override
  String get habitTimesPerMonth => 'times per month';

  @override
  String get habitTimesPerYear => 'times per year';

  @override
  String get habitTimesPerPeriod => 'Times per period';

  @override
  String get habitNoDays => 'No days chosen';

  @override
  String habitSeconds(int count) {
    return '$count s';
  }

  @override
  String habitMoreUnit(String unit) {
    return 'More $unit';
  }

  @override
  String habitFewerUnit(String unit) {
    return 'Fewer $unit';
  }

  @override
  String habitDayOfMonth(int day) {
    return 'Day $day';
  }

  @override
  String habitRemoveDate(String date) {
    return 'Remove $date';
  }

  @override
  String get habitRemoveEndDate => 'Remove the end date';

  @override
  String get habitPreviousMonth => 'Previous month';

  @override
  String get habitNextMonth => 'Next month';

  @override
  String habitColorNumber(int index) {
    return 'Color $index';
  }

  @override
  String habitIconNumber(int index) {
    return 'Icon $index';
  }

  @override
  String habitDayShare(String day, int done, int total) {
    return '$day, $done of $total done';
  }

  @override
  String get copiedToClipboard => 'Copied to clipboard';

  @override
  String get sessionNotificationTitle => 'Session reminder';

  @override
  String sessionNotificationBody(String name) {
    return 'It is time for your $name session.';
  }

  @override
  String get memberFallbackName => 'Member';

  @override
  String get joinCodeTooShort => 'Use at least 8 characters.';

  @override
  String get sessionNotificationAction => 'Start session';

  @override
  String get updateRequiredTitle => 'Update NUmer';

  @override
  String get updateRequiredBody =>
      'This version is no longer supported. Install the latest version to continue.';

  @override
  String get updateRequiredAction => 'Update';

  @override
  String get codeScreenTitle => 'Enter the code';

  @override
  String codeScreenSubtitle(String email) {
    return 'We sent a 6-digit code to $email';
  }

  @override
  String get codeFieldLabel => '6-digit code';

  @override
  String get verifyCodeButton => 'Verify';

  @override
  String get resendCode => 'Resend code';

  @override
  String resendCodeIn(int seconds) {
    return 'Resend code in $seconds s';
  }

  @override
  String get newCodeSent => 'New code sent.';

  @override
  String codeInvalid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attempts left.',
      one: '1 attempt left.',
    );
    return 'Wrong code. $_temp0';
  }

  @override
  String get codeInvalidOrExpired =>
      'Wrong or expired code. Request a new one.';

  @override
  String get codeExpired => 'Code expired. Request a new one.';

  @override
  String get codeTooManyAttempts =>
      'Too many wrong attempts. Request a new code.';

  @override
  String codeRateLimited(int seconds) {
    return 'Too many requests. Try again in $seconds s.';
  }

  @override
  String get codeDeliveryFailed => 'Could not send the email. Try again.';

  @override
  String get codeCheckFailed => 'Could not check the code. Try again.';

  @override
  String get codeOffline => 'No connection. Check the network and try again.';

  @override
  String get emailVerifiedMessage => 'Email verified.';

  @override
  String get sendResetCode => 'Send code';

  @override
  String resetCodeSentGeneric(String email) {
    return 'If an account exists for $email, a code is on its way.';
  }

  @override
  String get newPasswordTitle => 'Set a new password';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get confirmPasswordLabel => 'Repeat the password';

  @override
  String get passwordsDontMatch => 'The passwords do not match.';

  @override
  String get savePasswordButton => 'Save password';

  @override
  String get passwordResetSuccess =>
      'Password changed. Sign in with the new password.';

  @override
  String get passwordResetUnconfirmed =>
      'Sign in with the new password. If that fails, reset it again.';

  @override
  String get resetSessionExpired => 'This reset expired. Start again.';

  @override
  String get resetStartOver => 'Start again';

  @override
  String get resetRequestFailed => 'Could not send the request. Try again.';

  @override
  String get passwordSaveFailed => 'Could not save the password. Try again.';

  @override
  String get loadingHint => 'Loading';

  @override
  String get focusDone => 'Done';

  @override
  String get emailInUseHint =>
      'This email already has an account. Sign in or reset the password.';

  @override
  String get authWrongCredentials => 'Wrong email or password. Try again.';

  @override
  String get authAccountDisabled =>
      'This account is disabled. Use a different account.';

  @override
  String get authTooManyAttempts =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String get authSignInFailed => 'Could not sign in. Try again.';

  @override
  String get authAccountCreationFailed =>
      'Could not create the account. Try again.';

  @override
  String get authNotSignedIn => 'You are signed out. Sign in and try again.';

  @override
  String get authEmailNotVerified =>
      'Email not verified yet. Enter the code we sent.';

  @override
  String get authVerificationCheckFailed =>
      'Could not check verification. Try again.';

  @override
  String get authDataDownloadFailed =>
      'Could not download your data. Check the connection and try again.';

  @override
  String get loadingProfileFailed => 'Could not load your profile.';

  @override
  String get authSessionExpired => 'Your sign-in has expired. Sign in again.';

  @override
  String get notificationsAskTitle => 'Turn on notifications?';

  @override
  String get notificationsAskBody =>
      'NUmer shows the study session you are recording, your bookings and events, and nudges from your groups.';

  @override
  String get notificationsAskConfirm => 'Turn on';

  @override
  String get completeProfileTitle => 'Complete your profile';

  @override
  String get completeSetupButton => 'Finish setup';

  @override
  String get nudgeNotificationTitle => 'Nudge';

  @override
  String get navStudy => 'Study';

  @override
  String get studyCoursesTitle => 'Courses';

  @override
  String get studySeeAll => 'See all';

  @override
  String get studyNoSessions => 'No sessions yet';

  @override
  String courseStudied(String label, String time) {
    return '$label $time';
  }

  @override
  String get courseNotStudiedToday => 'Not studied today';

  @override
  String courseWeekProgress(String done, String goal) {
    return '$done of $goal this week';
  }

  @override
  String courseDayProgress(String done, String goal) {
    return '$done of $goal today';
  }

  @override
  String courseGoalOf(String goal) {
    return 'of $goal';
  }

  @override
  String get courseSetGoal => 'Set a weekly goal';

  @override
  String courseDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get courseDeleteBody => 'Its grades, sessions and time go with it.';

  @override
  String get goalWeeklyTitle => 'Weekly goal';

  @override
  String goalWeekSoFar(String time) {
    return '$time this week so far';
  }

  @override
  String get sessionNoteTitle => 'Note';

  @override
  String get sessionTitle => 'Session';

  @override
  String get sessionDeleteAction => 'Delete session';

  @override
  String statsUpNow(String period, String time) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'week': 'Up $time on this time last week',
      'month': 'Up $time on this time last month',
      'other': 'Up $time on this time last year',
    });
    return '$_temp0';
  }

  @override
  String statsDownNow(String period, String time) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'week': '$time less than this time last week',
      'month': '$time less than this time last month',
      'other': '$time less than this time last year',
    });
    return '$_temp0';
  }

  @override
  String statsUpPast(String period, String time) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'week': 'Up $time on the week before',
      'month': 'Up $time on the month before',
      'other': 'Up $time on the year before',
    });
    return '$_temp0';
  }

  @override
  String statsDownPast(String period, String time) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'week': '$time less than the week before',
      'month': '$time less than the month before',
      'other': '$time less than the year before',
    });
    return '$_temp0';
  }

  @override
  String statsSame(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'week': 'Same as the week before',
      'month': 'Same as the month before',
      'other': 'Same as the year before',
    });
    return '$_temp0';
  }

  @override
  String statsFirst(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'week': 'Your first week',
      'month': 'Your first month',
      'other': 'Your first year',
    });
    return '$_temp0';
  }

  @override
  String get statsAverageDay => 'Average day';

  @override
  String get statsBestNone => 'None yet';

  @override
  String get statsCalendar => 'Study days';

  @override
  String get navCampus => 'Campus';

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get aboutTitle => 'About';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get contactSupport => 'Contact support';

  @override
  String get appVersion => 'Version';

  @override
  String get linkOpenFailed => 'Could not open the link.';

  @override
  String get campusSearchHint => 'Search';

  @override
  String get campusNoMatch => 'No matches.';

  @override
  String get campusClearSearch => 'Clear';

  @override
  String get homeOffline =>
      'No connection. Your changes are saved on this device.';

  @override
  String homeDayStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'day streak',
      one: 'day streak',
    );
    return '$_temp0';
  }

  @override
  String get homeStudiedToday => 'Studied today';

  @override
  String get homeNotStudiedToday => 'Not yet today';

  @override
  String get homeStartStreak => 'Study today to start your streak';

  @override
  String homeStudiedDays(int days) {
    return 'Studied on $days of the last 7 days';
  }

  @override
  String get homeEdit => 'Edit Home';

  @override
  String get homeAddWidget => 'Add widget';

  @override
  String get homeNoWidgets => 'No widgets on Home.';

  @override
  String get homeOnHome => 'On Home';

  @override
  String get homeSizeSmall => 'Small';

  @override
  String get homeSizeMedium => 'Medium';

  @override
  String get homeSizeLarge => 'Large';

  @override
  String get homeWidgetRemove => 'Remove';

  @override
  String get homeWidgetOptions => 'change size or remove';

  @override
  String get homeMoveEarlier => 'Move earlier';

  @override
  String get homeMoveLater => 'Move later';

  @override
  String homeWidgetPosition(String name, int index, int total) {
    return '$name, position $index of $total';
  }

  @override
  String homeWidgetAdded(String name) {
    return 'Added $name';
  }

  @override
  String homeWidgetRemoved(String name) {
    return 'Removed $name';
  }

  @override
  String homeRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get homeRemoveBody => 'You can add it again from the gallery.';

  @override
  String get homeWidgetToday => 'Today\'s study';

  @override
  String get homeWidgetWeek => 'Study week';

  @override
  String get homeWidgetGroup => 'Study group';

  @override
  String get homeWidgetTodayInfo =>
      'See your minutes today against your daily goal.';

  @override
  String get homeWidgetHabitsInfo => 'Check off today and keep the week whole.';

  @override
  String get homeWidgetUpcomingInfo =>
      'See what is next from your campus modules.';

  @override
  String get homeWidgetWeekInfo => 'Compare this week with the last one.';

  @override
  String get homeWidgetGroupInfo => 'Follow the group goal and who leads it.';

  @override
  String get homeWidgetGpaInfo =>
      'Track your semester GPA against your target.';

  @override
  String get homeWidgetNewsInfo => 'Read the latest from campus.';

  @override
  String get homeSyncFailed =>
      'Could not sync. Your changes are saved on this device.';

  @override
  String get homeSyncParked =>
      'Some changes could not sync. They are kept on this device.';

  @override
  String homeOf(String total) {
    return 'of $total';
  }

  @override
  String homeCountOf(String done, String total) {
    return '$done of $total';
  }

  @override
  String get homeGoalReached => 'Goal reached';

  @override
  String get homeNoCourses => 'No courses yet';

  @override
  String get homeNoStudyToday => 'No study yet today';

  @override
  String homeSessionNow(String course) {
    return '$course, now';
  }

  @override
  String get homeHabitsDone => 'done';

  @override
  String get homeHabitsWord => 'habits';

  @override
  String homeHabitsToday(int done, int total) {
    return '$done of $total today';
  }

  @override
  String homeHabitsLeft(int count) {
    return '$count left';
  }

  @override
  String get homeHabitsAllDone => 'All done';

  @override
  String get homeHabitsEveryDone => 'Every habit done';

  @override
  String get homeHabitsNone => 'No habits yet';

  @override
  String get homeHabitsPitch => 'Track a few small things each day';

  @override
  String get homeHabitsHint => 'Your habits and streaks will show here.';

  @override
  String get homeHabitsNothingDue => 'Nothing due today';

  @override
  String homeHabitsWeekDone(int count) {
    return 'All done on $count of the last 7 days';
  }

  @override
  String homeHabitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
  }

  @override
  String homeHabitWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '$count week',
    );
    return '$_temp0';
  }

  @override
  String homeHabitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '$count month',
    );
    return '$_temp0';
  }

  @override
  String homeHabitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '$count year',
    );
    return '$_temp0';
  }

  @override
  String get homeUpcomingNone => 'Nothing planned';

  @override
  String get homeUpcomingNoneWeek => 'Nothing planned this week';

  @override
  String get homeUpcomingNoneElse => 'Nothing else planned';

  @override
  String get homeUpcomingHint => 'Bookings and event reminders will show here';

  @override
  String get homeUpcomingBrowse => 'Browse events';

  @override
  String homeUpcomingMore(int count) {
    return '+$count more';
  }

  @override
  String get homeUpcomingSoon => 'Starting soon';

  @override
  String get homeUpcomingBooking => 'Booking';

  @override
  String get homeUpcomingEvent => 'Event';

  @override
  String get homeWeekTitle => 'This week';

  @override
  String homeWeekUp(String time) {
    return 'Up $time on this time last week';
  }

  @override
  String homeWeekDown(String time) {
    return '$time less than this time last week';
  }

  @override
  String get homeWeekSame => 'Same as this time last week';

  @override
  String get homeWeekStarts => 'Your week starts here';

  @override
  String get homeWeekStudyOnce => 'Study once to fill your week';

  @override
  String get homeWeekDaysHere => 'Days show up here';

  @override
  String get homeWeekOnceStudied => 'Once you study';

  @override
  String get homeWeekTopCourse => 'Top course';

  @override
  String get homeExampleCourseA => 'Calculus II';

  @override
  String get homeExampleCourseB => 'General Physics I';

  @override
  String get homeExampleHabitRead => 'Read 20 pages';

  @override
  String get homeExampleHabitGym => 'Gym';

  @override
  String get homeExampleHabitWater => 'Drink water';

  @override
  String get homeExampleHabitNotes => 'Review notes';

  @override
  String get homeExampleEvent => 'Career fair';

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String durationHours(int hours) {
    return '$hours h';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get newsTitle => 'News';

  @override
  String get newsPinned => 'Pinned';

  @override
  String get newsEmpty => 'No news yet.';

  @override
  String get newsRefresh => 'Refresh';

  @override
  String get newsLoadError => 'Could not load news.';

  @override
  String newsUpdatedMinutes(int minutes) {
    return 'Updated $minutes min ago';
  }

  @override
  String newsUpdatedHours(int hours) {
    return 'Updated $hours h ago';
  }

  @override
  String get newsSourceNumer => 'NUmer';

  @override
  String get newsKindEvent => 'Event';

  @override
  String get newsOpenLink => 'Open link';

  @override
  String get moduleGradusTitle => 'GPA';

  @override
  String get moduleGradusSubtitle => 'Grades and GPA by semester';

  @override
  String get gradesTitle => 'Grades';

  @override
  String get gradesAdd => 'Add grade';

  @override
  String get gradesAddTitle => 'Add grade';

  @override
  String get gradesEditTitle => 'Edit grade';

  @override
  String get gradesDelete => 'Delete grade';

  @override
  String gradesDeleted(String name) {
    return '$name deleted';
  }

  @override
  String get gradesUndo => 'Undo';

  @override
  String get gradesSaveFailed => 'Could not save the grade.';

  @override
  String get gradesStillSyncing => 'Still syncing, try again in a moment.';

  @override
  String get gradesNeedCredits =>
      'To keep grades, give this course credits, up to 24';

  @override
  String gradesEmpty(String credits) {
    return 'No grades yet, $credits';
  }

  @override
  String gradesNoneGraded(String credits) {
    return 'Nothing graded yet, $credits';
  }

  @override
  String gradesPoints(String points, String credits) {
    return '$points points, $credits';
  }

  @override
  String get gradesFinalLetter => 'Final letter';

  @override
  String get gradesSetLetter => 'Set the final letter';

  @override
  String get gradesRemoveLetter => 'Remove the letter';

  @override
  String gradesWeightOf(String weight) {
    return '$weight% of the grade';
  }

  @override
  String gradesScoreOf(String score, String maximum) {
    return '$score of $maximum';
  }

  @override
  String get gradesNotYet => 'Not yet';

  @override
  String gradesNeedOn(String percent, String work, String letter, num count) {
    return '$percent% on the $work keeps $letter';
  }

  @override
  String gradesNeedLeft(String percent, String letter, num count) {
    return '$percent% in what is left keeps $letter';
  }

  @override
  String gradesPassOn(String percent, String work, String letter, num count) {
    return '$percent% on the $work gets a $letter';
  }

  @override
  String gradesPassLeft(String percent, String letter, num count) {
    return '$percent% in what is left gets a $letter';
  }

  @override
  String gradesSafe(String letter) {
    return '$letter is safe';
  }

  @override
  String get gradesNothingLeft => 'Everything is graded';

  @override
  String get gradesOutOfReach => 'A pass is out of reach';

  @override
  String get gradesNameHint => 'Name, like Midterm 1';

  @override
  String get gradesName => 'Name';

  @override
  String get gradesScore => 'Score';

  @override
  String get gradesOutOf => 'Out of';

  @override
  String get gradesWeight => 'Weight, %';

  @override
  String get gradesHintLater => 'Leave the score empty until it is graded';

  @override
  String get gradesHintFull => 'The weights add up to 100%';

  @override
  String gradesHintAfter(String weight) {
    return '$weight% of the grade is left after this';
  }

  @override
  String gradesHintOver(String weight) {
    return 'Only $weight% of the grade is left';
  }

  @override
  String get gradesHintTaken => 'All 100% of the grade is taken';

  @override
  String gradesHintScore(String maximum) {
    return 'The score is above $maximum';
  }

  @override
  String get gradesHintZero => 'The weight and the maximum must be above 0';

  @override
  String semesterFall(String year) {
    return 'Fall $year';
  }

  @override
  String semesterSpring(String year) {
    return 'Spring $year';
  }

  @override
  String semesterSummer(String year) {
    return 'Summer $year';
  }

  @override
  String get gpaAllSemesters => 'All semesters';

  @override
  String get gpaCurrentSemester => 'Current semester';

  @override
  String get gpaEditSemesters => 'Edit semesters';

  @override
  String gpaSemesterFigures(String gpa, String credits) {
    return '$gpa, $credits';
  }

  @override
  String get gpaNoGrade => 'No grade';

  @override
  String get gpaTargetNotSet => 'Not set';

  @override
  String get gpaTargetClear => 'Clear target';

  @override
  String get gpaTargetHint => 'A GPA up to 4.00';

  @override
  String get gpaTargetRaise => 'Raise by 0.01';

  @override
  String get gpaTargetLower => 'Lower by 0.01';

  @override
  String homeGpaAboveTarget(String gap) {
    return '$gap above target';
  }

  @override
  String homeGpaBelowTarget(String gap) {
    return '$gap below target';
  }

  @override
  String get homeGpaOnTarget => 'On target';

  @override
  String get homeGpaTarget => 'Target';

  @override
  String get homeGpaCumulative => 'CGPA';

  @override
  String get homeGpaSemester => 'Semester';

  @override
  String homeGpaCredits(num count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value credits',
      one: '$value credit',
    );
    return '$_temp0';
  }

  @override
  String get homeGpaEmpty => 'No grades yet';

  @override
  String get homeGpaNone => 'No GPA yet';

  @override
  String get homeGroupTitle => 'Study group';

  @override
  String get homeGroupEmpty => 'No group yet';

  @override
  String get homeGroupEmptyHint => 'Join one to see the week together';

  @override
  String get homeGroupUnavailable => 'Could not load the group';

  @override
  String get homeGroupNewWeek => 'New week';

  @override
  String get homeGroupNobodyYet => 'Nobody has studied yet';

  @override
  String get homeGroupThisWeek => 'this week';

  @override
  String homeGroupAhead(String time, String name) {
    return '$time ahead of $name';
  }

  @override
  String homeGroupBehind(String time, String name) {
    return '$time behind $name';
  }

  @override
  String homeGroupLevel(String name) {
    return 'Level with $name';
  }

  @override
  String get homeGroupAlone => 'Only you so far';

  @override
  String homeGroupRankSuffix(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'one': 'st',
      'two': 'nd',
      'few': 'rd',
      'other': 'th',
    });
    return '$_temp0';
  }

  @override
  String homeGroupHoursShort(int hours, String minutes) {
    return '$hours h $minutes';
  }

  @override
  String homeGroupQuiet(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '$days day',
    );
    return '0 min, quiet for $_temp0';
  }

  @override
  String homeNudge(String name) {
    return 'Nudge $name';
  }

  @override
  String homeNudged(String name) {
    return 'Nudged $name';
  }

  @override
  String get homeNudgeFailed => 'Could not send the nudge.';

  @override
  String get homeNudgeDailyLimit => 'You have used your nudges for today.';

  @override
  String homeNewsNew(int count) {
    return '$count new';
  }

  @override
  String homeNewsMarkRead(String title) {
    return 'Mark $title as read';
  }

  @override
  String get homeNewsSeeAll => 'See all';

  @override
  String get homeNewsCaughtUp => 'All caught up';

  @override
  String homeNewsPosted(String day) {
    return 'Posted $day';
  }

  @override
  String homeNewsPinnedPosted(String day) {
    return 'Pinned, posted $day';
  }

  @override
  String get homeNewsToday => 'today';

  @override
  String get homeNewsYesterday => 'yesterday';

  @override
  String get homeExampleSemester => 'Fall 2026';

  @override
  String get homeExampleGrades =>
      'Calculus,Physics,Coding,History,Algebra,Biology';

  @override
  String get homeExampleGroup => 'Study squad';

  @override
  String get homeExampleNames => 'Aruzhan,Daniyar,Madi,Zarina';

  @override
  String get homeExampleNewsTitle => 'Exam timetable is out';

  @override
  String get homeExampleNewsBody => 'Check your final exam dates and rooms';

  @override
  String get moduleClavisTitle => 'Piano room';

  @override
  String get moduleClavisSubtitle => 'Book the practice room';

  @override
  String clavisReminderBody(String time) {
    return 'Your piano room booking starts at $time.';
  }

  @override
  String get moduleEventsTitle => 'Events';

  @override
  String get moduleEventsSubtitle => 'Events on campus';

  @override
  String get moduleMutoTitle => 'Marketplace';

  @override
  String get moduleMutoSubtitle => 'Buy and sell between students';

  @override
  String get moduleMenu => 'More';

  @override
  String get eventsLinkTelegram => 'Link Telegram';

  @override
  String get eventsTelegramLinked => 'Telegram is linked.';

  @override
  String get eventsTelegramNotLinked => 'Telegram is not linked yet.';

  @override
  String get eventsTelegramFailed => 'Could not open Telegram. Try again.';

  @override
  String eventsReminderBody(String title, String time) {
    return '$title starts at $time.';
  }

  @override
  String get communityRulesTitle => 'Community rules';

  @override
  String get communityRule1 => 'Sell only what is yours to sell.';

  @override
  String get communityRule2 =>
      'No weapons, drugs, alcohol, tobacco, medicines, fakes or anything illegal in Kazakhstan.';

  @override
  String get communityRule3 =>
      'Describe items honestly and use your own photos.';

  @override
  String get communityRule4 =>
      'Be respectful. No hate, harassment or adult content.';

  @override
  String get communityRule5 =>
      'Meet in public places on campus and check items before you pay.';

  @override
  String get communityRulesFooter =>
      'We remove listings that break these rules and may suspend accounts. Report a listing from its menu.';

  @override
  String get communityRulesAccept => 'Accept';

  @override
  String get mutoCommunityRules => 'Community rules';

  @override
  String get termsTitle => 'Terms of use';

  @override
  String get termsIntro =>
      'NUmer has zero tolerance for objectionable or abusive content.';

  @override
  String get termsRuleContent =>
      'Do not post anything offensive, hateful, harassing, sexual, violent or illegal.';

  @override
  String get termsRuleMarketplace =>
      'In Marketplace you can report a listing and block its seller.';

  @override
  String termsRuleGroups(String email) {
    return 'To complain about a group, email $email.';
  }

  @override
  String get termsRuleEnforcement =>
      'Content that breaks the rules is removed, and accounts can be suspended.';

  @override
  String get termsAgreement => 'By accepting, you agree to the terms of use.';

  @override
  String get termsReadFull => 'Full terms of use';

  @override
  String get termsAccept => 'Accept';

  @override
  String get termsAcceptFailed => 'Could not save your answer. Try again.';

  @override
  String get courseCredits => 'Credits';

  @override
  String get creditsFewer => 'Fewer credits';

  @override
  String get creditsMore => 'More credits';

  @override
  String get gradesSetCredits => 'Set credits';

  @override
  String get durationUnderMinute => '< 1 min';

  @override
  String courseColorName(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'red': 'Red',
      'orange': 'Orange',
      'yellow': 'Yellow',
      'green': 'Green',
      'blue': 'Blue',
      'indigo': 'Indigo',
      'violet': 'Violet',
      'lime': 'Lime',
      'teal': 'Teal',
      'cyan': 'Cyan',
      'brown': 'Brown',
      'magenta': 'Magenta',
      'pink': 'Pink',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String sessionSpan(String start, String end) {
    return '$start to $end';
  }
}
