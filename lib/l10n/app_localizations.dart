import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_kk.dart';
import 'app_localizations_ru.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('en'),
    Locale('kk'),
    Locale('ru'),
  ];

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @russian.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get russian;

  /// No description provided for @kazakh.
  ///
  /// In en, this message translates to:
  /// **'Kazakh'**
  String get kazakh;

  /// No description provided for @accentColor.
  ///
  /// In en, this message translates to:
  /// **'Accent color'**
  String get accentColor;

  /// No description provided for @tabsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tabs'**
  String get tabsTitle;

  /// No description provided for @tabsHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get tabsHidden;

  /// No description provided for @tabHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get tabHide;

  /// No description provided for @tabShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get tabShow;

  /// No description provided for @avatarAnimations.
  ///
  /// In en, this message translates to:
  /// **'Avatar animations'**
  String get avatarAnimations;

  /// No description provided for @iconInAccent.
  ///
  /// In en, this message translates to:
  /// **'Icon in the accent color'**
  String get iconInAccent;

  /// No description provided for @touchFeedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Sounds and vibration'**
  String get touchFeedbackTitle;

  /// No description provided for @touchSounds.
  ///
  /// In en, this message translates to:
  /// **'Sounds'**
  String get touchSounds;

  /// No description provided for @touchVibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get touchVibration;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @customColor.
  ///
  /// In en, this message translates to:
  /// **'Custom color'**
  String get customColor;

  /// No description provided for @hue.
  ///
  /// In en, this message translates to:
  /// **'Hue'**
  String get hue;

  /// No description provided for @saturation.
  ///
  /// In en, this message translates to:
  /// **'Saturation'**
  String get saturation;

  /// No description provided for @presets.
  ///
  /// In en, this message translates to:
  /// **'Presets'**
  String get presets;

  /// No description provided for @defaultPreset.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultPreset;

  /// No description provided for @rosePreset.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get rosePreset;

  /// No description provided for @emeraldPreset.
  ///
  /// In en, this message translates to:
  /// **'Emerald'**
  String get emeraldPreset;

  /// No description provided for @indigoPreset.
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get indigoPreset;

  /// No description provided for @coralPreset.
  ///
  /// In en, this message translates to:
  /// **'Coral'**
  String get coralPreset;

  /// No description provided for @tealPreset.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get tealPreset;

  /// No description provided for @lettersOnly.
  ///
  /// In en, this message translates to:
  /// **'Letters and spaces only'**
  String get lettersOnly;

  /// No description provided for @max16Symbols.
  ///
  /// In en, this message translates to:
  /// **'Max 16 symbols'**
  String get max16Symbols;

  /// No description provided for @deletePreset.
  ///
  /// In en, this message translates to:
  /// **'Delete preset'**
  String get deletePreset;

  /// No description provided for @weekStartsOn.
  ///
  /// In en, this message translates to:
  /// **'Week starts on'**
  String get weekStartsOn;

  /// No description provided for @displayProgressBar.
  ///
  /// In en, this message translates to:
  /// **'Progress bar'**
  String get displayProgressBar;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsSessions.
  ///
  /// In en, this message translates to:
  /// **'Study sessions'**
  String get notificationsSessions;

  /// No description provided for @notificationsGroups.
  ///
  /// In en, this message translates to:
  /// **'Nudges from groups'**
  String get notificationsGroups;

  /// No description provided for @notificationsCampus.
  ///
  /// In en, this message translates to:
  /// **'Campus reminders'**
  String get notificationsCampus;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @exportToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Export to calendar'**
  String get exportToCalendar;

  /// No description provided for @allCourses.
  ///
  /// In en, this message translates to:
  /// **'All courses'**
  String get allCourses;

  /// No description provided for @courseFallback.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get courseFallback;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @exportFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String exportFailedMessage(String error);

  /// No description provided for @sessionsFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No sessions found} one{1 session found} other{{count} sessions found}}'**
  String sessionsFound(int count);

  /// No description provided for @fileSavedAt.
  ///
  /// In en, this message translates to:
  /// **'The file is saved at:'**
  String get fileSavedAt;

  /// No description provided for @unknownPath.
  ///
  /// In en, this message translates to:
  /// **'Unknown path'**
  String get unknownPath;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountFinalTitle.
  ///
  /// In en, this message translates to:
  /// **'Final confirmation'**
  String get deleteAccountFinalTitle;

  /// No description provided for @deleteAccountPhrase.
  ///
  /// In en, this message translates to:
  /// **'I really want to delete my account'**
  String get deleteAccountPhrase;

  /// No description provided for @deleteAccountPhraseHint.
  ///
  /// In en, this message translates to:
  /// **'Type the phrase above'**
  String get deleteAccountPhraseHint;

  /// No description provided for @deleteAccountPhraseMismatch.
  ///
  /// In en, this message translates to:
  /// **'Phrase does not match'**
  String get deleteAccountPhraseMismatch;

  /// No description provided for @deleteAccountForever.
  ///
  /// In en, this message translates to:
  /// **'Delete forever'**
  String get deleteAccountForever;

  /// No description provided for @deletingAccount.
  ///
  /// In en, this message translates to:
  /// **'Deleting account...'**
  String get deletingAccount;

  /// No description provided for @deleteAccountWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong password. Try again.'**
  String get deleteAccountWrongPassword;

  /// No description provided for @deleteAccountNetworkError.
  ///
  /// In en, this message translates to:
  /// **'No connection. Try again.'**
  String get deleteAccountNetworkError;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the account. Try again.'**
  String get deleteAccountFailed;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get accountDeleted;

  /// No description provided for @pleaseSignInToViewAccount.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to view your account.'**
  String get pleaseSignInToViewAccount;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @groups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get groups;

  /// No description provided for @addCourse.
  ///
  /// In en, this message translates to:
  /// **'Add course'**
  String get addCourse;

  /// No description provided for @addTime.
  ///
  /// In en, this message translates to:
  /// **'Add time'**
  String get addTime;

  /// No description provided for @courseName.
  ///
  /// In en, this message translates to:
  /// **'Course name'**
  String get courseName;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @timeSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Time for \"{courseName}\" saved'**
  String timeSavedMessage(String courseName);

  /// No description provided for @aiAnalysisComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Course analysis is coming soon.'**
  String get aiAnalysisComingSoon;

  /// No description provided for @courseAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Course analysis'**
  String get courseAnalysis;

  /// No description provided for @sixMonths.
  ///
  /// In en, this message translates to:
  /// **'6 months'**
  String get sixMonths;

  /// No description provided for @analysisUpdatesEveryPeriod.
  ///
  /// In en, this message translates to:
  /// **'Your analysis updates every new period.'**
  String get analysisUpdatesEveryPeriod;

  /// No description provided for @analysisAlreadyGenerated.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already generated an analysis for this period.'**
  String get analysisAlreadyGenerated;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly;

  /// No description provided for @studyNothingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet'**
  String get studyNothingYet;

  /// No description provided for @chooseACourse.
  ///
  /// In en, this message translates to:
  /// **'Choose a course'**
  String get chooseACourse;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @anotherSessionRunning.
  ///
  /// In en, this message translates to:
  /// **'A {sessionType} is already running'**
  String anotherSessionRunning(String sessionType);

  /// No description provided for @anotherSessionRunningOn.
  ///
  /// In en, this message translates to:
  /// **'A {sessionType} is already running for {courseName}'**
  String anotherSessionRunningOn(String sessionType, String courseName);

  /// No description provided for @alreadyStudiedThisPeriod.
  ///
  /// In en, this message translates to:
  /// **'You already studied during this time period.'**
  String get alreadyStudiedThisPeriod;

  /// No description provided for @enterTimeFirst.
  ///
  /// In en, this message translates to:
  /// **'Enter time first'**
  String get enterTimeFirst;

  /// No description provided for @nothingToSave.
  ///
  /// In en, this message translates to:
  /// **'Nothing to save'**
  String get nothingToSave;

  /// No description provided for @maxTimeCapped.
  ///
  /// In en, this message translates to:
  /// **'3 h is the longest session'**
  String get maxTimeCapped;

  /// No description provided for @studiedLabel.
  ///
  /// In en, this message translates to:
  /// **'Studied'**
  String get studiedLabel;

  /// No description provided for @timer.
  ///
  /// In en, this message translates to:
  /// **'timer'**
  String get timer;

  /// No description provided for @stopwatch.
  ///
  /// In en, this message translates to:
  /// **'stopwatch'**
  String get stopwatch;

  /// No description provided for @pomodoro.
  ///
  /// In en, this message translates to:
  /// **'pomodoro'**
  String get pomodoro;

  /// No description provided for @session.
  ///
  /// In en, this message translates to:
  /// **'session'**
  String get session;

  /// No description provided for @editCourse.
  ///
  /// In en, this message translates to:
  /// **'Edit course'**
  String get editCourse;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @upcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcomingTitle;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @timerTab.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get timerTab;

  /// No description provided for @stopwatchTab.
  ///
  /// In en, this message translates to:
  /// **'Stopwatch'**
  String get stopwatchTab;

  /// No description provided for @pomodoroTab.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro'**
  String get pomodoroTab;

  /// No description provided for @sessionHours.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get sessionHours;

  /// No description provided for @sessionMinutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get sessionMinutes;

  /// No description provided for @sessionSeconds.
  ///
  /// In en, this message translates to:
  /// **'seconds'**
  String get sessionSeconds;

  /// No description provided for @sessionLeftOf.
  ///
  /// In en, this message translates to:
  /// **'left of {duration}'**
  String sessionLeftOf(String duration);

  /// No description provided for @sessionSpent.
  ///
  /// In en, this message translates to:
  /// **'{spent} of {total}'**
  String sessionSpent(String spent, String total);

  /// No description provided for @sessionClock.
  ///
  /// In en, this message translates to:
  /// **'{name} {clock}'**
  String sessionClock(String name, String clock);

  /// No description provided for @sessionClockLeft.
  ///
  /// In en, this message translates to:
  /// **'{name} {clock} left'**
  String sessionClockLeft(String name, String clock);

  /// No description provided for @pomodoroReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get pomodoroReset;

  /// No description provided for @pomodoroResetDone.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro reset'**
  String get pomodoroResetDone;

  /// No description provided for @unknownCourse.
  ///
  /// In en, this message translates to:
  /// **'Unknown course'**
  String get unknownCourse;

  /// No description provided for @maxTime.
  ///
  /// In en, this message translates to:
  /// **'Up to 3 h'**
  String get maxTime;

  /// No description provided for @completedPomodoros.
  ///
  /// In en, this message translates to:
  /// **'{completed} of 4 rounds done'**
  String completedPomodoros(int completed);

  /// No description provided for @work.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get work;

  /// No description provided for @shortBreak.
  ///
  /// In en, this message translates to:
  /// **'Short break'**
  String get shortBreak;

  /// No description provided for @longBreak.
  ///
  /// In en, this message translates to:
  /// **'Long break'**
  String get longBreak;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'paused'**
  String get paused;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @skipBreak.
  ///
  /// In en, this message translates to:
  /// **'Skip break'**
  String get skipBreak;

  /// No description provided for @exitAnyway.
  ///
  /// In en, this message translates to:
  /// **'Exit anyway'**
  String get exitAnyway;

  /// No description provided for @tip.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get tip;

  /// No description provided for @nextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get nextDay;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get week;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @previousWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get previousWeek;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @previousYear.
  ///
  /// In en, this message translates to:
  /// **'Previous year'**
  String get previousYear;

  /// No description provided for @nextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nextWeek;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @nextYear.
  ///
  /// In en, this message translates to:
  /// **'Next year'**
  String get nextYear;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get hours;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get minutes;

  /// No description provided for @totalThisPeriod.
  ///
  /// In en, this message translates to:
  /// **'Total this {period}'**
  String totalThisPeriod(String period);

  /// No description provided for @targetPerDay.
  ///
  /// In en, this message translates to:
  /// **'A day'**
  String get targetPerDay;

  /// No description provided for @semester.
  ///
  /// In en, this message translates to:
  /// **'Semester, {weeks} weeks'**
  String semester(int weeks);

  /// No description provided for @createGroup.
  ///
  /// In en, this message translates to:
  /// **'Create group'**
  String get createGroup;

  /// No description provided for @createGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a group'**
  String get createGroupTitle;

  /// No description provided for @createGroupFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the group. Try again.'**
  String get createGroupFailed;

  /// No description provided for @joinGroup.
  ///
  /// In en, this message translates to:
  /// **'Join group'**
  String get joinGroup;

  /// No description provided for @groupName.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get groupName;

  /// No description provided for @groupNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name for your group'**
  String get groupNameRequired;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @public.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get public;

  /// No description provided for @private.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get private;

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members;

  /// No description provided for @leaveGroup.
  ///
  /// In en, this message translates to:
  /// **'Leave group'**
  String get leaveGroup;

  /// No description provided for @deleteGroup.
  ///
  /// In en, this message translates to:
  /// **'Delete group'**
  String get deleteGroup;

  /// No description provided for @groupSettings.
  ///
  /// In en, this message translates to:
  /// **'Group settings'**
  String get groupSettings;

  /// No description provided for @groupRange.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String groupRange(String start, String end);

  /// No description provided for @groupPlace.
  ///
  /// In en, this message translates to:
  /// **'Place {place}'**
  String groupPlace(int place);

  /// No description provided for @groupStudyingNow.
  ///
  /// In en, this message translates to:
  /// **'studying now'**
  String get groupStudyingNow;

  /// No description provided for @groupCopyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get groupCopyCode;

  /// No description provided for @groupCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get groupCodeCopied;

  /// No description provided for @groupNudgeTooSoon.
  ///
  /// In en, this message translates to:
  /// **'You already nudged this person. Try again later.'**
  String get groupNudgeTooSoon;

  /// No description provided for @noGroupsYet.
  ///
  /// In en, this message translates to:
  /// **'You\'re not in any groups yet'**
  String get noGroupsYet;

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No groups found'**
  String get noSearchResults;

  /// No description provided for @publicGroupsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No public groups yet'**
  String get publicGroupsEmpty;

  /// No description provided for @groupsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load groups.'**
  String get groupsLoadError;

  /// No description provided for @createOrJoinPrompt.
  ///
  /// In en, this message translates to:
  /// **'Create a new group or join an existing one to collaborate with others'**
  String get createOrJoinPrompt;

  /// No description provided for @signInPrompt.
  ///
  /// In en, this message translates to:
  /// **'Sign in to explore groups.'**
  String get signInPrompt;

  /// No description provided for @findPublicGroupHint.
  ///
  /// In en, this message translates to:
  /// **'Find a group'**
  String get findPublicGroupHint;

  /// No description provided for @joinedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'You joined the group'**
  String get joinedSuccessfully;

  /// No description provided for @joinLimitReached.
  ///
  /// In en, this message translates to:
  /// **'You can join up to 10 groups a day. Try again tomorrow.'**
  String get joinLimitReached;

  /// No description provided for @joinError.
  ///
  /// In en, this message translates to:
  /// **'Could not join the group. Try again.'**
  String get joinError;

  /// No description provided for @membersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} member} other{{count} members}}'**
  String membersCount(int count);

  /// No description provided for @unableToLoadGroup.
  ///
  /// In en, this message translates to:
  /// **'Unable to load group data'**
  String get unableToLoadGroup;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @groupNotFound.
  ///
  /// In en, this message translates to:
  /// **'Group not found or was deleted.'**
  String get groupNotFound;

  /// No description provided for @signInToManage.
  ///
  /// In en, this message translates to:
  /// **'You need to be signed in to manage this group.'**
  String get signInToManage;

  /// No description provided for @noLongerMember.
  ///
  /// In en, this message translates to:
  /// **'You are no longer a member of this group.'**
  String get noLongerMember;

  /// No description provided for @groupNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter group name'**
  String get groupNameHint;

  /// No description provided for @visibility.
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get visibility;

  /// No description provided for @descriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Describe your group in a few words'**
  String get descriptionHint;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @membersTitle.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get membersTitle;

  /// No description provided for @unableToLoadMembers.
  ///
  /// In en, this message translates to:
  /// **'Unable to load member list'**
  String get unableToLoadMembers;

  /// No description provided for @noMembersYetLabel.
  ///
  /// In en, this message translates to:
  /// **'No members yet.'**
  String get noMembersYetLabel;

  /// No description provided for @youAdmin.
  ///
  /// In en, this message translates to:
  /// **'You (admin)'**
  String get youAdmin;

  /// No description provided for @youMember.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get youMember;

  /// No description provided for @youOwner.
  ///
  /// In en, this message translates to:
  /// **'You (owner)'**
  String get youOwner;

  /// No description provided for @removeMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove member?'**
  String get removeMemberTitle;

  /// No description provided for @removeMemberMessage.
  ///
  /// In en, this message translates to:
  /// **'Remove this member from the group? They will lose access immediately.'**
  String get removeMemberMessage;

  /// No description provided for @removeMemberAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeMemberAction;

  /// No description provided for @memberRemoved.
  ///
  /// In en, this message translates to:
  /// **'Member removed'**
  String get memberRemoved;

  /// No description provided for @groupUpdated.
  ///
  /// In en, this message translates to:
  /// **'Group updated'**
  String get groupUpdated;

  /// No description provided for @failedToUpdateGroup.
  ///
  /// In en, this message translates to:
  /// **'Could not update the group. Try again.'**
  String get failedToUpdateGroup;

  /// No description provided for @failedToDeleteGroup.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the group. Try again.'**
  String get failedToDeleteGroup;

  /// No description provided for @failedToLeaveGroup.
  ///
  /// In en, this message translates to:
  /// **'Could not leave the group. Try again.'**
  String get failedToLeaveGroup;

  /// No description provided for @failedToRemoveMember.
  ///
  /// In en, this message translates to:
  /// **'Could not remove the member. Try again.'**
  String get failedToRemoveMember;

  /// No description provided for @dailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get dailyGoal;

  /// No description provided for @errorLoadingLeaderboard.
  ///
  /// In en, this message translates to:
  /// **'Could not load the leaderboard.'**
  String get errorLoadingLeaderboard;

  /// No description provided for @hideFromLeaderboard.
  ///
  /// In en, this message translates to:
  /// **'Hide from leaderboards'**
  String get hideFromLeaderboard;

  /// No description provided for @noDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No data available for this period'**
  String get noDataAvailable;

  /// No description provided for @groupLeaderboard.
  ///
  /// In en, this message translates to:
  /// **'Group leaderboard'**
  String get groupLeaderboard;

  /// No description provided for @sunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sunday;

  /// No description provided for @monday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get friday;

  /// No description provided for @saturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get saturday;

  /// No description provided for @may.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get may;

  /// No description provided for @june.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get june;

  /// No description provided for @august.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get august;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @groupSummary.
  ///
  /// In en, this message translates to:
  /// **'Group summary'**
  String get groupSummary;

  /// No description provided for @average.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get average;

  /// No description provided for @leader.
  ///
  /// In en, this message translates to:
  /// **'Leader'**
  String get leader;

  /// No description provided for @lowest.
  ///
  /// In en, this message translates to:
  /// **'Lowest'**
  String get lowest;

  /// No description provided for @vsAverage.
  ///
  /// In en, this message translates to:
  /// **'vs. average'**
  String get vsAverage;

  /// No description provided for @studyTimeComparison.
  ///
  /// In en, this message translates to:
  /// **'Study time comparison'**
  String get studyTimeComparison;

  /// No description provided for @performanceVsGroup.
  ///
  /// In en, this message translates to:
  /// **'Performance vs. group'**
  String get performanceVsGroup;

  /// No description provided for @ofAverage.
  ///
  /// In en, this message translates to:
  /// **'of average'**
  String get ofAverage;

  /// No description provided for @studyTimeByDay.
  ///
  /// In en, this message translates to:
  /// **'Study time by day'**
  String get studyTimeByDay;

  /// No description provided for @bestDay.
  ///
  /// In en, this message translates to:
  /// **'Best day'**
  String get bestDay;

  /// No description provided for @avgDay.
  ///
  /// In en, this message translates to:
  /// **'Average/day'**
  String get avgDay;

  /// No description provided for @member.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get member;

  /// No description provided for @todayDataTable.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayDataTable;

  /// No description provided for @monthDataTable.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get monthDataTable;

  /// No description provided for @hour.
  ///
  /// In en, this message translates to:
  /// **'hour'**
  String get hour;

  /// No description provided for @minute.
  ///
  /// In en, this message translates to:
  /// **'minute'**
  String get minute;

  /// No description provided for @second.
  ///
  /// In en, this message translates to:
  /// **'second'**
  String get second;

  /// No description provided for @via.
  ///
  /// In en, this message translates to:
  /// **'via'**
  String get via;

  /// No description provided for @startTime.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startTime;

  /// No description provided for @endTime.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get endTime;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @overThis.
  ///
  /// In en, this message translates to:
  /// **'over this'**
  String get overThis;

  /// No description provided for @credits.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get credits;

  /// No description provided for @deleteSession.
  ///
  /// In en, this message translates to:
  /// **'Delete session?'**
  String get deleteSession;

  /// No description provided for @deleteSessionMessage.
  ///
  /// In en, this message translates to:
  /// **'This will remove the session from your history and statistics.'**
  String get deleteSessionMessage;

  /// No description provided for @sessionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Session deleted'**
  String get sessionDeleted;

  /// No description provided for @leaveGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave group?'**
  String get leaveGroupTitle;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @deleteGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete group?'**
  String get deleteGroupTitle;

  /// No description provided for @deleteGroupMessage.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete the group for all members.'**
  String get deleteGroupMessage;

  /// No description provided for @manageGroup.
  ///
  /// In en, this message translates to:
  /// **'Manage group'**
  String get manageGroup;

  /// No description provided for @admin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get admin;

  /// No description provided for @removeMember.
  ///
  /// In en, this message translates to:
  /// **'Remove member'**
  String get removeMember;

  /// No description provided for @makeAdmin.
  ///
  /// In en, this message translates to:
  /// **'Make admin'**
  String get makeAdmin;

  /// No description provided for @removeAdmin.
  ///
  /// In en, this message translates to:
  /// **'Remove admin'**
  String get removeAdmin;

  /// No description provided for @groupAdminsEdit.
  ///
  /// In en, this message translates to:
  /// **'Admins can edit the group'**
  String get groupAdminsEdit;

  /// No description provided for @groupMembersInvite.
  ///
  /// In en, this message translates to:
  /// **'Members can invite'**
  String get groupMembersInvite;

  /// No description provided for @groupNudges.
  ///
  /// In en, this message translates to:
  /// **'Nudges'**
  String get groupNudges;

  /// No description provided for @groupNudgesOff.
  ///
  /// In en, this message translates to:
  /// **'Nudges are off in this group.'**
  String get groupNudgesOff;

  /// No description provided for @makeOwner.
  ///
  /// In en, this message translates to:
  /// **'Make owner'**
  String get makeOwner;

  /// No description provided for @makeOwnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Make owner?'**
  String get makeOwnerTitle;

  /// No description provided for @makeOwnerMessage.
  ///
  /// In en, this message translates to:
  /// **'You stay in the group as an admin.'**
  String get makeOwnerMessage;

  /// No description provided for @ownerChanged.
  ///
  /// In en, this message translates to:
  /// **'The group has a new owner'**
  String get ownerChanged;

  /// No description provided for @failedToMakeOwner.
  ///
  /// In en, this message translates to:
  /// **'Could not change the owner. Try again.'**
  String get failedToMakeOwner;

  /// No description provided for @leaveOwnGroupMessage.
  ///
  /// In en, this message translates to:
  /// **'Another admin or member becomes the owner.'**
  String get leaveOwnGroupMessage;

  /// No description provided for @owner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get owner;

  /// No description provided for @memberPromoted.
  ///
  /// In en, this message translates to:
  /// **'Member promoted to admin'**
  String get memberPromoted;

  /// No description provided for @adminDemoted.
  ///
  /// In en, this message translates to:
  /// **'Admin demoted to member'**
  String get adminDemoted;

  /// No description provided for @failedToPromote.
  ///
  /// In en, this message translates to:
  /// **'Failed to promote member'**
  String get failedToPromote;

  /// No description provided for @failedToDemote.
  ///
  /// In en, this message translates to:
  /// **'Failed to demote member'**
  String get failedToDemote;

  /// No description provided for @timeAddedToCourse.
  ///
  /// In en, this message translates to:
  /// **'Time added to {courseName}'**
  String timeAddedToCourse(String courseName);

  /// No description provided for @currentDay.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get currentDay;

  /// No description provided for @dayGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Day goal'**
  String get dayGoalLabel;

  /// No description provided for @weekGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Week goal'**
  String get weekGoalLabel;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// No description provided for @customPhotosUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Custom photos are temporarily unavailable.'**
  String get customPhotosUnavailable;

  /// No description provided for @unableToPickImage.
  ///
  /// In en, this message translates to:
  /// **'Unable to pick that image.'**
  String get unableToPickImage;

  /// No description provided for @couldNotSaveProfile.
  ///
  /// In en, this message translates to:
  /// **'Could not save profile. Please try again.'**
  String get couldNotSaveProfile;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameHint;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameRequired;

  /// No description provided for @majorHint.
  ///
  /// In en, this message translates to:
  /// **'Major'**
  String get majorHint;

  /// No description provided for @majorRequired.
  ///
  /// In en, this message translates to:
  /// **'Major is required'**
  String get majorRequired;

  /// No description provided for @contactHint.
  ///
  /// In en, this message translates to:
  /// **'Phone or Telegram'**
  String get contactHint;

  /// No description provided for @personalGoalHint.
  ///
  /// In en, this message translates to:
  /// **'Personal goal'**
  String get personalGoalHint;

  /// No description provided for @photoLibraryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Photo library unavailable'**
  String get photoLibraryUnavailable;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @leavePomodoroTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave Pomodoro?'**
  String get leavePomodoroTitle;

  /// No description provided for @leavePomodoroMessage.
  ///
  /// In en, this message translates to:
  /// **'The rounds start over. Your time is saved.'**
  String get leavePomodoroMessage;

  /// No description provided for @addCourseFirst.
  ///
  /// In en, this message translates to:
  /// **'Add a course first'**
  String get addCourseFirst;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We missed you pal'**
  String get loginSubtitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'<3'**
  String get registerSubtitle;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAddress;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get displayName;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @authNameStep.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get authNameStep;

  /// No description provided for @authEmailStep.
  ///
  /// In en, this message translates to:
  /// **'Your email'**
  String get authEmailStep;

  /// No description provided for @authPasswordStep.
  ///
  /// In en, this message translates to:
  /// **'A password'**
  String get authPasswordStep;

  /// No description provided for @authNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get authNext;

  /// No description provided for @afterCreatingAccount.
  ///
  /// In en, this message translates to:
  /// **'After creating an account, you\'ll need to verify your email to start using the app.'**
  String get afterCreatingAccount;

  /// No description provided for @signedInSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Signed in successfully'**
  String get signedInSuccessfully;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email address.'**
  String get enterEmail;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get invalidEmail;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get enterPassword;

  /// No description provided for @displayNameLength.
  ///
  /// In en, this message translates to:
  /// **'Display name must be at least 2 characters.'**
  String get displayNameLength;

  /// No description provided for @passwordLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get passwordLength;

  /// No description provided for @passwordInvalidChars.
  ///
  /// In en, this message translates to:
  /// **'Only A–Z, a–z, 0–9 and allowed symbols are supported.'**
  String get passwordInvalidChars;

  /// No description provided for @displayNameInvalidChars.
  ///
  /// In en, this message translates to:
  /// **'Display name can contain only letters, numbers, hyphens and apostrophes.'**
  String get displayNameInvalidChars;

  /// No description provided for @min8Chars.
  ///
  /// In en, this message translates to:
  /// **'Minimum 8 characters.'**
  String get min8Chars;

  /// No description provided for @loadingProfile.
  ///
  /// In en, this message translates to:
  /// **'Loading your profile'**
  String get loadingProfile;

  /// No description provided for @loggingOut.
  ///
  /// In en, this message translates to:
  /// **'Logging out of account...'**
  String get loggingOut;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email. We will send a 6-digit code.'**
  String get resetPasswordSubtitle;

  /// No description provided for @backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get backToSignIn;

  /// No description provided for @invalidEmailFormat.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get invalidEmailFormat;

  /// No description provided for @failedToPrepareData.
  ///
  /// In en, this message translates to:
  /// **'Failed to prepare offline data.'**
  String get failedToPrepareData;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @nudgeWaitMinutes.
  ///
  /// In en, this message translates to:
  /// **'Please wait {minutes} {minutes, plural, one{minute} other{minutes}} before nudging again.'**
  String nudgeWaitMinutes(int minutes);

  /// No description provided for @nudgeWaitSeconds.
  ///
  /// In en, this message translates to:
  /// **'Please wait {seconds} {seconds, plural, one{second} other{seconds}} before nudging again.'**
  String nudgeWaitSeconds(int seconds);

  /// No description provided for @memberCannotReceiveNudges.
  ///
  /// In en, this message translates to:
  /// **'This member cannot receive nudges yet.'**
  String get memberCannotReceiveNudges;

  /// No description provided for @cannotNudgeSelf.
  ///
  /// In en, this message translates to:
  /// **'You cannot nudge yourself.'**
  String get cannotNudgeSelf;

  /// No description provided for @userProhibitedNudge.
  ///
  /// In en, this message translates to:
  /// **'This user has disabled nudges.'**
  String get userProhibitedNudge;

  /// No description provided for @habitsNavLabel.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get habitsNavLabel;

  /// No description provided for @habitsAddHabit.
  ///
  /// In en, this message translates to:
  /// **'Add habit'**
  String get habitsAddHabit;

  /// No description provided for @habitRequirementMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get habitRequirementMarkDone;

  /// No description provided for @habitFrequencyEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get habitFrequencyEveryDay;

  /// No description provided for @habitLogSetTotal.
  ///
  /// In en, this message translates to:
  /// **'Set total'**
  String get habitLogSetTotal;

  /// No description provided for @habitLogAddMore.
  ///
  /// In en, this message translates to:
  /// **'Add more'**
  String get habitLogAddMore;

  /// No description provided for @habitUpdateProgress.
  ///
  /// In en, this message translates to:
  /// **'Update progress'**
  String get habitUpdateProgress;

  /// No description provided for @habitProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Progress, {date}'**
  String habitProgressLabel(String date);

  /// No description provided for @habitLogSettingTotal.
  ///
  /// In en, this message translates to:
  /// **'Setting total to {total}'**
  String habitLogSettingTotal(String total);

  /// No description provided for @habitLogAdding.
  ///
  /// In en, this message translates to:
  /// **'Adding {value} to {existing}'**
  String habitLogAdding(String value, String existing);

  /// No description provided for @habitCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create new habit'**
  String get habitCreateTitle;

  /// No description provided for @habitTrackingTitle.
  ///
  /// In en, this message translates to:
  /// **'How to track it'**
  String get habitTrackingTitle;

  /// No description provided for @habitExplainHabit.
  ///
  /// In en, this message translates to:
  /// **'Explain your habit'**
  String get habitExplainHabit;

  /// No description provided for @habitNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Habit name'**
  String get habitNameLabel;

  /// No description provided for @habitCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get habitCategoryLabel;

  /// No description provided for @habitCategoryNew.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get habitCategoryNew;

  /// No description provided for @habitCategoryNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get habitCategoryNameLabel;

  /// No description provided for @habitCategoryDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete category'**
  String get habitCategoryDeleteTitle;

  /// No description provided for @habitCategoryDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? This cannot be undone.'**
  String habitCategoryDeleteMessage(String name);

  /// No description provided for @habitCategoryCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create custom'**
  String get habitCategoryCreateAction;

  /// No description provided for @habitBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get habitBack;

  /// No description provided for @habitNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get habitNext;

  /// No description provided for @habitYesNo.
  ///
  /// In en, this message translates to:
  /// **'Done or not'**
  String get habitYesNo;

  /// No description provided for @habitNumeric.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get habitNumeric;

  /// No description provided for @habitTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get habitTime;

  /// No description provided for @habitComparatorAtLeast.
  ///
  /// In en, this message translates to:
  /// **'At least'**
  String get habitComparatorAtLeast;

  /// No description provided for @habitComparatorLessThan.
  ///
  /// In en, this message translates to:
  /// **'At most'**
  String get habitComparatorLessThan;

  /// No description provided for @habitComparatorExactly.
  ///
  /// In en, this message translates to:
  /// **'Exactly'**
  String get habitComparatorExactly;

  /// No description provided for @habitValueLabel.
  ///
  /// In en, this message translates to:
  /// **'How many'**
  String get habitValueLabel;

  /// No description provided for @habitUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get habitUnitLabel;

  /// No description provided for @habitUnitHint.
  ///
  /// In en, this message translates to:
  /// **'Unit, such as pages'**
  String get habitUnitHint;

  /// No description provided for @habitPerDay.
  ///
  /// In en, this message translates to:
  /// **'per day'**
  String get habitPerDay;

  /// No description provided for @habitFrequencySpecificTitle.
  ///
  /// In en, this message translates to:
  /// **'Specific days'**
  String get habitFrequencySpecificTitle;

  /// No description provided for @habitFrequencyDailyDescription.
  ///
  /// In en, this message translates to:
  /// **'Do the habit daily without skipping.'**
  String get habitFrequencyDailyDescription;

  /// No description provided for @habitFrequencySpecificDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose exact weekdays or dates.'**
  String get habitFrequencySpecificDescription;

  /// No description provided for @habitFrequencyPeriodWeekLabel.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get habitFrequencyPeriodWeekLabel;

  /// No description provided for @habitFrequencyPeriodMonthLabel.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get habitFrequencyPeriodMonthLabel;

  /// No description provided for @habitFrequencyPeriodYearLabel.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get habitFrequencyPeriodYearLabel;

  /// No description provided for @habitFrequencyTimesPerPeriodTitle.
  ///
  /// In en, this message translates to:
  /// **'Days per period'**
  String get habitFrequencyTimesPerPeriodTitle;

  /// No description provided for @habitFrequencyTimesPerPeriodDescription.
  ///
  /// In en, this message translates to:
  /// **'Set how many days within a week, month, or year.'**
  String get habitFrequencyTimesPerPeriodDescription;

  /// No description provided for @habitSchedulingTitle.
  ///
  /// In en, this message translates to:
  /// **'Scheduling'**
  String get habitSchedulingTitle;

  /// No description provided for @habitStartDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get habitStartDateLabel;

  /// No description provided for @habitEndDateLabel.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get habitEndDateLabel;

  /// No description provided for @habitNoEndDate.
  ///
  /// In en, this message translates to:
  /// **'No end date'**
  String get habitNoEndDate;

  /// No description provided for @habitCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create habit'**
  String get habitCreateAction;

  /// No description provided for @habitAddDateAction.
  ///
  /// In en, this message translates to:
  /// **'Add date'**
  String get habitAddDateAction;

  /// No description provided for @habitFromTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Today is already logged, so this starts tomorrow'**
  String get habitFromTomorrow;

  /// No description provided for @habitFrequencySectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get habitFrequencySectionTitle;

  /// No description provided for @habitSelectDatePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get habitSelectDatePlaceholder;

  /// No description provided for @habitEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit habit'**
  String get habitEditTitle;

  /// No description provided for @habitConnectCourse.
  ///
  /// In en, this message translates to:
  /// **'Connect course'**
  String get habitConnectCourse;

  /// No description provided for @habitArchivedLabel.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get habitArchivedLabel;

  /// No description provided for @connectionsTabLabel.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get connectionsTabLabel;

  /// No description provided for @addPersonTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Person'**
  String get addPersonTitle;

  /// No description provided for @editPersonTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Person'**
  String get editPersonTitle;

  /// No description provided for @personNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get personNameLabel;

  /// No description provided for @personNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter full name'**
  String get personNameHint;

  /// No description provided for @groupsLabel.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get groupsLabel;

  /// No description provided for @tagsLabel.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tagsLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneLabel;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @notesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesLabel;

  /// No description provided for @lastContactedLabel.
  ///
  /// In en, this message translates to:
  /// **'Last contacted'**
  String get lastContactedLabel;

  /// No description provided for @remindMeLabel.
  ///
  /// In en, this message translates to:
  /// **'Remind me to reach out'**
  String get remindMeLabel;

  /// No description provided for @manageGroupsTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage Groups'**
  String get manageGroupsTitle;

  /// No description provided for @interactionLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Interaction Log'**
  String get interactionLogTitle;

  /// No description provided for @markContactedToday.
  ///
  /// In en, this message translates to:
  /// **'Mark contacted today'**
  String get markContactedToday;

  /// No description provided for @noConnectionsPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'No people yet'**
  String get noConnectionsPlaceholder;

  /// No description provided for @searchConnectionsHint.
  ///
  /// In en, this message translates to:
  /// **'Search people...'**
  String get searchConnectionsHint;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @sortByRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get sortByRecent;

  /// No description provided for @sortByName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortByName;

  /// No description provided for @sortByPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get sortByPriority;

  /// No description provided for @deleteContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Contact?'**
  String get deleteContactTitle;

  /// No description provided for @deleteContactMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"?'**
  String deleteContactMessage(String name);

  /// No description provided for @deleteConnectionGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Group?'**
  String get deleteConnectionGroupTitle;

  /// No description provided for @deleteConnectionGroupMessage.
  ///
  /// In en, this message translates to:
  /// **'This will remove \"{name}\" from all contacts. This action cannot be undone.'**
  String deleteConnectionGroupMessage(String name);

  /// No description provided for @renameGroup.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get renameGroup;

  /// No description provided for @newGroup.
  ///
  /// In en, this message translates to:
  /// **'New Group'**
  String get newGroup;

  /// No description provided for @editGroup.
  ///
  /// In en, this message translates to:
  /// **'Edit Group'**
  String get editGroup;

  /// No description provided for @groupNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get groupNameLabel;

  /// No description provided for @noInteractionsYet.
  ///
  /// In en, this message translates to:
  /// **'No interactions recorded yet'**
  String get noInteractionsYet;

  /// No description provided for @addInteractionHint.
  ///
  /// In en, this message translates to:
  /// **'What did you discuss?'**
  String get addInteractionHint;

  /// No description provided for @habitsCalendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get habitsCalendarTitle;

  /// No description provided for @habitCategoryStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get habitCategoryStudy;

  /// No description provided for @habitCategorySports.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get habitCategorySports;

  /// No description provided for @habitCategoryQuitBadHabit.
  ///
  /// In en, this message translates to:
  /// **'Quit a bad habit'**
  String get habitCategoryQuitBadHabit;

  /// No description provided for @habitCategoryHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get habitCategoryHome;

  /// No description provided for @habitCategoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get habitCategoryHealth;

  /// No description provided for @habitCategoryWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get habitCategoryWork;

  /// No description provided for @shareFile.
  ///
  /// In en, this message translates to:
  /// **'Share file'**
  String get shareFile;

  /// No description provided for @exportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Export successful'**
  String get exportSuccess;

  /// No description provided for @exportSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Your file has been saved successfully'**
  String get exportSuccessMessage;

  /// No description provided for @openFile.
  ///
  /// In en, this message translates to:
  /// **'Open file'**
  String get openFile;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @interactionCalendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Interaction Calendar'**
  String get interactionCalendarTitle;

  /// No description provided for @signInToViewConnections.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to view your people.'**
  String get signInToViewConnections;

  /// No description provided for @personNotFound.
  ///
  /// In en, this message translates to:
  /// **'Person not found'**
  String get personNotFound;

  /// No description provided for @errorSaving.
  ///
  /// In en, this message translates to:
  /// **'Error saving: {error}'**
  String errorSaving(String error);

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @habitWeekNext.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get habitWeekNext;

  /// No description provided for @habitWeekLast.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get habitWeekLast;

  /// No description provided for @habitCategoryTaken.
  ///
  /// In en, this message translates to:
  /// **'You already have this category'**
  String get habitCategoryTaken;

  /// No description provided for @habitNothingDue.
  ///
  /// In en, this message translates to:
  /// **'Nothing'**
  String get habitNothingDue;

  /// No description provided for @habitReorder.
  ///
  /// In en, this message translates to:
  /// **'Reorder habits'**
  String get habitReorder;

  /// No description provided for @habitRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get habitRestore;

  /// No description provided for @habitRestoreNamed.
  ///
  /// In en, this message translates to:
  /// **'Restore {name}'**
  String habitRestoreNamed(String name);

  /// No description provided for @habitDeleteNamed.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String habitDeleteNamed(String name);

  /// No description provided for @habitDeleteNamedTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String habitDeleteNamedTitle(String name);

  /// No description provided for @habitDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Its history goes too.'**
  String get habitDeleteBody;

  /// No description provided for @habitAddedFirstOn.
  ///
  /// In en, this message translates to:
  /// **'Added, first on {date}'**
  String habitAddedFirstOn(String date);

  /// No description provided for @habitAddedNoDays.
  ///
  /// In en, this message translates to:
  /// **'Added, but no day is ahead of it'**
  String get habitAddedNoDays;

  /// No description provided for @habitLimit.
  ///
  /// In en, this message translates to:
  /// **'You can have up to {count} habits'**
  String habitLimit(int count);

  /// No description provided for @habitAmountOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {target}'**
  String habitAmountOf(String done, String target);

  /// No description provided for @habitOfTarget.
  ///
  /// In en, this message translates to:
  /// **'of {target}'**
  String habitOfTarget(String target);

  /// No description provided for @habitStateDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get habitStateDone;

  /// No description provided for @habitStateNotDone.
  ///
  /// In en, this message translates to:
  /// **'Not done'**
  String get habitStateNotDone;

  /// No description provided for @habitStateTodo.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get habitStateTodo;

  /// No description provided for @habitStateRest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get habitStateRest;

  /// No description provided for @habitStateToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get habitStateToday;

  /// No description provided for @habitDateRange.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String habitDateRange(String start, String end);

  /// No description provided for @habitTodayNamed.
  ///
  /// In en, this message translates to:
  /// **'Today, {day}'**
  String habitTodayNamed(String day);

  /// No description provided for @habitMarkNamed.
  ///
  /// In en, this message translates to:
  /// **'Mark {name} done'**
  String habitMarkNamed(String name);

  /// No description provided for @habitUnmarkNamed.
  ///
  /// In en, this message translates to:
  /// **'Undo {name}'**
  String habitUnmarkNamed(String name);

  /// No description provided for @habitLogNamed.
  ///
  /// In en, this message translates to:
  /// **'Log {name}'**
  String habitLogNamed(String name);

  /// No description provided for @habitLessNamed.
  ///
  /// In en, this message translates to:
  /// **'Take away {amount}'**
  String habitLessNamed(String amount);

  /// No description provided for @habitMoreNamed.
  ///
  /// In en, this message translates to:
  /// **'Add {amount}'**
  String habitMoreNamed(String amount);

  /// No description provided for @habitCycle.
  ///
  /// In en, this message translates to:
  /// **'{work, plural, one{{work} day on} other{{work} days on}}, {rest} off'**
  String habitCycle(int work, int rest);

  /// No description provided for @habitMonthDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Day {days} each month} other{Days {days} each month}}'**
  String habitMonthDays(int count, String days);

  /// No description provided for @habitMonthDayCount.
  ///
  /// In en, this message translates to:
  /// **'{count} days each month'**
  String habitMonthDayCount(int count);

  /// No description provided for @habitYearDayCount.
  ///
  /// In en, this message translates to:
  /// **'{count} dates a year'**
  String habitYearDayCount(int count);

  /// No description provided for @habitTimesAWeek.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Once a week} other{{count} times a week}}'**
  String habitTimesAWeek(int count);

  /// No description provided for @habitTimesAMonth.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Once a month} other{{count} times a month}}'**
  String habitTimesAMonth(int count);

  /// No description provided for @habitTimesAYear.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Once a year} other{{count} times a year}}'**
  String habitTimesAYear(int count);

  /// No description provided for @habitTimesPerWeek.
  ///
  /// In en, this message translates to:
  /// **'times per week'**
  String get habitTimesPerWeek;

  /// No description provided for @habitTimesPerMonth.
  ///
  /// In en, this message translates to:
  /// **'times per month'**
  String get habitTimesPerMonth;

  /// No description provided for @habitTimesPerYear.
  ///
  /// In en, this message translates to:
  /// **'times per year'**
  String get habitTimesPerYear;

  /// No description provided for @habitAWeek.
  ///
  /// In en, this message translates to:
  /// **'a week'**
  String get habitAWeek;

  /// No description provided for @habitAMonth.
  ///
  /// In en, this message translates to:
  /// **'a month'**
  String get habitAMonth;

  /// No description provided for @habitAYear.
  ///
  /// In en, this message translates to:
  /// **'a year'**
  String get habitAYear;

  /// No description provided for @habitNoDays.
  ///
  /// In en, this message translates to:
  /// **'No days chosen'**
  String get habitNoDays;

  /// No description provided for @habitSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count} s'**
  String habitSeconds(int count);

  /// No description provided for @habitMoreUnit.
  ///
  /// In en, this message translates to:
  /// **'More {unit}'**
  String habitMoreUnit(String unit);

  /// No description provided for @habitFewerUnit.
  ///
  /// In en, this message translates to:
  /// **'Fewer {unit}'**
  String habitFewerUnit(String unit);

  /// No description provided for @habitDayOfMonth.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String habitDayOfMonth(int day);

  /// No description provided for @habitRemoveDate.
  ///
  /// In en, this message translates to:
  /// **'Remove {date}'**
  String habitRemoveDate(String date);

  /// No description provided for @habitRemoveEndDate.
  ///
  /// In en, this message translates to:
  /// **'Remove the end date'**
  String get habitRemoveEndDate;

  /// No description provided for @habitPreviousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get habitPreviousMonth;

  /// No description provided for @habitNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get habitNextMonth;

  /// No description provided for @habitColorNumber.
  ///
  /// In en, this message translates to:
  /// **'Color {index}'**
  String habitColorNumber(int index);

  /// No description provided for @habitIconNumber.
  ///
  /// In en, this message translates to:
  /// **'Icon {index}'**
  String habitIconNumber(int index);

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedToClipboard;

  /// No description provided for @sessionNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Session reminder'**
  String get sessionNotificationTitle;

  /// No description provided for @sessionNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'It is time for your {name} session.'**
  String sessionNotificationBody(String name);

  /// No description provided for @memberFallbackName.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get memberFallbackName;

  /// No description provided for @sessionNotificationAction.
  ///
  /// In en, this message translates to:
  /// **'Start session'**
  String get sessionNotificationAction;

  /// No description provided for @updateRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Update NUmer'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'This version is no longer supported. Install the latest version to continue.'**
  String get updateRequiredBody;

  /// No description provided for @updateRequiredAction.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateRequiredAction;

  /// No description provided for @codeScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get codeScreenTitle;

  /// No description provided for @codeScreenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {email}'**
  String codeScreenSubtitle(String email);

  /// No description provided for @codeFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get codeFieldLabel;

  /// No description provided for @verifyCodeButton.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyCodeButton;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @resendCodeIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds} s'**
  String resendCodeIn(int seconds);

  /// No description provided for @newCodeSent.
  ///
  /// In en, this message translates to:
  /// **'New code sent.'**
  String get newCodeSent;

  /// No description provided for @codeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Wrong code. {count, plural, one{1 attempt left.} other{{count} attempts left.}}'**
  String codeInvalid(int count);

  /// No description provided for @codeInvalidOrExpired.
  ///
  /// In en, this message translates to:
  /// **'Wrong or expired code. Request a new one.'**
  String get codeInvalidOrExpired;

  /// No description provided for @codeExpired.
  ///
  /// In en, this message translates to:
  /// **'Code expired. Request a new one.'**
  String get codeExpired;

  /// No description provided for @codeTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong attempts. Request a new code.'**
  String get codeTooManyAttempts;

  /// No description provided for @codeRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Try again in {seconds} s.'**
  String codeRateLimited(int seconds);

  /// No description provided for @codeDeliveryFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the email. Try again.'**
  String get codeDeliveryFailed;

  /// No description provided for @codeCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check the code. Try again.'**
  String get codeCheckFailed;

  /// No description provided for @codeOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check the network and try again.'**
  String get codeOffline;

  /// No description provided for @emailVerifiedMessage.
  ///
  /// In en, this message translates to:
  /// **'Email verified.'**
  String get emailVerifiedMessage;

  /// No description provided for @sendResetCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendResetCode;

  /// No description provided for @resetCodeSentGeneric.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for {email}, a code is on its way.'**
  String resetCodeSentGeneric(String email);

  /// No description provided for @newPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a new password'**
  String get newPasswordTitle;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordLabel;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat the password'**
  String get confirmPasswordLabel;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get passwordsDontMatch;

  /// No description provided for @savePasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get savePasswordButton;

  /// No description provided for @passwordResetSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Sign in with the new password.'**
  String get passwordResetSuccess;

  /// No description provided for @passwordResetUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the new password. If that fails, reset it again.'**
  String get passwordResetUnconfirmed;

  /// No description provided for @resetSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'This reset expired. Start again.'**
  String get resetSessionExpired;

  /// No description provided for @resetStartOver.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get resetStartOver;

  /// No description provided for @resetRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the request. Try again.'**
  String get resetRequestFailed;

  /// No description provided for @passwordSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the password. Try again.'**
  String get passwordSaveFailed;

  /// No description provided for @loadingHint.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loadingHint;

  /// No description provided for @focusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get focusDone;

  /// No description provided for @emailInUseHint.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account. Sign in or reset the password.'**
  String get emailInUseHint;

  /// No description provided for @authWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password. Try again.'**
  String get authWrongCredentials;

  /// No description provided for @authAccountDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account is disabled. Use a different account.'**
  String get authAccountDisabled;

  /// No description provided for @authTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a moment and try again.'**
  String get authTooManyAttempts;

  /// No description provided for @authSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in. Try again.'**
  String get authSignInFailed;

  /// No description provided for @authAccountCreationFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the account. Try again.'**
  String get authAccountCreationFailed;

  /// No description provided for @authNotSignedIn.
  ///
  /// In en, this message translates to:
  /// **'You are signed out. Sign in and try again.'**
  String get authNotSignedIn;

  /// No description provided for @authEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Email not verified yet. Enter the code we sent.'**
  String get authEmailNotVerified;

  /// No description provided for @authVerificationCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check verification. Try again.'**
  String get authVerificationCheckFailed;

  /// No description provided for @authDataDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not download your data. Check the connection and try again.'**
  String get authDataDownloadFailed;

  /// No description provided for @loadingProfileFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile.'**
  String get loadingProfileFailed;

  /// No description provided for @authSignedOutElsewhere.
  ///
  /// In en, this message translates to:
  /// **'You were signed out because your account is now used on another device.'**
  String get authSignedOutElsewhere;

  /// No description provided for @authSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your sign-in has expired. Sign in again.'**
  String get authSessionExpired;

  /// No description provided for @notificationsAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications?'**
  String get notificationsAskTitle;

  /// No description provided for @notificationsAskBody.
  ///
  /// In en, this message translates to:
  /// **'NUmer shows the study session you are recording, your bookings and events, and nudges from your groups.'**
  String get notificationsAskBody;

  /// No description provided for @notificationsAskConfirm.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get notificationsAskConfirm;

  /// No description provided for @completeProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get completeProfileTitle;

  /// No description provided for @completeSetupButton.
  ///
  /// In en, this message translates to:
  /// **'Finish setup'**
  String get completeSetupButton;

  /// No description provided for @nudgeNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Nudge'**
  String get nudgeNotificationTitle;

  /// No description provided for @navStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get navStudy;

  /// No description provided for @studyCoursesTitle.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get studyCoursesTitle;

  /// No description provided for @studyNoSessions.
  ///
  /// In en, this message translates to:
  /// **'No sessions yet'**
  String get studyNoSessions;

  /// No description provided for @courseDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String courseDeleteTitle(String name);

  /// No description provided for @courseDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Its grades, sessions and time go with it.'**
  String get courseDeleteBody;

  /// No description provided for @goalWeeklyTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly goal'**
  String get goalWeeklyTitle;

  /// No description provided for @goalWeekSoFar.
  ///
  /// In en, this message translates to:
  /// **'{time} this week so far'**
  String goalWeekSoFar(String time);

  /// No description provided for @sessionDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete session'**
  String get sessionDeleteAction;

  /// No description provided for @statsUpNow.
  ///
  /// In en, this message translates to:
  /// **'{period, select, week{Up {time} on this time last week} month{Up {time} on this time last month} other{Up {time} on this time last year}}'**
  String statsUpNow(String period, String time);

  /// No description provided for @statsDownNow.
  ///
  /// In en, this message translates to:
  /// **'{period, select, week{{time} less than this time last week} month{{time} less than this time last month} other{{time} less than this time last year}}'**
  String statsDownNow(String period, String time);

  /// No description provided for @statsUpPast.
  ///
  /// In en, this message translates to:
  /// **'{period, select, week{Up {time} on the week before} month{Up {time} on the month before} other{Up {time} on the year before}}'**
  String statsUpPast(String period, String time);

  /// No description provided for @statsDownPast.
  ///
  /// In en, this message translates to:
  /// **'{period, select, week{{time} less than the week before} month{{time} less than the month before} other{{time} less than the year before}}'**
  String statsDownPast(String period, String time);

  /// No description provided for @statsSame.
  ///
  /// In en, this message translates to:
  /// **'{period, select, week{Same as the week before} month{Same as the month before} other{Same as the year before}}'**
  String statsSame(String period);

  /// No description provided for @navCampus.
  ///
  /// In en, this message translates to:
  /// **'Campus'**
  String get navCampus;

  /// No description provided for @settingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTooltip;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @contactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get contactSupport;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get appVersion;

  /// No description provided for @clavisTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Piano'**
  String get clavisTabLabel;

  /// No description provided for @campusSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get campusSoon;

  /// No description provided for @campusSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get campusSearchHint;

  /// No description provided for @campusNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No matches.'**
  String get campusNoMatch;

  /// No description provided for @campusClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get campusClearSearch;

  /// No description provided for @homeOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Your changes are saved on this device.'**
  String get homeOffline;

  /// No description provided for @homeDayStreak.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{day streak} other{day streak}}'**
  String homeDayStreak(int count);

  /// No description provided for @homeEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Home'**
  String get homeEdit;

  /// No description provided for @homeAddWidget.
  ///
  /// In en, this message translates to:
  /// **'Add widget'**
  String get homeAddWidget;

  /// No description provided for @homeNoWidgets.
  ///
  /// In en, this message translates to:
  /// **'No widgets on Home.'**
  String get homeNoWidgets;

  /// No description provided for @homeOnHome.
  ///
  /// In en, this message translates to:
  /// **'On Home'**
  String get homeOnHome;

  /// No description provided for @homeSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get homeSizeSmall;

  /// No description provided for @homeSizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get homeSizeMedium;

  /// No description provided for @homeSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get homeSizeLarge;

  /// No description provided for @homeWidgetRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get homeWidgetRemove;

  /// No description provided for @homeWidgetOptions.
  ///
  /// In en, this message translates to:
  /// **'change size or remove'**
  String get homeWidgetOptions;

  /// No description provided for @homeMoveEarlier.
  ///
  /// In en, this message translates to:
  /// **'Move earlier'**
  String get homeMoveEarlier;

  /// No description provided for @homeMoveLater.
  ///
  /// In en, this message translates to:
  /// **'Move later'**
  String get homeMoveLater;

  /// No description provided for @homeWidgetPosition.
  ///
  /// In en, this message translates to:
  /// **'{name}, position {index} of {total}'**
  String homeWidgetPosition(String name, int index, int total);

  /// No description provided for @homeWidgetAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {name}'**
  String homeWidgetAdded(String name);

  /// No description provided for @homeWidgetRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed {name}'**
  String homeWidgetRemoved(String name);

  /// No description provided for @homeRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String homeRemoveTitle(String name);

  /// No description provided for @homeRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'You can add it again from the gallery.'**
  String get homeRemoveBody;

  /// No description provided for @homeWidgetToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s study'**
  String get homeWidgetToday;

  /// No description provided for @homeWidgetWeek.
  ///
  /// In en, this message translates to:
  /// **'Study week'**
  String get homeWidgetWeek;

  /// No description provided for @homeWidgetGroup.
  ///
  /// In en, this message translates to:
  /// **'Study group'**
  String get homeWidgetGroup;

  /// No description provided for @homeWidgetTodayInfo.
  ///
  /// In en, this message translates to:
  /// **'See your minutes today against your daily goal.'**
  String get homeWidgetTodayInfo;

  /// No description provided for @homeWidgetHabitsInfo.
  ///
  /// In en, this message translates to:
  /// **'Check off today and keep the week whole.'**
  String get homeWidgetHabitsInfo;

  /// No description provided for @homeWidgetUpcomingInfo.
  ///
  /// In en, this message translates to:
  /// **'See what is next from your campus modules.'**
  String get homeWidgetUpcomingInfo;

  /// No description provided for @homeWidgetWeekInfo.
  ///
  /// In en, this message translates to:
  /// **'Compare this week with the last one.'**
  String get homeWidgetWeekInfo;

  /// No description provided for @homeWidgetGroupInfo.
  ///
  /// In en, this message translates to:
  /// **'Follow the group goal and who leads it.'**
  String get homeWidgetGroupInfo;

  /// No description provided for @homeWidgetGpaInfo.
  ///
  /// In en, this message translates to:
  /// **'Track your semester GPA against your target.'**
  String get homeWidgetGpaInfo;

  /// No description provided for @homeSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sync. Your changes are saved on this device.'**
  String get homeSyncFailed;

  /// No description provided for @homeSyncParked.
  ///
  /// In en, this message translates to:
  /// **'Some changes could not sync. They are kept on this device.'**
  String get homeSyncParked;

  /// No description provided for @homeOf.
  ///
  /// In en, this message translates to:
  /// **'of {total}'**
  String homeOf(String total);

  /// No description provided for @homeCountOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String homeCountOf(String done, String total);

  /// No description provided for @homeGoalReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached'**
  String get homeGoalReached;

  /// No description provided for @homeNoCourses.
  ///
  /// In en, this message translates to:
  /// **'No courses yet'**
  String get homeNoCourses;

  /// No description provided for @homeNoStudyToday.
  ///
  /// In en, this message translates to:
  /// **'No study yet today'**
  String get homeNoStudyToday;

  /// No description provided for @homeSessionNow.
  ///
  /// In en, this message translates to:
  /// **'{course}, now'**
  String homeSessionNow(String course);

  /// No description provided for @homeHabitsDone.
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get homeHabitsDone;

  /// No description provided for @homeHabitsWord.
  ///
  /// In en, this message translates to:
  /// **'habits'**
  String get homeHabitsWord;

  /// No description provided for @homeHabitsToday.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} today'**
  String homeHabitsToday(int done, int total);

  /// No description provided for @homeHabitsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String homeHabitsLeft(int count);

  /// No description provided for @homeHabitsAllDone.
  ///
  /// In en, this message translates to:
  /// **'All done'**
  String get homeHabitsAllDone;

  /// No description provided for @homeHabitsEveryDone.
  ///
  /// In en, this message translates to:
  /// **'Every habit done'**
  String get homeHabitsEveryDone;

  /// No description provided for @homeHabitsNone.
  ///
  /// In en, this message translates to:
  /// **'No habits yet'**
  String get homeHabitsNone;

  /// No description provided for @homeHabitsPitch.
  ///
  /// In en, this message translates to:
  /// **'Track a few small things each day'**
  String get homeHabitsPitch;

  /// No description provided for @homeHabitsHint.
  ///
  /// In en, this message translates to:
  /// **'Your habits and streaks will show here.'**
  String get homeHabitsHint;

  /// No description provided for @homeHabitsNothingDue.
  ///
  /// In en, this message translates to:
  /// **'Nothing due today'**
  String get homeHabitsNothingDue;

  /// No description provided for @homeHabitsWeekDone.
  ///
  /// In en, this message translates to:
  /// **'All done on {count} of the last 7 days'**
  String homeHabitsWeekDone(int count);

  /// No description provided for @homeHabitDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} day} other{{count} days}}'**
  String homeHabitDays(int count);

  /// No description provided for @homeHabitWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} week} other{{count} weeks}}'**
  String homeHabitWeeks(int count);

  /// No description provided for @homeHabitMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} month} other{{count} months}}'**
  String homeHabitMonths(int count);

  /// No description provided for @homeHabitYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} year} other{{count} years}}'**
  String homeHabitYears(int count);

  /// No description provided for @homeUpcomingNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned'**
  String get homeUpcomingNone;

  /// No description provided for @homeUpcomingNoneWeek.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned this week'**
  String get homeUpcomingNoneWeek;

  /// No description provided for @homeUpcomingNoneElse.
  ///
  /// In en, this message translates to:
  /// **'Nothing else planned'**
  String get homeUpcomingNoneElse;

  /// No description provided for @homeUpcomingBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse events'**
  String get homeUpcomingBrowse;

  /// No description provided for @homeUpcomingMore.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String homeUpcomingMore(int count);

  /// No description provided for @homeUpcomingSoon.
  ///
  /// In en, this message translates to:
  /// **'Starting soon'**
  String get homeUpcomingSoon;

  /// No description provided for @homeUpcomingBooking.
  ///
  /// In en, this message translates to:
  /// **'Booking'**
  String get homeUpcomingBooking;

  /// No description provided for @homeUpcomingEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get homeUpcomingEvent;

  /// No description provided for @homeUpcomingCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get homeUpcomingCancelled;

  /// No description provided for @homeWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get homeWeekTitle;

  /// No description provided for @homeWeekUp.
  ///
  /// In en, this message translates to:
  /// **'Up {time} on this time last week'**
  String homeWeekUp(String time);

  /// No description provided for @homeWeekDown.
  ///
  /// In en, this message translates to:
  /// **'{time} less than this time last week'**
  String homeWeekDown(String time);

  /// No description provided for @homeWeekSame.
  ///
  /// In en, this message translates to:
  /// **'Same as this time last week'**
  String get homeWeekSame;

  /// No description provided for @homeWeekStarts.
  ///
  /// In en, this message translates to:
  /// **'Your week starts here'**
  String get homeWeekStarts;

  /// No description provided for @homeWeekStudyOnce.
  ///
  /// In en, this message translates to:
  /// **'Study once to fill your week'**
  String get homeWeekStudyOnce;

  /// No description provided for @homeWeekDaysHere.
  ///
  /// In en, this message translates to:
  /// **'Days show up here'**
  String get homeWeekDaysHere;

  /// No description provided for @homeWeekOnceStudied.
  ///
  /// In en, this message translates to:
  /// **'Once you study'**
  String get homeWeekOnceStudied;

  /// No description provided for @homeWeekTopCourse.
  ///
  /// In en, this message translates to:
  /// **'Top course'**
  String get homeWeekTopCourse;

  /// No description provided for @homeExampleCourseA.
  ///
  /// In en, this message translates to:
  /// **'Calculus II'**
  String get homeExampleCourseA;

  /// No description provided for @homeExampleCourseB.
  ///
  /// In en, this message translates to:
  /// **'General Physics I'**
  String get homeExampleCourseB;

  /// No description provided for @homeExampleHabitRead.
  ///
  /// In en, this message translates to:
  /// **'Read 20 pages'**
  String get homeExampleHabitRead;

  /// No description provided for @homeExampleHabitGym.
  ///
  /// In en, this message translates to:
  /// **'Gym'**
  String get homeExampleHabitGym;

  /// No description provided for @homeExampleHabitWater.
  ///
  /// In en, this message translates to:
  /// **'Drink water'**
  String get homeExampleHabitWater;

  /// No description provided for @homeExampleHabitNotes.
  ///
  /// In en, this message translates to:
  /// **'Review notes'**
  String get homeExampleHabitNotes;

  /// No description provided for @homeExampleEvent.
  ///
  /// In en, this message translates to:
  /// **'Career fair'**
  String get homeExampleEvent;

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHoursMinutes(int hours, int minutes);

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String durationHours(int hours);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durationMinutes(int minutes);

  /// No description provided for @newsTitle.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get newsTitle;

  /// No description provided for @newsPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get newsPinned;

  /// No description provided for @newsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No news yet.'**
  String get newsEmpty;

  /// No description provided for @newsRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get newsRefresh;

  /// No description provided for @newsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load news.'**
  String get newsLoadError;

  /// No description provided for @newsUpdatedMinutes.
  ///
  /// In en, this message translates to:
  /// **'Updated {minutes} min ago'**
  String newsUpdatedMinutes(int minutes);

  /// No description provided for @newsUpdatedHours.
  ///
  /// In en, this message translates to:
  /// **'Updated {hours} h ago'**
  String newsUpdatedHours(int hours);

  /// No description provided for @newsSourceNumer.
  ///
  /// In en, this message translates to:
  /// **'NUmer'**
  String get newsSourceNumer;

  /// No description provided for @newsKindEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get newsKindEvent;

  /// No description provided for @newsOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Open link'**
  String get newsOpenLink;

  /// No description provided for @moduleGradusTitle.
  ///
  /// In en, this message translates to:
  /// **'GPA'**
  String get moduleGradusTitle;

  /// No description provided for @homeGpaCumulative.
  ///
  /// In en, this message translates to:
  /// **'CGPA'**
  String get homeGpaCumulative;

  /// No description provided for @homeGpaSemester.
  ///
  /// In en, this message translates to:
  /// **'Semester'**
  String get homeGpaSemester;

  /// No description provided for @homeGpaCredits.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{value} credit} other{{value} credits}}'**
  String homeGpaCredits(num count, String value);

  /// No description provided for @homeGpaEmpty.
  ///
  /// In en, this message translates to:
  /// **'No grades yet'**
  String get homeGpaEmpty;

  /// No description provided for @homeGpaNone.
  ///
  /// In en, this message translates to:
  /// **'No GPA yet'**
  String get homeGpaNone;

  /// No description provided for @homeGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Study group'**
  String get homeGroupTitle;

  /// No description provided for @homeGroupEmpty.
  ///
  /// In en, this message translates to:
  /// **'No group yet'**
  String get homeGroupEmpty;

  /// No description provided for @homeGroupEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Join one to see the week together'**
  String get homeGroupEmptyHint;

  /// No description provided for @homeGroupUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not load the group'**
  String get homeGroupUnavailable;

  /// No description provided for @homeGroupNewWeek.
  ///
  /// In en, this message translates to:
  /// **'New week'**
  String get homeGroupNewWeek;

  /// No description provided for @homeGroupNobodyYet.
  ///
  /// In en, this message translates to:
  /// **'Nobody has studied yet'**
  String get homeGroupNobodyYet;

  /// No description provided for @homeGroupThisWeek.
  ///
  /// In en, this message translates to:
  /// **'this week'**
  String get homeGroupThisWeek;

  /// No description provided for @homeGroupAhead.
  ///
  /// In en, this message translates to:
  /// **'{time} ahead of {name}'**
  String homeGroupAhead(String time, String name);

  /// No description provided for @homeGroupBehind.
  ///
  /// In en, this message translates to:
  /// **'{time} behind {name}'**
  String homeGroupBehind(String time, String name);

  /// No description provided for @homeGroupLevel.
  ///
  /// In en, this message translates to:
  /// **'Level with {name}'**
  String homeGroupLevel(String name);

  /// No description provided for @homeGroupAlone.
  ///
  /// In en, this message translates to:
  /// **'Only you so far'**
  String get homeGroupAlone;

  /// No description provided for @homeGroupRankSuffix.
  ///
  /// In en, this message translates to:
  /// **'{form, select, one{st} two{nd} few{rd} other{th}}'**
  String homeGroupRankSuffix(String form);

  /// No description provided for @homeGroupHoursShort.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes}'**
  String homeGroupHoursShort(int hours, String minutes);

  /// No description provided for @homeGroupQuiet.
  ///
  /// In en, this message translates to:
  /// **'0 min, quiet for {days, plural, one{{days} day} other{{days} days}}'**
  String homeGroupQuiet(int days);

  /// No description provided for @homeNudge.
  ///
  /// In en, this message translates to:
  /// **'Nudge {name}'**
  String homeNudge(String name);

  /// No description provided for @homeNudged.
  ///
  /// In en, this message translates to:
  /// **'Nudged {name}'**
  String homeNudged(String name);

  /// No description provided for @homeNudgeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the nudge.'**
  String get homeNudgeFailed;

  /// No description provided for @homeNudgeDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'You have used your nudges for today.'**
  String get homeNudgeDailyLimit;

  /// No description provided for @homeMarketCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get homeMarketCaughtUp;

  /// No description provided for @homeWidgetMarketInfo.
  ///
  /// In en, this message translates to:
  /// **'Swipe through what others sell.'**
  String get homeWidgetMarketInfo;

  /// No description provided for @homeMarketNew.
  ///
  /// In en, this message translates to:
  /// **'New for you'**
  String get homeMarketNew;

  /// No description provided for @homeMarketPassed.
  ///
  /// In en, this message translates to:
  /// **'Not interested {count}'**
  String homeMarketPassed(int count);

  /// No description provided for @homeMarketSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved {count}'**
  String homeMarketSaved(int count);

  /// No description provided for @homeMarketSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get homeMarketSave;

  /// No description provided for @homeMarketPass.
  ///
  /// In en, this message translates to:
  /// **'Not interested'**
  String get homeMarketPass;

  /// No description provided for @homeMarketFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get homeMarketFree;

  /// No description provided for @homeMarketSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get homeMarketSwap;

  /// No description provided for @homeMarketOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get homeMarketOffline;

  /// No description provided for @homeExampleOffers.
  ///
  /// In en, this message translates to:
  /// **'Desk lamp,Calculus,Bike lock,Desk chair'**
  String get homeExampleOffers;

  /// No description provided for @homeExampleSemester.
  ///
  /// In en, this message translates to:
  /// **'Fall 2026'**
  String get homeExampleSemester;

  /// No description provided for @homeExampleGrades.
  ///
  /// In en, this message translates to:
  /// **'Calculus,Physics,Coding,History,Algebra,Biology'**
  String get homeExampleGrades;

  /// No description provided for @homeExampleGroup.
  ///
  /// In en, this message translates to:
  /// **'Study squad'**
  String get homeExampleGroup;

  /// No description provided for @homeExampleNames.
  ///
  /// In en, this message translates to:
  /// **'Aruzhan,Daniyar,Madi,Zarina'**
  String get homeExampleNames;

  /// No description provided for @moduleClavisTitle.
  ///
  /// In en, this message translates to:
  /// **'Piano room'**
  String get moduleClavisTitle;

  /// No description provided for @moduleClavisSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Book the practice room'**
  String get moduleClavisSubtitle;

  /// No description provided for @clavisOpeningBody.
  ///
  /// In en, this message translates to:
  /// **'Booking for next week opens in 5 minutes.'**
  String get clavisOpeningBody;

  /// No description provided for @clavisReminderBodyTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Your piano room booking is tomorrow at {time}.'**
  String clavisReminderBodyTomorrow(String time);

  /// No description provided for @clavisReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Your piano room booking starts at {time}.'**
  String clavisReminderBody(String time);

  /// No description provided for @moduleEventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get moduleEventsTitle;

  /// No description provided for @moduleEventsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Events on campus'**
  String get moduleEventsSubtitle;

  /// No description provided for @moduleMutoTitle.
  ///
  /// In en, this message translates to:
  /// **'Marketplace'**
  String get moduleMutoTitle;

  /// No description provided for @moduleMutoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Buy and sell between students'**
  String get moduleMutoSubtitle;

  /// No description provided for @moduleMenu.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moduleMenu;

  /// No description provided for @eventsReminderBody.
  ///
  /// In en, this message translates to:
  /// **'{title} starts at {time}.'**
  String eventsReminderBody(String title, String time);

  /// No description provided for @eventsReminderBodyTomorrow.
  ///
  /// In en, this message translates to:
  /// **'{title} starts tomorrow at {time}.'**
  String eventsReminderBodyTomorrow(String title, String time);

  /// No description provided for @communityRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Community rules'**
  String get communityRulesTitle;

  /// No description provided for @communityRule1.
  ///
  /// In en, this message translates to:
  /// **'Sell only what is yours to sell.'**
  String get communityRule1;

  /// No description provided for @communityRule2.
  ///
  /// In en, this message translates to:
  /// **'No weapons, drugs, alcohol, tobacco, medicines, fakes or anything illegal in Kazakhstan.'**
  String get communityRule2;

  /// No description provided for @communityRule3.
  ///
  /// In en, this message translates to:
  /// **'Describe items honestly and use your own photos.'**
  String get communityRule3;

  /// No description provided for @communityRule4.
  ///
  /// In en, this message translates to:
  /// **'Be respectful. No hate, harassment or adult content.'**
  String get communityRule4;

  /// No description provided for @communityRule5.
  ///
  /// In en, this message translates to:
  /// **'Meet in public places on campus and check items before you pay.'**
  String get communityRule5;

  /// No description provided for @communityRulesFooter.
  ///
  /// In en, this message translates to:
  /// **'We remove listings that break these rules and may suspend accounts. Tap the seller to report a listing.'**
  String get communityRulesFooter;

  /// No description provided for @communityRulesAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get communityRulesAccept;

  /// No description provided for @mutoAddContacts.
  ///
  /// In en, this message translates to:
  /// **'Add contacts'**
  String get mutoAddContacts;

  /// No description provided for @mutoContactCalls.
  ///
  /// In en, this message translates to:
  /// **'Calls'**
  String get mutoContactCalls;

  /// No description provided for @mutoContactEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get mutoContactEmail;

  /// No description provided for @mutoBlockedSellers.
  ///
  /// In en, this message translates to:
  /// **'Blocked sellers'**
  String get mutoBlockedSellers;

  /// No description provided for @mutoContactsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your contacts.'**
  String get mutoContactsLoadFailed;

  /// No description provided for @mutoContactsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Try again.'**
  String get mutoContactsSaveFailed;

  /// No description provided for @termsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get termsTitle;

  /// No description provided for @termsIntro.
  ///
  /// In en, this message translates to:
  /// **'NUmer has zero tolerance for objectionable or abusive content.'**
  String get termsIntro;

  /// No description provided for @termsRuleContent.
  ///
  /// In en, this message translates to:
  /// **'Do not post anything offensive, hateful, harassing, sexual, violent or illegal.'**
  String get termsRuleContent;

  /// No description provided for @termsRuleMarketplace.
  ///
  /// In en, this message translates to:
  /// **'In Marketplace you can report a listing and block its seller.'**
  String get termsRuleMarketplace;

  /// No description provided for @termsRuleGroups.
  ///
  /// In en, this message translates to:
  /// **'To complain about a group, email {email}.'**
  String termsRuleGroups(String email);

  /// No description provided for @termsRuleEnforcement.
  ///
  /// In en, this message translates to:
  /// **'Content that breaks the rules is removed, and accounts can be suspended.'**
  String get termsRuleEnforcement;

  /// No description provided for @termsAgreement.
  ///
  /// In en, this message translates to:
  /// **'By accepting, you agree to the terms of use and the privacy policy.'**
  String get termsAgreement;

  /// No description provided for @termsReadFull.
  ///
  /// In en, this message translates to:
  /// **'Full terms of use'**
  String get termsReadFull;

  /// No description provided for @termsAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get termsAccept;

  /// No description provided for @termsAcceptFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save your answer. Try again.'**
  String get termsAcceptFailed;

  /// No description provided for @courseCredits.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get courseCredits;

  /// No description provided for @creditsFewer.
  ///
  /// In en, this message translates to:
  /// **'Fewer credits'**
  String get creditsFewer;

  /// No description provided for @creditsMore.
  ///
  /// In en, this message translates to:
  /// **'More credits'**
  String get creditsMore;

  /// No description provided for @durationUnderMinute.
  ///
  /// In en, this message translates to:
  /// **'< 1 min'**
  String get durationUnderMinute;

  /// No description provided for @courseColorName.
  ///
  /// In en, this message translates to:
  /// **'{color, select, red{Red} orange{Orange} yellow{Yellow} green{Green} blue{Blue} indigo{Indigo} violet{Violet} lime{Lime} teal{Teal} cyan{Cyan} brown{Brown} magenta{Magenta} pink{Pink} other{}}'**
  String courseColorName(String color);

  /// No description provided for @sessionSpan.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String sessionSpan(String start, String end);

  /// No description provided for @inviteFriends.
  ///
  /// In en, this message translates to:
  /// **'Invite friends'**
  String get inviteFriends;

  /// No description provided for @inviteShare.
  ///
  /// In en, this message translates to:
  /// **'Share link'**
  String get inviteShare;

  /// No description provided for @inviteWorksFor.
  ///
  /// In en, this message translates to:
  /// **'Link works for'**
  String get inviteWorksFor;

  /// No description provided for @inviteDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} day} other{{count} days}}'**
  String inviteDays(int count);

  /// No description provided for @inviteAlways.
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get inviteAlways;

  /// No description provided for @inviteUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {time}'**
  String inviteUntil(String time);

  /// No description provided for @inviteNoEnd.
  ///
  /// In en, this message translates to:
  /// **'Until you replace it'**
  String get inviteNoEnd;

  /// No description provided for @inviteReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace link'**
  String get inviteReplace;

  /// No description provided for @inviteReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace link?'**
  String get inviteReplaceTitle;

  /// No description provided for @inviteReplaceBody.
  ///
  /// In en, this message translates to:
  /// **'The old link and code stop working. Members stay.'**
  String get inviteReplaceBody;

  /// No description provided for @inviteReplaceVerb.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get inviteReplaceVerb;

  /// No description provided for @inviteLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the link.'**
  String get inviteLoadFailed;

  /// No description provided for @inviteChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not change the link. Try again.'**
  String get inviteChangeFailed;

  /// No description provided for @inviteGone.
  ///
  /// In en, this message translates to:
  /// **'This link no longer works'**
  String get inviteGone;

  /// No description provided for @inviteGoneNote.
  ///
  /// In en, this message translates to:
  /// **'Ask your friend for a new one.'**
  String get inviteGoneNote;

  /// No description provided for @inviteTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts today'**
  String get inviteTooMany;

  /// No description provided for @inviteTooManyNote.
  ///
  /// In en, this message translates to:
  /// **'Open the link again tomorrow.'**
  String get inviteTooManyNote;

  /// No description provided for @inviteOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the invite'**
  String get inviteOpenFailed;

  /// No description provided for @inviteOpenFailedNote.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get inviteOpenFailedNote;

  /// No description provided for @inviteOpenGroup.
  ///
  /// In en, this message translates to:
  /// **'Open group'**
  String get inviteOpenGroup;

  /// No description provided for @inviteAlreadyIn.
  ///
  /// In en, this message translates to:
  /// **'You are already in this group'**
  String get inviteAlreadyIn;

  /// No description provided for @inviteShows.
  ///
  /// In en, this message translates to:
  /// **'Members will see your profile, courses and study time.'**
  String get inviteShows;

  /// No description provided for @inviteSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to open your invite'**
  String get inviteSignIn;

  /// No description provided for @publicGroup.
  ///
  /// In en, this message translates to:
  /// **'Public group'**
  String get publicGroup;

  /// No description provided for @privateGroup.
  ///
  /// In en, this message translates to:
  /// **'Private group'**
  String get privateGroup;

  /// No description provided for @removeMemberInvite.
  ///
  /// In en, this message translates to:
  /// **'The invite link will be replaced.'**
  String get removeMemberInvite;

  /// No description provided for @leavePublicGroupMessage.
  ///
  /// In en, this message translates to:
  /// **'You can join again at any time.'**
  String get leavePublicGroupMessage;

  /// No description provided for @leavePrivateGroupMessage.
  ///
  /// In en, this message translates to:
  /// **'You will need an invite to come back.'**
  String get leavePrivateGroupMessage;

  /// No description provided for @groupDeleted.
  ///
  /// In en, this message translates to:
  /// **'Group deleted'**
  String get groupDeleted;

  /// No description provided for @courseCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get courseCompleted;

  /// No description provided for @courseCompletedWith.
  ///
  /// In en, this message translates to:
  /// **'Completed, {percent}%'**
  String courseCompletedWith(String percent);

  /// No description provided for @courseInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get courseInProgress;

  /// No description provided for @courseNoGrade.
  ///
  /// In en, this message translates to:
  /// **'No grade'**
  String get courseNoGrade;

  /// No description provided for @courseGrade.
  ///
  /// In en, this message translates to:
  /// **'Grade'**
  String get courseGrade;

  /// No description provided for @courseChangeGrade.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get courseChangeGrade;

  /// No description provided for @courseRemoveGrade.
  ///
  /// In en, this message translates to:
  /// **'Remove grade'**
  String get courseRemoveGrade;

  /// No description provided for @courseCreditsFirst.
  ///
  /// In en, this message translates to:
  /// **'Add credits first'**
  String get courseCreditsFirst;

  /// No description provided for @gradesSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the grade.'**
  String get gradesSaveFailed;

  /// No description provided for @gradesStillSyncing.
  ///
  /// In en, this message translates to:
  /// **'Still syncing, try again in a moment.'**
  String get gradesStillSyncing;

  /// No description provided for @addTimeDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get addTimeDate;

  /// No description provided for @semesterFall.
  ///
  /// In en, this message translates to:
  /// **'Fall {year}'**
  String semesterFall(String year);

  /// No description provided for @semesterSpring.
  ///
  /// In en, this message translates to:
  /// **'Spring {year}'**
  String semesterSpring(String year);

  /// No description provided for @semesterSummer.
  ///
  /// In en, this message translates to:
  /// **'Summer {year}'**
  String semesterSummer(String year);

  /// No description provided for @addTimeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the time.'**
  String get addTimeFailed;

  /// No description provided for @semesterAdd.
  ///
  /// In en, this message translates to:
  /// **'Add semester'**
  String get semesterAdd;

  /// No description provided for @semesterRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove semester'**
  String get semesterRemove;

  /// No description provided for @semesterRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{It has no courses.} =1{Its course goes with it, with grades and study time.} other{Its {count} courses go with it, with grades and study time.}}'**
  String semesterRemoveBody(int count);

  /// No description provided for @seasonSpring.
  ///
  /// In en, this message translates to:
  /// **'Spring'**
  String get seasonSpring;

  /// No description provided for @seasonSummer.
  ///
  /// In en, this message translates to:
  /// **'Summer'**
  String get seasonSummer;

  /// No description provided for @seasonFall.
  ///
  /// In en, this message translates to:
  /// **'Fall'**
  String get seasonFall;

  /// No description provided for @courseFinalGrade.
  ///
  /// In en, this message translates to:
  /// **'Final grade'**
  String get courseFinalGrade;

  /// No description provided for @syllabusTitle.
  ///
  /// In en, this message translates to:
  /// **'Syllabus'**
  String get syllabusTitle;

  /// No description provided for @syllabusChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose syllabus'**
  String get syllabusChoose;

  /// No description provided for @syllabusNotice.
  ///
  /// In en, this message translates to:
  /// **'An AI model outside NUmer reads the text of the file. PDF or Word, up to 4 MB.'**
  String get syllabusNotice;

  /// No description provided for @syllabusFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get syllabusFile;

  /// No description provided for @syllabusOtherFile.
  ///
  /// In en, this message translates to:
  /// **'Another file'**
  String get syllabusOtherFile;

  /// No description provided for @syllabusWrongType.
  ///
  /// In en, this message translates to:
  /// **'Only PDF and Word files'**
  String get syllabusWrongType;

  /// No description provided for @syllabusTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is larger than 4 MB'**
  String get syllabusTooLarge;

  /// No description provided for @syllabusLocked.
  ///
  /// In en, this message translates to:
  /// **'The file has a password'**
  String get syllabusLocked;

  /// No description provided for @syllabusNoText.
  ///
  /// In en, this message translates to:
  /// **'No readable text in this file'**
  String get syllabusNoText;

  /// No description provided for @syllabusNothingFound.
  ///
  /// In en, this message translates to:
  /// **'No assignments found'**
  String get syllabusNothingFound;

  /// No description provided for @syllabusLimit.
  ///
  /// In en, this message translates to:
  /// **'Too many files, try again later'**
  String get syllabusLimit;

  /// No description provided for @syllabusDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'Daily limit reached, try again tomorrow'**
  String get syllabusDailyLimit;

  /// No description provided for @syllabusCampusOnly.
  ///
  /// In en, this message translates to:
  /// **'Only for university accounts'**
  String get syllabusCampusOnly;

  /// No description provided for @syllabusUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available right now'**
  String get syllabusUnavailable;

  /// No description provided for @syllabusOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get syllabusOffline;

  /// No description provided for @workTitle.
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get workTitle;

  /// No description provided for @workItem.
  ///
  /// In en, this message translates to:
  /// **'Assignment'**
  String get workItem;

  /// No description provided for @workAdd.
  ///
  /// In en, this message translates to:
  /// **'Add assignment'**
  String get workAdd;

  /// No description provided for @workByHand.
  ///
  /// In en, this message translates to:
  /// **'By hand'**
  String get workByHand;

  /// No description provided for @workName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get workName;

  /// No description provided for @workWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight, %'**
  String get workWeight;

  /// No description provided for @workScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get workScore;

  /// No description provided for @workMaximum.
  ///
  /// In en, this message translates to:
  /// **'Out of'**
  String get workMaximum;

  /// No description provided for @workSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the assignments.'**
  String get workSaveFailed;

  /// No description provided for @workPercent.
  ///
  /// In en, this message translates to:
  /// **'{weight}%'**
  String workPercent(String weight);

  /// No description provided for @workFree.
  ///
  /// In en, this message translates to:
  /// **'{weight}% left'**
  String workFree(String weight);

  /// No description provided for @workTotal.
  ///
  /// In en, this message translates to:
  /// **'{weight}% in total'**
  String workTotal(String weight);

  /// No description provided for @workMarked.
  ///
  /// In en, this message translates to:
  /// **'{percent}%, {weight}% marked'**
  String workMarked(String percent, String weight);

  /// No description provided for @settingsAllOn.
  ///
  /// In en, this message translates to:
  /// **'All on'**
  String get settingsAllOn;

  /// No description provided for @signOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutTitle;

  /// No description provided for @signOutBody.
  ///
  /// In en, this message translates to:
  /// **'Your data stays in your account.'**
  String get signOutBody;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Your sessions, courses, grades, habits, listings and bookings are deleted for good. A group you own goes to another admin or member.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountHold.
  ///
  /// In en, this message translates to:
  /// **'Hold to delete'**
  String get deleteAccountHold;

  /// No description provided for @deleteAccountContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get deleteAccountContinue;

  /// No description provided for @deleteAccountPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get deleteAccountPassword;

  /// No description provided for @settingsCountOn.
  ///
  /// In en, this message translates to:
  /// **'{count} on'**
  String settingsCountOn(int count);

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @findGroupHint.
  ///
  /// In en, this message translates to:
  /// **'Group name or invite link'**
  String get findGroupHint;

  /// No description provided for @habitDaysDone.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, one{{done} of {total} day} other{{done} of {total} days}}'**
  String habitDaysDone(int done, int total);

  /// No description provided for @generateAvatar.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get generateAvatar;

  /// No description provided for @moduleRoomsTitle.
  ///
  /// In en, this message translates to:
  /// **'Classrooms'**
  String get moduleRoomsTitle;

  /// No description provided for @moduleRoomsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Where there are no classes now'**
  String get moduleRoomsSubtitle;

  /// No description provided for @roomsNow.
  ///
  /// In en, this message translates to:
  /// **'No classes now'**
  String get roomsNow;

  /// No description provided for @roomsQuietUntil.
  ///
  /// In en, this message translates to:
  /// **'No classes until {time}'**
  String roomsQuietUntil(String time);

  /// No description provided for @roomsQuietLater.
  ///
  /// In en, this message translates to:
  /// **'No more classes'**
  String get roomsQuietLater;

  /// No description provided for @roomsBusyUntil.
  ///
  /// In en, this message translates to:
  /// **'Class until {time}'**
  String roomsBusyUntil(String time);

  /// No description provided for @roomsSpan.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String roomsSpan(String from, String to);

  /// No description provided for @roomsSeats.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} seat} other{{count} seats}}'**
  String roomsSeats(int count);

  /// No description provided for @roomsBlock.
  ///
  /// In en, this message translates to:
  /// **'Block {name}'**
  String roomsBlock(String name);

  /// No description provided for @roomsHalls.
  ///
  /// In en, this message translates to:
  /// **'Halls'**
  String get roomsHalls;

  /// No description provided for @roomsLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get roomsLibrary;

  /// No description provided for @roomsLibraryOne.
  ///
  /// In en, this message translates to:
  /// **'For one person'**
  String get roomsLibraryOne;

  /// No description provided for @roomsLibraryGroup.
  ///
  /// In en, this message translates to:
  /// **'For a group'**
  String get roomsLibraryGroup;

  /// No description provided for @roomsLibraryOnePlace.
  ///
  /// In en, this message translates to:
  /// **'Block 5E, floor 4'**
  String get roomsLibraryOnePlace;

  /// No description provided for @roomsLibraryGroupPlace.
  ///
  /// In en, this message translates to:
  /// **'Block 5E, up to 6 people'**
  String get roomsLibraryGroupPlace;

  /// No description provided for @roomsLibraryNote.
  ///
  /// In en, this message translates to:
  /// **'The library site shows free times and books at once.'**
  String get roomsLibraryNote;

  /// No description provided for @roomsSource.
  ///
  /// In en, this message translates to:
  /// **'From the timetable of {date}. A room may be booked.'**
  String roomsSource(String date);

  /// No description provided for @roomsSourceOld.
  ///
  /// In en, this message translates to:
  /// **'The timetable is from {date} and may have changed. A room may be booked.'**
  String roomsSourceOld(String date);

  /// No description provided for @roomsNoClassesUntil.
  ///
  /// In en, this message translates to:
  /// **'No classes until {date}'**
  String roomsNoClassesUntil(String date);

  /// No description provided for @roomsExams.
  ///
  /// In en, this message translates to:
  /// **'Exams are on, so the timetable does not show which rooms are taken'**
  String get roomsExams;

  /// No description provided for @roomsShowDay.
  ///
  /// In en, this message translates to:
  /// **'Whole day'**
  String get roomsShowDay;

  /// No description provided for @roomsShowNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get roomsShowNow;

  /// No description provided for @roomsDayBefore.
  ///
  /// In en, this message translates to:
  /// **'Day before'**
  String get roomsDayBefore;

  /// No description provided for @roomsDayAfter.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get roomsDayAfter;

  /// No description provided for @roomsLegend.
  ///
  /// In en, this message translates to:
  /// **'Filled time has no classes.'**
  String get roomsLegend;

  /// No description provided for @roomsQuiet.
  ///
  /// In en, this message translates to:
  /// **'No classes'**
  String get roomsQuiet;

  /// No description provided for @roomsNoTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'No time without classes left'**
  String get roomsNoTimeLeft;

  /// No description provided for @roomsNotOnPortal.
  ///
  /// In en, this message translates to:
  /// **'Students cannot book this room on the portal.'**
  String get roomsNotOnPortal;

  /// No description provided for @roomsOpenPortal.
  ///
  /// In en, this message translates to:
  /// **'Open portal'**
  String get roomsOpenPortal;

  /// No description provided for @roomsOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the site. Try again.'**
  String get roomsOpenFailed;

  /// No description provided for @roomsNotBookable.
  ///
  /// In en, this message translates to:
  /// **'not for booking'**
  String get roomsNotBookable;

  /// No description provided for @roomsPortalOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the portal shows when these are free'**
  String get roomsPortalOnly;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @timerDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Timer finished'**
  String get timerDoneTitle;

  /// No description provided for @timerDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Time for {course} is saved'**
  String timerDoneBody(String course);

  /// No description provided for @stopwatchDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Stopwatch stopped'**
  String get stopwatchDoneTitle;

  /// No description provided for @stopwatchDoneBody.
  ///
  /// In en, this message translates to:
  /// **'{course} reached the 3 hour limit'**
  String stopwatchDoneBody(String course);

  /// No description provided for @goalDayReached.
  ///
  /// In en, this message translates to:
  /// **'Daily goal reached'**
  String get goalDayReached;

  /// No description provided for @goalWeekReached.
  ///
  /// In en, this message translates to:
  /// **'Weekly goal reached'**
  String get goalWeekReached;

  /// No description provided for @timerRunning.
  ///
  /// In en, this message translates to:
  /// **'Timer running'**
  String get timerRunning;

  /// No description provided for @sessionRunning.
  ///
  /// In en, this message translates to:
  /// **'Session running'**
  String get sessionRunning;

  /// No description provided for @sessionPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get sessionPaused;

  /// No description provided for @pomodoroBreakNow.
  ///
  /// In en, this message translates to:
  /// **'Time for a break'**
  String get pomodoroBreakNow;

  /// No description provided for @pomodoroLongBreakNow.
  ///
  /// In en, this message translates to:
  /// **'Time for a long break'**
  String get pomodoroLongBreakNow;

  /// No description provided for @pomodoroWorkNow.
  ///
  /// In en, this message translates to:
  /// **'Break is over'**
  String get pomodoroWorkNow;

  /// No description provided for @pomodoroDone.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro finished'**
  String get pomodoroDone;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @notificationsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Off in the phone\'s settings'**
  String get notificationsBlocked;

  /// No description provided for @moduleScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get moduleScheduleTitle;

  /// No description provided for @moduleScheduleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your classes by day and week'**
  String get moduleScheduleSubtitle;

  /// No description provided for @scheduleNoClasses.
  ///
  /// In en, this message translates to:
  /// **'No classes'**
  String get scheduleNoClasses;

  /// No description provided for @scheduleExams.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get scheduleExams;

  /// No description provided for @scheduleNoTerm.
  ///
  /// In en, this message translates to:
  /// **'No timetable yet'**
  String get scheduleNoTerm;

  /// No description provided for @scheduleChooseTerm.
  ///
  /// In en, this message translates to:
  /// **'Choose a semester'**
  String get scheduleChooseTerm;

  /// No description provided for @scheduleLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the timetable'**
  String get scheduleLoadError;

  /// No description provided for @scheduleAddPlan.
  ///
  /// In en, this message translates to:
  /// **'New schedule'**
  String get scheduleAddPlan;

  /// No description provided for @scheduleDeletePlan.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String scheduleDeletePlan(String name);

  /// No description provided for @scheduleLost.
  ///
  /// In en, this message translates to:
  /// **'Missing from the timetable: {codes}'**
  String scheduleLost(String codes);

  /// No description provided for @scheduleChooseAgain.
  ///
  /// In en, this message translates to:
  /// **'Choose again: {codes}'**
  String scheduleChooseAgain(String codes);

  /// No description provided for @scheduleChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed: {codes}'**
  String scheduleChanged(String codes);

  /// No description provided for @scheduleChanges.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get scheduleChanges;

  /// No description provided for @scheduleBefore.
  ///
  /// In en, this message translates to:
  /// **'Before: {hours}'**
  String scheduleBefore(String hours);

  /// No description provided for @scheduleNoTime.
  ///
  /// In en, this message translates to:
  /// **'No fixed time'**
  String get scheduleNoTime;

  /// No description provided for @scheduleOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get scheduleOnline;

  /// No description provided for @classLecture.
  ///
  /// In en, this message translates to:
  /// **'Lecture'**
  String get classLecture;

  /// No description provided for @classLab.
  ///
  /// In en, this message translates to:
  /// **'Lab'**
  String get classLab;

  /// No description provided for @classSeminar.
  ///
  /// In en, this message translates to:
  /// **'Seminar'**
  String get classSeminar;

  /// No description provided for @classRecitation.
  ///
  /// In en, this message translates to:
  /// **'Recitation'**
  String get classRecitation;

  /// No description provided for @classInternship.
  ///
  /// In en, this message translates to:
  /// **'Internship'**
  String get classInternship;

  /// No description provided for @classIndependent.
  ///
  /// In en, this message translates to:
  /// **'Independent study'**
  String get classIndependent;

  /// No description provided for @classTutorial.
  ///
  /// In en, this message translates to:
  /// **'Tutorial'**
  String get classTutorial;

  /// No description provided for @classWorkshop.
  ///
  /// In en, this message translates to:
  /// **'Workshop'**
  String get classWorkshop;

  /// No description provided for @classThesis.
  ///
  /// In en, this message translates to:
  /// **'Thesis'**
  String get classThesis;

  /// No description provided for @classSeatsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} seat left} other{{count} seats left}}'**
  String classSeatsLeft(int count);

  /// No description provided for @classFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get classFull;

  /// No description provided for @classChange.
  ///
  /// In en, this message translates to:
  /// **'Change the time'**
  String get classChange;

  /// No description provided for @courseSearch.
  ///
  /// In en, this message translates to:
  /// **'Course or teacher'**
  String get courseSearch;

  /// No description provided for @courseSearchNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get courseSearchNothing;

  /// No description provided for @courseRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove the course'**
  String get courseRemove;

  /// No description provided for @courseRequirementsUnknown.
  ///
  /// In en, this message translates to:
  /// **'Course requirements are unknown'**
  String get courseRequirementsUnknown;

  /// No description provided for @courseBefore.
  ///
  /// In en, this message translates to:
  /// **'Before it'**
  String get courseBefore;

  /// No description provided for @courseTogether.
  ///
  /// In en, this message translates to:
  /// **'Together with it'**
  String get courseTogether;

  /// No description provided for @courseAnyOf.
  ///
  /// In en, this message translates to:
  /// **'One of these'**
  String get courseAnyOf;

  /// No description provided for @courseGradeFrom.
  ///
  /// In en, this message translates to:
  /// **'{grade} or higher'**
  String courseGradeFrom(String grade);

  /// No description provided for @courseInstead.
  ///
  /// In en, this message translates to:
  /// **'Not after'**
  String get courseInstead;

  /// No description provided for @coursePriorities.
  ///
  /// In en, this message translates to:
  /// **'Who registers first'**
  String get coursePriorities;

  /// No description provided for @courseGone.
  ///
  /// In en, this message translates to:
  /// **'Not in the timetable any more'**
  String get courseGone;

  /// No description provided for @scheduleOld.
  ///
  /// In en, this message translates to:
  /// **'The timetable is from {date}, times and seats may have changed'**
  String scheduleOld(String date);

  /// No description provided for @courseList.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get courseList;

  /// No description provided for @buildTitle.
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get buildTitle;

  /// No description provided for @buildFewerDays.
  ///
  /// In en, this message translates to:
  /// **'Fewer days'**
  String get buildFewerDays;

  /// No description provided for @buildLaterStart.
  ///
  /// In en, this message translates to:
  /// **'Later start'**
  String get buildLaterStart;

  /// No description provided for @buildFewerGaps.
  ///
  /// In en, this message translates to:
  /// **'Fewer gaps'**
  String get buildFewerGaps;

  /// No description provided for @buildWeekOf.
  ///
  /// In en, this message translates to:
  /// **'{at} of {count}'**
  String buildWeekOf(int at, int count);

  /// No description provided for @buildWeekBefore.
  ///
  /// In en, this message translates to:
  /// **'Week before'**
  String get buildWeekBefore;

  /// No description provided for @buildWeekAfter.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get buildWeekAfter;

  /// No description provided for @buildNoWeek.
  ///
  /// In en, this message translates to:
  /// **'No week fits'**
  String get buildNoWeek;

  /// No description provided for @buildNoWeekWith.
  ///
  /// In en, this message translates to:
  /// **'No week fits with {codes}'**
  String buildNoWeekWith(String codes);

  /// No description provided for @buildFull.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} full class} other{{count} full classes}}'**
  String buildFull(int count);

  /// No description provided for @buildSectionBefore.
  ///
  /// In en, this message translates to:
  /// **'Section before'**
  String get buildSectionBefore;

  /// No description provided for @buildSectionAfter.
  ///
  /// In en, this message translates to:
  /// **'Next section'**
  String get buildSectionAfter;

  /// No description provided for @buildMoveHere.
  ///
  /// In en, this message translates to:
  /// **'Move to {time}'**
  String buildMoveHere(String time);

  /// No description provided for @tourRingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your whole day'**
  String get tourRingsTitle;

  /// No description provided for @tourRingsBody.
  ///
  /// In en, this message translates to:
  /// **'Habits, study time and plans, one look'**
  String get tourRingsBody;

  /// No description provided for @tourHabitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep it going'**
  String get tourHabitsTitle;

  /// No description provided for @tourHabitsBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the ring when it’s done'**
  String get tourHabitsBody;

  /// No description provided for @tourStudyTitle.
  ///
  /// In en, this message translates to:
  /// **'GPA counts itself'**
  String get tourStudyTitle;

  /// No description provided for @tourStudyBody.
  ///
  /// In en, this message translates to:
  /// **'Run the timer, drop in your grades'**
  String get tourStudyBody;

  /// No description provided for @tourGroupsTitle.
  ///
  /// In en, this message translates to:
  /// **'Outstudy your friends'**
  String get tourGroupsTitle;

  /// No description provided for @tourGroupsBody.
  ///
  /// In en, this message translates to:
  /// **'Every hour you study moves you up'**
  String get tourGroupsBody;

  /// No description provided for @tourCampusTitle.
  ///
  /// In en, this message translates to:
  /// **'Campus in pocket'**
  String get tourCampusTitle;

  /// No description provided for @tourCampusBody.
  ///
  /// In en, this message translates to:
  /// **'Events, market, piano and your classes'**
  String get tourCampusBody;

  /// No description provided for @tourPianoTitle.
  ///
  /// In en, this message translates to:
  /// **'Grab the piano'**
  String get tourPianoTitle;

  /// No description provided for @tourPianoBody.
  ///
  /// In en, this message translates to:
  /// **'Pick a free hour and it\'s yours'**
  String get tourPianoBody;

  /// No description provided for @tourRead.
  ///
  /// In en, this message translates to:
  /// **'Read 20 pages'**
  String get tourRead;

  /// No description provided for @tourWater.
  ///
  /// In en, this message translates to:
  /// **'Drink water'**
  String get tourWater;

  /// No description provided for @tourRun.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get tourRun;

  /// No description provided for @tourConcert.
  ///
  /// In en, this message translates to:
  /// **'Acoustic evening'**
  String get tourConcert;

  /// No description provided for @tourSquad.
  ///
  /// In en, this message translates to:
  /// **'Study squad'**
  String get tourSquad;

  /// No description provided for @tourDaniyar.
  ///
  /// In en, this message translates to:
  /// **'Daniyar'**
  String get tourDaniyar;

  /// No description provided for @tourMadi.
  ///
  /// In en, this message translates to:
  /// **'Madi'**
  String get tourMadi;

  /// No description provided for @tourStudent.
  ///
  /// In en, this message translates to:
  /// **'Aruzhan'**
  String get tourStudent;

  /// No description provided for @tourAmina.
  ///
  /// In en, this message translates to:
  /// **'Amina'**
  String get tourAmina;

  /// No description provided for @tourWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Plans and study time'**
  String get tourWeekTitle;

  /// No description provided for @tourWeekBody.
  ///
  /// In en, this message translates to:
  /// **'See what’s next and how much you studied this week'**
  String get tourWeekBody;

  /// No description provided for @tourStreakTitle.
  ///
  /// In en, this message translates to:
  /// **'Your streak'**
  String get tourStreakTitle;

  /// No description provided for @tourStreakBody.
  ///
  /// In en, this message translates to:
  /// **'Come every day and it grows'**
  String get tourStreakBody;

  /// No description provided for @tourHabitDone.
  ///
  /// In en, this message translates to:
  /// **'One habit done for today'**
  String get tourHabitDone;

  /// No description provided for @tourStudyWithoutGpa.
  ///
  /// In en, this message translates to:
  /// **'Keep your courses and study time together'**
  String get tourStudyWithoutGpa;

  /// No description provided for @tourEventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Find an event'**
  String get tourEventsTitle;

  /// No description provided for @tourEventsBody.
  ///
  /// In en, this message translates to:
  /// **'Pick a day and open what interests you'**
  String get tourEventsBody;

  /// No description provided for @tourMarketTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy and sell on campus'**
  String get tourMarketTitle;

  /// No description provided for @tourMarketBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart to save a listing'**
  String get tourMarketBody;

  /// No description provided for @tourRoomsTitle.
  ///
  /// In en, this message translates to:
  /// **'Find a free classroom'**
  String get tourRoomsTitle;

  /// No description provided for @tourRoomsBody.
  ///
  /// In en, this message translates to:
  /// **'See which rooms are free now or later'**
  String get tourRoomsBody;

  /// No description provided for @tourScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Build your week'**
  String get tourScheduleTitle;

  /// No description provided for @tourScheduleBody.
  ///
  /// In en, this message translates to:
  /// **'Move a class, turn the weeks, keep as many schedules as you like'**
  String get tourScheduleBody;

  /// No description provided for @tourSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get tourSettingsTitle;

  /// No description provided for @tourSettingsBody.
  ///
  /// In en, this message translates to:
  /// **'Open your avatar to change the app’s colours'**
  String get tourSettingsBody;

  /// No description provided for @tourGames.
  ///
  /// In en, this message translates to:
  /// **'Board game night'**
  String get tourGames;

  /// No description provided for @tourWinterRun.
  ///
  /// In en, this message translates to:
  /// **'Winter run'**
  String get tourWinterRun;

  /// No description provided for @tourAtrium.
  ///
  /// In en, this message translates to:
  /// **'Main atrium'**
  String get tourAtrium;

  /// No description provided for @tourLounge.
  ///
  /// In en, this message translates to:
  /// **'Student lounge'**
  String get tourLounge;

  /// No description provided for @tourCenter.
  ///
  /// In en, this message translates to:
  /// **'Sports centre'**
  String get tourCenter;

  /// No description provided for @tourLamp.
  ///
  /// In en, this message translates to:
  /// **'Desk lamp'**
  String get tourLamp;

  /// No description provided for @tourBike.
  ///
  /// In en, this message translates to:
  /// **'City bike'**
  String get tourBike;

  /// No description provided for @tourBook.
  ///
  /// In en, this message translates to:
  /// **'Calculus textbook'**
  String get tourBook;

  /// No description provided for @tourKettle.
  ///
  /// In en, this message translates to:
  /// **'Electric kettle'**
  String get tourKettle;

  /// No description provided for @tourHeadphones.
  ///
  /// In en, this message translates to:
  /// **'Headphones'**
  String get tourHeadphones;

  /// No description provided for @tourFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get tourFinish;

  /// No description provided for @tourNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tourNext;

  /// No description provided for @tourPrevious.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get tourPrevious;

  /// No description provided for @tourOriginalAccent.
  ///
  /// In en, this message translates to:
  /// **'Original accent'**
  String get tourOriginalAccent;

  /// No description provided for @tourStep.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String tourStep(int step, int total);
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
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'kk':
      return AppLocalizationsKk();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
