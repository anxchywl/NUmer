import 'dart:async';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gradus_feature/gradus_feature.dart' as gradus;
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/l10n/app_localizations.dart';

const tourUid = 'tour-student';

// the place of the student among the people of the group
const _self = 2;

// a new cast each time the app starts, the student has one face everywhere
final _monsters = List.generate(4, (_) => generateAvatarIndex());
const tourHabitId = 'tour-reading';

mixin _SampleOnly {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class TourState extends ChangeNotifier with _SampleOnly implements AppState {
  TourState(this.accentColor);

  @override
  Color accentColor;

  @override
  Future<void> setAccentColor(Color color) async {
    if (accentColor == color) return;
    accentColor = color;
    notifyListeners();
  }

  void localize(AppLocalizations words, Color original) {
    profileName = words.tourStudent;
    userColorPresets = [
      (name: words.tourOriginalAccent, colorValue: original.toARGB32()),
    ];
  }

  @override
  String? profileName;
  @override
  int? get profileAvatarIndex => _monsters[_self];
  @override
  int? get profileAvatarColorValue => null;
  @override
  Uint8List? get profileAvatarImage => null;
  @override
  int streakCount = 12;

  void showStreak(int count) {
    if (streakCount == count) return;
    streakCount = count;
    notifyListeners();
  }

  @override
  final courses = [
    for (final (index, code) in [
      'MATH 162',
      'PHYS 161',
      'CSCI 151',
      'HST 100',
    ].indexed)
      Course(
        id: code,
        name: code,
        day: 'Mon',
        start: '09:00',
        end: '10:15',
        colorValue: courseColorChoices[[6, 3, 1, 4][index]].toARGB32(),
        credits: 6,
      ),
  ];

  @override
  bool get isHydrated => true;
  @override
  bool get isLoaded => true;
  @override
  bool get allowNudges => false;
  @override
  bool get sessionNotificationsEnabled => false;
  @override
  ThemeMode get themeMode => ThemeMode.system;
  @override
  WeekStart get weekStart => WeekStart.monday;
  @override
  ProgressView get progressView => ProgressView.week;
  @override
  bool get hasAnyActiveSession => false;
  @override
  Map<String, bool> get timerRunning => const {};
  @override
  Map<String, bool> get stopwatchRunning => const {};
  @override
  Map<String, bool> get pomodoroRunning => const {};
  @override
  List<({String name, int colorValue})> userColorPresets = const [];
  @override
  void refreshDay() {}
  @override
  double? goalHoursForCourse(String id) => 3;
  @override
  int todaySecondsFor(String id) => id == courses.first.id ? 4200 : 0;
  @override
  int todayTotalSeconds() => 4200;
  @override
  int minutesFor(String id) => id == courses.first.id ? 140 : 90;
  @override
  Future<List<Map<String, int>>> dailySeries(
    DateTime startLocal,
    int days,
  ) async {
    final now = DateTime.now();
    return [
      for (var index = 0; index < days; index++)
        _studied(
          DateTime(startLocal.year, startLocal.month, startLocal.day + index),
          now,
        ),
    ];
  }

  // the same weekdays every week, a little more in the last seven days
  Map<String, int> _studied(DateTime day, DateTime now) {
    if (day.isAfter(now)) return const {};
    final usual = [4500, 5400, 3600, 6500, 3100, 0, 5100][day.weekday - 1];
    final isRecent = now.difference(day).inDays < 7;
    return {
      courses[day.weekday % courses.length].id: isRecent ? usual + 1800 : usual,
    };
  }

  @override
  Future<Map<String, int>> secondsByCourseBetween(
    DateTime startLocal,
    DateTime endLocal,
  ) async => {for (final course in courses) course.id: 2700};
}

class TourAuth extends ChangeNotifier
    with _SampleOnly
    implements AuthController {
  @override
  User get currentUser => _TourUser();
  @override
  bool get isProfileReady => true;
  @override
  Map<String, dynamic>? get profile => null;
}

class _TourUser with _SampleOnly implements User {
  @override
  String get uid => tourUid;
  @override
  String? get displayName => null;
  @override
  String? get email => null;
}

class TourSync extends ChangeNotifier with _SampleOnly implements SyncService {
  @override
  SyncStatus get status => SyncStatus.upToDate;
  @override
  String? get lastError => null;
  @override
  bool get hasParkedRecords => false;
  @override
  void addAfterPullListener(Future<void> Function() listener) {}
  @override
  void removeAfterPullListener(Future<void> Function() listener) {}
}

class TourGrades extends ChangeNotifier
    with _SampleOnly
    implements GradesStore {
  TourGrades(List<Course> courses)
    : _overview = GradesOverview.of(
        gradus.Transcript(
          semesters: [
            gradus.Semester(id: 'tour-term', name: '2026', position: 1),
          ],
          courses: [
            for (final (index, course) in courses.indexed)
              gradus.Course(
                id: course.id,
                semesterId: 'tour-term',
                title: course.name,
                credits: course.credits!,
                grade: gradusScale.byLetter(['A', 'A-', 'A', 'IP'][index]),
              ),
          ],
        ),
      );
  final GradesOverview _overview;

  @override
  GradesOverview overview(String uid) => _overview;
}

class TourHabits with _SampleOnly implements HabitService {
  TourHabits(AppLocalizations words, DateTime now)
    : _habits = [
        for (final (index, name) in [
          words.tourRead,
          words.tourWater,
          words.tourRun,
        ].indexed)
          Habit(
            id: index == 0 ? tourHabitId : 'tour-habit-$index',
            name: name,
            color: courseColorChoices[[6, 4, 3][index]],
            iconCodePoint: [
              Icons.menu_book.codePoint,
              Icons.water_drop_outlined.codePoint,
              Icons.directions_run.codePoint,
            ][index],
            category: '',
            type: HabitType.yesNo,
            targetValue: 1,
            comparator: HabitComparator.atLeast,
            frequencyType: HabitFrequencyType.daily,
            startDate: now.subtract(const Duration(days: 20)),
            createdAt: now.subtract(const Duration(days: 20)),
            last7: {
              for (var day = index == 1 ? 0 : 1; day < 7 - index; day++)
                dateKey(now.subtract(Duration(days: day))): 1,
            },
          ),
      ];

  List<Habit> _habits;
  final _changes = StreamController<List<Habit>>.broadcast(sync: true);

  @override
  Stream<List<Habit>> habitsStream(String userId) => Stream.multi((stream) {
    stream.add(_habits);
    final subscription = _changes.stream.listen(stream.add);
    stream.onCancel = subscription.cancel;
  });

  @override
  Stream<List<Habit>> archivedHabitsStream(String userId) =>
      Stream.value(const []);

  @override
  Stream<void> get historyUpdates => const Stream.empty();

  @override
  Future<void> toggleCompletion({
    required String userId,
    required Habit habit,
    required DateTime date,
    required bool completed,
    double? value,
  }) async {
    final days = {...habit.last7};
    if (completed) {
      days[dateKey(date)] = value ?? 1;
    } else {
      days.remove(dateKey(date));
    }
    _habits = [
      for (final other in _habits)
        if (other.id == habit.id) other.copyWith(last7: days) else other,
    ];
    _changes.add(_habits);
  }

  void dispose() => unawaited(_changes.close());
}

class TourGroups with _SampleOnly implements GroupService {
  TourGroups(this.words, this.now);

  final AppLocalizations words;
  final DateTime now;
  static const _groupId = 'tour-group';

  @override
  Stream<List<GroupMembership>?> watchKnownMemberships(String userId) =>
      Stream.value([
        GroupMembership(
          groupId: _groupId,
          role: GroupRole.member,
          joinedAt: now.subtract(const Duration(days: 12)),
        ),
      ]);

  @override
  Stream<Group?> watchGroup(String groupId) => Stream.value(
    Group(
      id: _groupId,
      name: words.tourSquad,
      description: '',
      visibility: GroupVisibility.private,
      createdBy: 'tour-friend-0',
      createdAt: now.subtract(const Duration(days: 25)),
      updatedAt: now,
      memberCount: 4,
      rules: const GroupRules(nudges: false),
    ),
  );

  @override
  Stream<GroupStatistics> watchGroupStatistics(
    String groupId,
    StatisticsPeriod period,
  ) => Stream.value(
    GroupStatistics(
      groupId: groupId,
      periodStart: now.subtract(const Duration(days: 7)),
      periodEnd: now,
      members: [
        for (final (index, name) in [
          words.tourDaniyar,
          words.tourMadi,
          words.tourStudent,
          words.tourAmina,
        ].indexed)
          MemberStudyData(
            userId: index == _self ? tourUid : 'tour-friend-$index',
            name: name,
            avatarIndex: _monsters[index],
            avatarColorValue: 0,
            studyTimeSeconds: [11040, 9120, 8400, 6600][index],
            todayStudyTimeSeconds: [6600, 5100, 4200, 2700][index],
            monthStudyTimeSeconds: [33000, 27000, 23500, 18500][index],
            isLeader: index == 0,
            isCurrentUser: index == _self,
            dailyBreakdown: const [],
            allowsNudges: false,
          ),
      ],
    ),
  );

  @override
  Stream<DateTime?> watchNudgeCooldown({required String targetUserId}) =>
      const Stream.empty();
}
