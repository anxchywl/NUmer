import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth, User;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradus_feature/gradus_feature.dart' as gradus;
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/data/storage.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import '../gradus/grades_screen_fakes.dart';
import '../home/home_fakes.dart';

export '../gradus/grades_screen_fakes.dart' show FakeGrades, gradedCourse;

// reads its figures from the real storage, as the app state does
class StudyState extends FakeState {
  StudyState({required super.courses, super.goals = ProgressView.week});

  @override
  HomeSummaryRange homeSummaryRange = HomeSummaryRange.today;
  @override
  bool quickNotesEnabled = true;
  @override
  bool isHydrated = true;

  final added = <Course>[];
  final updated = <Course>[];
  final removed = <String>[];
  final reorders = <(int, int)>[];
  final deletedSessions = <String>[];
  final notes = <String, String>{};
  final hours = <String, double>{};
  int reads = 0;

  void change(VoidCallback edit) {
    edit();
    notifyListeners();
  }

  @override
  double? goalHoursForCourse(String id) => hours[id];

  @override
  Future<void> setCourseGoalHours(
    String id,
    double? value, {
    bool notify = true,
  }) async => change(() => hours[id] = value!);

  @override
  int todaySecondsFor(String id) => studiedSeconds;

  @override
  String homeSummaryLabel(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return homeSummaryRange == HomeSummaryRange.today
        ? l10n.studiedToday
        : l10n.studiedThisWeek;
  }

  @override
  (DateTime, DateTime) homeSummaryBoundsNow() {
    final now = DateTime.now();
    return (
      DateTime(now.year, now.month, now.day),
      DateTime(now.year, now.month, now.day + 1),
    );
  }

  @override
  Future<Map<String, int>> secondsByCourseBetween(
    DateTime startLocal,
    DateTime endLocal,
  ) {
    reads++;
    return Storage.secondsByCourseBetween(startLocal, endLocal);
  }

  @override
  Future<void> addCourse(Course c) async {
    added.add(c);
    change(() => courses = [...courses, c]);
  }

  @override
  Future<void> updateCourse(Course updated) async {
    this.updated.add(updated);
    change(
      () => courses = [
        for (final course in courses)
          if (course.id == updated.id) updated else course,
      ],
    );
  }

  @override
  Future<void> removeCourse(String id) async {
    removed.add(id);
    change(
      () => courses = [
        for (final course in courses)
          if (course.id != id) course,
      ],
    );
  }

  @override
  Future<void> reorderCourses(int oldIndex, int newIndex) async {
    reorders.add((oldIndex, newIndex));
    final next = [...courses];
    final moved = next.removeAt(oldIndex);
    next.insert(newIndex > oldIndex ? newIndex - 1 : newIndex, moved);
    change(() => courses = next);
  }

  @override
  Future<void> saveSessionNotes({
    required String id,
    required String? notes,
  }) async => this.notes[id] = notes!;

  @override
  Future<void> deleteSession({
    required String id,
    required String courseId,
    required DateTime startLocal,
    required DateTime endLocal,
  }) async => deletedSessions.add(id);
}

class _Habits extends FakeHabits {
  @override
  Stream<void> get historyUpdates => const Stream.empty();

  @override
  Stream<List<Habit>> habitsStream(String userId) => Stream.value(const []);
}

class _SignedIn implements FirebaseAuth {
  @override
  User? get currentUser => FakeAuth().currentUser;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Config extends ChangeNotifier implements AppConfigService {
  _Config(this.hasGpa);

  final bool hasGpa;

  @override
  bool isModuleVisible(String moduleId, String uid) => hasGpa;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Course studyCourse(
  String id, {
  String? name,
  double? credits = 6,
  int color = 0xFF3B82F6,
}) => Course(
  id: id,
  name: name ?? id,
  day: 'Mon',
  start: '09:00',
  end: '10:00',
  colorValue: color,
  credits: credits,
);

DateTime daysAgo(int days, [int hour = 13, int minute = 10]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - days, hour, minute);
}

Future<void> addStudy(
  WidgetTester tester,
  String courseId,
  DateTime start, {
  int minutes = 30,
}) => tester.runAsync(
  () => Storage.addSession(
    courseId: courseId,
    startLocal: start,
    endLocal: start.add(Duration(minutes: minutes)),
    kind: 'manual',
  ),
);

FakeGrades noGrades() =>
    FakeGrades(gradus.Transcript(semesters: const [], courses: const []));

// two semesters, the courses named by their ids
FakeGrades grades({
  List<gradus.Course> current = const [],
  List<gradus.Course> earlier = const [],
  double? goal,
}) => FakeGrades(
  gradus.Transcript(
    semesters: [
      gradus.Semester(id: 'spring', name: 'Spring 2026', position: 1),
      gradus.Semester(id: 'fall', name: 'Fall 2026', position: 2),
    ],
    courses: [...current, ...earlier],
  ),
  goal: goal,
);

Future<void> pumpStudy(
  WidgetTester tester,
  StudyState state,
  Widget home, {
  FakeGrades? grades,
  bool hasGpa = true,
  String language = 'en',
  Brightness brightness = Brightness.light,
  double textScale = 1,
  Size size = const Size(390, 844),
  List<NavigatorObserver> observers = const [],
}) async {
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = size * 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppState>.value(value: state),
        ChangeNotifierProvider<GradesStore>.value(value: grades ?? noGrades()),
        ChangeNotifierProvider<AuthController>(create: (_) => FakeAuth()),
        Provider<HabitService>(create: (_) => _Habits()),
        Provider<FirebaseAuth?>(create: (_) => _SignedIn()),
        ChangeNotifierProvider<AppConfigService>(
          create: (_) => _Config(hasGpa),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: NumerTheme.build(
          seed: const Color.fromARGB(255, 68, 138, 255),
          brightness: brightness,
        ).copyWith(platform: TargetPlatform.android),
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        navigatorObservers: observers,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
}
