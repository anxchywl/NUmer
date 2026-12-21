// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get settingsTitle => 'Settings';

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
  String get tabsTitle => 'Tabs';

  @override
  String get tabsHidden => 'Hidden';

  @override
  String get tabHide => 'Hide';

  @override
  String get tabShow => 'Show';

  @override
  String get avatarAnimations => 'Avatar animations';

  @override
  String get iconInAccent => 'Icon in the accent color';

  @override
  String get touchFeedbackTitle => 'Sounds and vibration';

  @override
  String get touchSounds => 'Sounds';

  @override
  String get touchVibration => 'Vibration';

  @override
  String get preview => 'Preview';

  @override
  String get customColor => 'Custom color';

  @override
  String get hue => 'Hue';

  @override
  String get saturation => 'Saturation';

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
  String get lettersOnly => 'Letters and spaces only';

  @override
  String get max16Symbols => 'Max 16 symbols';

  @override
  String get deletePreset => 'Delete preset';

  @override
  String get weekStartsOn => 'Week starts on';

  @override
  String get displayProgressBar => 'Progress bar';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsSessions => 'Study sessions';

  @override
  String get notificationsGroups => 'Nudges from groups';

  @override
  String get notificationsCampus => 'Campus reminders';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get exportToCalendar => 'Export to calendar';

  @override
  String get allCourses => 'All courses';

  @override
  String get courseFallback => 'Course';

  @override
  String get export => 'Export';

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
  String get fileSavedAt => 'The file is saved at:';

  @override
  String get unknownPath => 'Unknown path';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountFinalTitle => 'Final confirmation';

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
  String get studyNothingYet => 'Nothing yet';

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
  String get enterTimeFirst => 'Enter time first';

  @override
  String get nothingToSave => 'Nothing to save';

  @override
  String get maxTimeCapped => '3 h is the longest session';

  @override
  String get studiedLabel => 'Studied';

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
  String get createGroupFailed => 'Could not create the group. Try again.';

  @override
  String get joinGroup => 'Join group';

  @override
  String get groupName => 'Group name';

  @override
  String get groupNameRequired => 'Enter a name for your group';

  @override
  String get description => 'Description';

  @override
  String get privacy => 'Privacy';

  @override
  String get public => 'Public';

  @override
  String get private => 'Private';

  @override
  String get members => 'Members';

  @override
  String get leaveGroup => 'Leave group';

  @override
  String get deleteGroup => 'Delete group';

  @override
  String get groupSettings => 'Group settings';

  @override
  String groupRange(String start, String end) {
    return '$start to $end';
  }

  @override
  String groupPlace(int place) {
    return 'Place $place';
  }

  @override
  String get groupStudyingNow => 'studying now';

  @override
  String get groupCopyCode => 'Copy';

  @override
  String get groupCodeCopied => 'Copied';

  @override
  String get groupNudgeTooSoon =>
      'You already nudged this person. Try again later.';

  @override
  String get noGroupsYet => 'You\'re not in any groups yet';

  @override
  String get noSearchResults => 'No groups found';

  @override
  String get publicGroupsEmpty => 'No public groups yet';

  @override
  String get groupsLoadError => 'Could not load groups.';

  @override
  String get createOrJoinPrompt =>
      'Create a new group or join an existing one to collaborate with others';

  @override
  String get signInPrompt => 'Sign in to explore groups.';

  @override
  String get findPublicGroupHint => 'Find a group';

  @override
  String get joinedSuccessfully => 'You joined the group';

  @override
  String get joinLimitReached =>
      'You can join up to 10 groups a day. Try again tomorrow.';

  @override
  String get joinError => 'Could not join the group. Try again.';

  @override
  String membersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '$count member',
    );
    return '$_temp0';
  }

  @override
  String get unableToLoadGroup => 'Unable to load group data';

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
  String get saving => 'Saving...';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get membersTitle => 'Members';

  @override
  String get unableToLoadMembers => 'Unable to load member list';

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
  String get removeMemberAction => 'Remove';

  @override
  String get memberRemoved => 'Member removed';

  @override
  String get groupUpdated => 'Group updated';

  @override
  String get failedToUpdateGroup => 'Could not update the group. Try again.';

  @override
  String get failedToDeleteGroup => 'Could not delete the group. Try again.';

  @override
  String get failedToLeaveGroup => 'Could not leave the group. Try again.';

  @override
  String get failedToRemoveMember => 'Could not remove the member. Try again.';

  @override
  String get dailyGoal => 'Daily';

  @override
  String get errorLoadingLeaderboard => 'Could not load the leaderboard.';

  @override
  String get hideFromLeaderboard => 'Hide from leaderboards';

  @override
  String get noDataAvailable => 'No data available for this period';

  @override
  String get groupLeaderboard => 'Group leaderboard';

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
  String get groupAdminsEdit => 'Admins can edit the group';

  @override
  String get groupMembersInvite => 'Members can invite';

  @override
  String get groupNudges => 'Nudges';

  @override
  String get groupNudgesOff => 'Nudges are off in this group.';

  @override
  String get makeOwner => 'Make owner';

  @override
  String get makeOwnerTitle => 'Make owner?';

  @override
  String get makeOwnerMessage => 'You stay in the group as an admin.';

  @override
  String get ownerChanged => 'The group has a new owner';

  @override
  String get failedToMakeOwner => 'Could not change the owner. Try again.';

  @override
  String get leaveOwnGroupMessage =>
      'Another admin or member becomes the owner.';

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
  String timeAddedToCourse(String courseName) {
    return 'Time added to $courseName';
  }

  @override
  String get currentDay => 'Today';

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
  String get nameHint => 'Name';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get majorHint => 'Major';

  @override
  String get majorRequired => 'Major is required';

  @override
  String get contactHint => 'Phone or Telegram';

  @override
  String get personalGoalHint => 'Personal goal';

  @override
  String get photoLibraryUnavailable => 'Photo library unavailable';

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
  String get addCourseFirst => 'Add a course first';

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
  String get authNameStep => 'Your name';

  @override
  String get authEmailStep => 'Your email';

  @override
  String get authPasswordStep => 'A password';

  @override
  String get authNext => 'Next';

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
      'Display name can contain only letters, numbers, hyphens and apostrophes.';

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
  String get failedToPrepareData => 'Failed to prepare offline data.';

  @override
  String get skip => 'Skip';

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
  String get cannotNudgeSelf => 'You cannot nudge yourself.';

  @override
  String get userProhibitedNudge => 'This user has disabled nudges.';

  @override
  String get habitsNavLabel => 'Habits';

  @override
  String get habitsAddHabit => 'Add habit';

  @override
  String get habitRequirementMarkDone => 'Mark as done';

  @override
  String get habitFrequencyEveryDay => 'Every day';

  @override
  String get habitLogSetTotal => 'Set total';

  @override
  String get habitLogAddMore => 'Add more';

  @override
  String get habitUpdateProgress => 'Update progress';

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
  String get habitCreateTitle => 'Create new habit';

  @override
  String get habitTrackingTitle => 'How to track it';

  @override
  String get habitExplainHabit => 'Explain your habit';

  @override
  String get habitNameLabel => 'Habit name';

  @override
  String get habitCategoryLabel => 'Category';

  @override
  String get habitCategoryNew => 'New category';

  @override
  String get habitCategoryNameLabel => 'Category name';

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
  String get habitYesNo => 'Done or not';

  @override
  String get habitNumeric => 'Amount';

  @override
  String get habitTime => 'Time';

  @override
  String get habitComparatorAtLeast => 'At least';

  @override
  String get habitComparatorLessThan => 'At most';

  @override
  String get habitComparatorExactly => 'Exactly';

  @override
  String get habitValueLabel => 'How many';

  @override
  String get habitUnitLabel => 'Unit';

  @override
  String get habitUnitHint => 'Unit, such as pages';

  @override
  String get habitPerDay => 'per day';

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
  String get habitSchedulingTitle => 'Scheduling';

  @override
  String get habitStartDateLabel => 'Start date';

  @override
  String get habitEndDateLabel => 'End date';

  @override
  String get habitNoEndDate => 'No end date';

  @override
  String get habitCreateAction => 'Create habit';

  @override
  String get habitAddDateAction => 'Add date';

  @override
  String get habitFromTomorrow =>
      'Today is already logged, so this starts tomorrow';

  @override
  String get habitFrequencySectionTitle => 'Frequency';

  @override
  String get habitSelectDatePlaceholder => 'Select';

  @override
  String get habitEditTitle => 'Edit habit';

  @override
  String get habitConnectCourse => 'Connect course';

  @override
  String get habitArchivedLabel => 'Archived';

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
  String get habitsCalendarTitle => 'Calendar';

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
  String get shareFile => 'Share file';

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
  String get habitCategoryTaken => 'You already have this category';

  @override
  String get habitNothingDue => 'Nothing';

  @override
  String get habitReorder => 'Reorder habits';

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
  String get habitDeleteBody => 'Its history goes too.';

  @override
  String habitAddedFirstOn(String date) {
    return 'Added, first on $date';
  }

  @override
  String get habitAddedNoDays => 'Added, but no day is ahead of it';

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
  String get habitAWeek => 'a week';

  @override
  String get habitAMonth => 'a month';

  @override
  String get habitAYear => 'a year';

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
  String get authSignedOutElsewhere =>
      'You were signed out because your account is now used on another device.';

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
  String get studyNoSessions => 'No sessions yet';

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
  String get navCampus => 'Campus';

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get contactSupport => 'Contact support';

  @override
  String get appVersion => 'Version';

  @override
  String get clavisTabLabel => 'Piano';

  @override
  String get campusSoon => 'Coming soon';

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
  String get homeUpcomingCancelled => 'Cancelled';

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
  String get homeMarketCaughtUp => 'All caught up';

  @override
  String get homeWidgetMarketInfo => 'Swipe through what others sell.';

  @override
  String get homeMarketNew => 'New for you';

  @override
  String homeMarketPassed(int count) {
    return 'Not interested $count';
  }

  @override
  String homeMarketSaved(int count) {
    return 'Saved $count';
  }

  @override
  String get homeMarketSave => 'Save';

  @override
  String get homeMarketPass => 'Not interested';

  @override
  String get homeMarketFree => 'Free';

  @override
  String get homeMarketSwap => 'Swap';

  @override
  String get homeMarketOffline => 'No connection';

  @override
  String get homeExampleOffers => 'Desk lamp,Calculus,Bike lock,Desk chair';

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
  String get moduleClavisTitle => 'Piano room';

  @override
  String get moduleClavisSubtitle => 'Book the practice room';

  @override
  String get clavisOpeningBody => 'Booking for next week opens in 5 minutes.';

  @override
  String clavisReminderBodyTomorrow(String time) {
    return 'Your piano room booking is tomorrow at $time.';
  }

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
  String eventsReminderBody(String title, String time) {
    return '$title starts at $time.';
  }

  @override
  String eventsReminderBodyTomorrow(String title, String time) {
    return '$title starts tomorrow at $time.';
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
      'We remove listings that break these rules and may suspend accounts. Tap the seller to report a listing.';

  @override
  String get communityRulesAccept => 'Accept';

  @override
  String get mutoAddContacts => 'Add contacts';

  @override
  String get mutoContactCalls => 'Calls';

  @override
  String get mutoContactEmail => 'Email';

  @override
  String get mutoBlockedSellers => 'Blocked sellers';

  @override
  String get mutoContactsLoadFailed => 'Could not load your contacts.';

  @override
  String get mutoContactsSaveFailed => 'Could not save. Try again.';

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
  String get termsAgreement =>
      'By accepting, you agree to the terms of use and the privacy policy.';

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

  @override
  String get inviteFriends => 'Invite friends';

  @override
  String get inviteShare => 'Share link';

  @override
  String get inviteWorksFor => 'Link works for';

  @override
  String inviteDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
  }

  @override
  String get inviteAlways => 'Always';

  @override
  String inviteUntil(String time) {
    return 'Until $time';
  }

  @override
  String get inviteNoEnd => 'Until you replace it';

  @override
  String get inviteReplace => 'Replace link';

  @override
  String get inviteReplaceTitle => 'Replace link?';

  @override
  String get inviteReplaceBody =>
      'The old link and code stop working. Members stay.';

  @override
  String get inviteReplaceVerb => 'Replace';

  @override
  String get inviteLoadFailed => 'Could not load the link.';

  @override
  String get inviteChangeFailed => 'Could not change the link. Try again.';

  @override
  String get inviteGone => 'This link no longer works';

  @override
  String get inviteGoneNote => 'Ask your friend for a new one.';

  @override
  String get inviteTooMany => 'Too many attempts today';

  @override
  String get inviteTooManyNote => 'Open the link again tomorrow.';

  @override
  String get inviteOpenFailed => 'Could not open the invite';

  @override
  String get inviteOpenFailedNote => 'Check your connection and try again.';

  @override
  String get inviteOpenGroup => 'Open group';

  @override
  String get inviteAlreadyIn => 'You are already in this group';

  @override
  String get inviteShows =>
      'Members will see your profile, courses and study time.';

  @override
  String get inviteSignIn => 'Sign in to open your invite';

  @override
  String get publicGroup => 'Public group';

  @override
  String get privateGroup => 'Private group';

  @override
  String get removeMemberInvite => 'The invite link will be replaced.';

  @override
  String get leavePublicGroupMessage => 'You can join again at any time.';

  @override
  String get leavePrivateGroupMessage =>
      'You will need an invite to come back.';

  @override
  String get groupDeleted => 'Group deleted';

  @override
  String get courseCompleted => 'Completed';

  @override
  String courseCompletedWith(String percent) {
    return 'Completed, $percent%';
  }

  @override
  String get courseInProgress => 'In progress';

  @override
  String get courseNoGrade => 'No grade';

  @override
  String get courseGrade => 'Grade';

  @override
  String get courseChangeGrade => 'Change';

  @override
  String get courseRemoveGrade => 'Remove grade';

  @override
  String get courseCreditsFirst => 'Add credits first';

  @override
  String get gradesSaveFailed => 'Could not save the grade.';

  @override
  String get gradesStillSyncing => 'Still syncing, try again in a moment.';

  @override
  String get addTimeDate => 'Date';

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
  String get addTimeFailed => 'Could not save the time.';

  @override
  String get semesterAdd => 'Add semester';

  @override
  String get semesterRemove => 'Remove semester';

  @override
  String semesterRemoveBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Its $count courses go with it, with grades and study time.',
      one: 'Its course goes with it, with grades and study time.',
      zero: 'It has no courses.',
    );
    return '$_temp0';
  }

  @override
  String get seasonSpring => 'Spring';

  @override
  String get seasonSummer => 'Summer';

  @override
  String get seasonFall => 'Fall';

  @override
  String get courseFinalGrade => 'Final grade';

  @override
  String get syllabusTitle => 'Syllabus';

  @override
  String get syllabusChoose => 'Choose syllabus';

  @override
  String get syllabusNotice =>
      'An AI model outside NUmer reads the text of the file. PDF or Word, up to 4 MB.';

  @override
  String get syllabusFile => 'Choose file';

  @override
  String get syllabusOtherFile => 'Another file';

  @override
  String get syllabusWrongType => 'Only PDF and Word files';

  @override
  String get syllabusTooLarge => 'The file is larger than 4 MB';

  @override
  String get syllabusLocked => 'The file has a password';

  @override
  String get syllabusNoText => 'No readable text in this file';

  @override
  String get syllabusNothingFound => 'No assignments found';

  @override
  String get syllabusLimit => 'Too many files, try again later';

  @override
  String get syllabusDailyLimit => 'Daily limit reached, try again tomorrow';

  @override
  String get syllabusCampusOnly => 'Only for university accounts';

  @override
  String get syllabusUnavailable => 'Not available right now';

  @override
  String get syllabusOffline => 'No connection';

  @override
  String get workTitle => 'Assignments';

  @override
  String get workItem => 'Assignment';

  @override
  String get workAdd => 'Add assignment';

  @override
  String get workByHand => 'By hand';

  @override
  String get workName => 'Name';

  @override
  String get workWeight => 'Weight, %';

  @override
  String get workScore => 'Score';

  @override
  String get workMaximum => 'Out of';

  @override
  String get workSaveFailed => 'Could not save the assignments.';

  @override
  String workPercent(String weight) {
    return '$weight%';
  }

  @override
  String workFree(String weight) {
    return '$weight% left';
  }

  @override
  String workTotal(String weight) {
    return '$weight% in total';
  }

  @override
  String workMarked(String percent, String weight) {
    return '$percent%, $weight% marked';
  }

  @override
  String get settingsAllOn => 'All on';

  @override
  String get signOutTitle => 'Sign out?';

  @override
  String get signOutBody => 'Your data stays in your account.';

  @override
  String get deleteAccountTitle => 'Delete account?';

  @override
  String get deleteAccountBody =>
      'Your sessions, courses, grades, habits, listings and bookings are deleted for good. A group you own goes to another admin or member.';

  @override
  String get deleteAccountHold => 'Hold to delete';

  @override
  String get deleteAccountContinue => 'Continue';

  @override
  String get deleteAccountPassword => 'Enter your password';

  @override
  String settingsCountOn(int count) {
    return '$count on';
  }

  @override
  String get join => 'Join';

  @override
  String get findGroupHint => 'Group name or invite link';

  @override
  String habitDaysDone(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done of $total days',
      one: '$done of $total day',
    );
    return '$_temp0';
  }

  @override
  String get generateAvatar => 'Generate';

  @override
  String get moduleRoomsTitle => 'Classrooms';

  @override
  String get moduleRoomsSubtitle => 'Where there are no classes now';

  @override
  String get roomsNow => 'No classes now';

  @override
  String roomsQuietUntil(String time) {
    return 'No classes until $time';
  }

  @override
  String get roomsQuietLater => 'No more classes';

  @override
  String roomsBusyUntil(String time) {
    return 'Class until $time';
  }

  @override
  String roomsSpan(String from, String to) {
    return '$from to $to';
  }

  @override
  String roomsSeats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seats',
      one: '$count seat',
    );
    return '$_temp0';
  }

  @override
  String roomsBlock(String name) {
    return 'Block $name';
  }

  @override
  String get roomsHalls => 'Halls';

  @override
  String get roomsLibrary => 'Library';

  @override
  String get roomsLibraryOne => 'For one person';

  @override
  String get roomsLibraryGroup => 'For a group';

  @override
  String get roomsLibraryOnePlace => 'Block 5E, floor 4';

  @override
  String get roomsLibraryGroupPlace => 'Block 5E, up to 6 people';

  @override
  String get roomsLibraryNote =>
      'The library site shows free times and books at once.';

  @override
  String roomsSource(String date) {
    return 'From the timetable of $date. A room may be booked.';
  }

  @override
  String roomsSourceOld(String date) {
    return 'The timetable is from $date and may have changed. A room may be booked.';
  }

  @override
  String roomsNoClassesUntil(String date) {
    return 'No classes until $date';
  }

  @override
  String get roomsExams =>
      'Exams are on, so the timetable does not show which rooms are taken';

  @override
  String get roomsShowDay => 'Whole day';

  @override
  String get roomsShowNow => 'Now';

  @override
  String get roomsDayBefore => 'Day before';

  @override
  String get roomsDayAfter => 'Next day';

  @override
  String get roomsLegend => 'Filled time has no classes.';

  @override
  String get roomsQuiet => 'No classes';

  @override
  String get roomsNoTimeLeft => 'No time without classes left';

  @override
  String get roomsNotOnPortal =>
      'Students cannot book this room on the portal.';

  @override
  String get roomsOpenPortal => 'Open portal';

  @override
  String get roomsOpenFailed => 'Could not open the site. Try again.';

  @override
  String get roomsNotBookable => 'not for booking';

  @override
  String get roomsPortalOnly => 'Only the portal shows when these are free';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get timerDoneTitle => 'Timer finished';

  @override
  String timerDoneBody(String course) {
    return 'Time for $course is saved';
  }

  @override
  String get stopwatchDoneTitle => 'Stopwatch stopped';

  @override
  String stopwatchDoneBody(String course) {
    return '$course reached the 3 hour limit';
  }

  @override
  String get goalDayReached => 'Daily goal reached';

  @override
  String get goalWeekReached => 'Weekly goal reached';

  @override
  String get timerRunning => 'Timer running';

  @override
  String get sessionRunning => 'Session running';

  @override
  String get sessionPaused => 'Paused';

  @override
  String get pomodoroBreakNow => 'Time for a break';

  @override
  String get pomodoroLongBreakNow => 'Time for a long break';

  @override
  String get pomodoroWorkNow => 'Break is over';

  @override
  String get pomodoroDone => 'Pomodoro finished';

  @override
  String get languageSystem => 'System';

  @override
  String get notificationsBlocked => 'Off in the phone\'s settings';

  @override
  String get moduleScheduleTitle => 'Schedule';

  @override
  String get moduleScheduleSubtitle => 'Your classes by day and week';

  @override
  String get scheduleNoClasses => 'No classes';

  @override
  String get scheduleExams => 'Exams';

  @override
  String get scheduleNoTerm => 'No timetable yet';

  @override
  String get scheduleChooseTerm => 'Choose a semester';

  @override
  String get scheduleLoadError => 'Could not load the timetable';

  @override
  String get scheduleAddPlan => 'New schedule';

  @override
  String scheduleDeletePlan(String name) {
    return 'Delete $name?';
  }

  @override
  String scheduleLost(String codes) {
    return 'Missing from the timetable: $codes';
  }

  @override
  String scheduleChooseAgain(String codes) {
    return 'Choose again: $codes';
  }

  @override
  String scheduleChanged(String codes) {
    return 'Changed: $codes';
  }

  @override
  String get scheduleChanges => 'Changes';

  @override
  String scheduleBefore(String hours) {
    return 'Before: $hours';
  }

  @override
  String get scheduleNoTime => 'No fixed time';

  @override
  String get scheduleOnline => 'Online';

  @override
  String get classLecture => 'Lecture';

  @override
  String get classLab => 'Lab';

  @override
  String get classSeminar => 'Seminar';

  @override
  String get classRecitation => 'Recitation';

  @override
  String get classInternship => 'Internship';

  @override
  String get classIndependent => 'Independent study';

  @override
  String get classTutorial => 'Tutorial';

  @override
  String get classWorkshop => 'Workshop';

  @override
  String get classThesis => 'Thesis';

  @override
  String classSeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seats left',
      one: '$count seat left',
    );
    return '$_temp0';
  }

  @override
  String get classFull => 'Full';

  @override
  String get classChange => 'Change the time';

  @override
  String get courseSearch => 'Course or teacher';

  @override
  String get courseSearchNothing => 'Nothing found';

  @override
  String get courseRemove => 'Remove the course';

  @override
  String get courseRequirementsUnknown => 'Course requirements are unknown';

  @override
  String get courseBefore => 'Before it';

  @override
  String get courseTogether => 'Together with it';

  @override
  String get courseAnyOf => 'One of these';

  @override
  String courseGradeFrom(String grade) {
    return '$grade or higher';
  }

  @override
  String get courseInstead => 'Not after';

  @override
  String get coursePriorities => 'Who registers first';

  @override
  String get courseGone => 'Not in the timetable any more';

  @override
  String scheduleOld(String date) {
    return 'The timetable is from $date, times and seats may have changed';
  }

  @override
  String get courseList => 'Courses';

  @override
  String get buildTitle => 'Build';

  @override
  String get buildFewerDays => 'Fewer days';

  @override
  String get buildLaterStart => 'Later start';

  @override
  String get buildFewerGaps => 'Fewer gaps';

  @override
  String buildWeekOf(int at, int count) {
    return '$at of $count';
  }

  @override
  String get buildWeekBefore => 'Week before';

  @override
  String get buildWeekAfter => 'Next week';

  @override
  String get buildNoWeek => 'No week fits';

  @override
  String buildNoWeekWith(String codes) {
    return 'No week fits with $codes';
  }

  @override
  String buildFull(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count full classes',
      one: '$count full class',
    );
    return '$_temp0';
  }

  @override
  String get buildSectionBefore => 'Section before';

  @override
  String get buildSectionAfter => 'Next section';

  @override
  String buildMoveHere(String time) {
    return 'Move to $time';
  }

  @override
  String get tourRingsTitle => 'Your whole day';

  @override
  String get tourRingsBody => 'Habits, study time and plans, one look';

  @override
  String get tourHabitsTitle => 'Keep it going';

  @override
  String get tourHabitsBody => 'Tap the ring when it’s done';

  @override
  String get tourStudyTitle => 'GPA counts itself';

  @override
  String get tourStudyBody => 'Run the timer, drop in your grades';

  @override
  String get tourGroupsTitle => 'Outstudy your friends';

  @override
  String get tourGroupsBody => 'Every hour you study moves you up';

  @override
  String get tourCampusTitle => 'Campus in pocket';

  @override
  String get tourCampusBody => 'Events, market, piano and your classes';

  @override
  String get tourPianoTitle => 'Grab the piano';

  @override
  String get tourPianoBody => 'Pick a free hour and it\'s yours';

  @override
  String get tourRead => 'Read 20 pages';

  @override
  String get tourWater => 'Drink water';

  @override
  String get tourRun => 'Run';

  @override
  String get tourConcert => 'Acoustic evening';

  @override
  String get tourSquad => 'Study squad';

  @override
  String get tourDaniyar => 'Daniyar';

  @override
  String get tourMadi => 'Madi';

  @override
  String get tourStudent => 'Aruzhan';

  @override
  String get tourAmina => 'Amina';

  @override
  String get tourWeekTitle => 'Plans and study time';

  @override
  String get tourWeekBody =>
      'See what’s next and how much you studied this week';

  @override
  String get tourStreakTitle => 'Your streak';

  @override
  String get tourStreakBody => 'Come every day and it grows';

  @override
  String get tourHabitDone => 'One habit done for today';

  @override
  String get tourStudyWithoutGpa => 'Keep your courses and study time together';

  @override
  String get tourEventsTitle => 'Find an event';

  @override
  String get tourEventsBody => 'Pick a day and open what interests you';

  @override
  String get tourMarketTitle => 'Buy and sell on campus';

  @override
  String get tourMarketBody => 'Tap the heart to save a listing';

  @override
  String get tourRoomsTitle => 'Find a free classroom';

  @override
  String get tourRoomsBody => 'See which rooms are free now or later';

  @override
  String get tourScheduleTitle => 'Build your week';

  @override
  String get tourScheduleBody =>
      'Move a class, turn the weeks, keep as many schedules as you like';

  @override
  String get tourSettingsTitle => 'Make it yours';

  @override
  String get tourSettingsBody => 'Open your avatar to change the app’s colours';

  @override
  String get tourGames => 'Board game night';

  @override
  String get tourWinterRun => 'Winter run';

  @override
  String get tourAtrium => 'Main atrium';

  @override
  String get tourLounge => 'Student lounge';

  @override
  String get tourCenter => 'Sports centre';

  @override
  String get tourLamp => 'Desk lamp';

  @override
  String get tourBike => 'City bike';

  @override
  String get tourBook => 'Calculus textbook';

  @override
  String get tourKettle => 'Electric kettle';

  @override
  String get tourHeadphones => 'Headphones';

  @override
  String get tourFinish => 'Finish';

  @override
  String get tourNext => 'Next';

  @override
  String get tourPrevious => 'Back';

  @override
  String get tourOriginalAccent => 'Original accent';

  @override
  String tourStep(int step, int total) {
    return 'Step $step of $total';
  }
}
