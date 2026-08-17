import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/core/data/sync_service.dart';
import 'package:numer_app/features/habits/details/habit_week_card.dart';
import 'package:numer_app/features/habits/habit_dates.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/features/habits/widgets/habit_logging_sheet.dart';
import 'package:numer_app/features/history/history.dart';
import 'package:numer_app/features/stats/stats.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import '../features/home/home_fakes.dart';
import 'session_storage.dart';
import 'zone.dart';

class _Habits extends FakeHabits {
  @override
  Stream<void> get historyUpdates => const Stream.empty();

  @override
  Stream<List<Habit>> habitsStream(String userId) =>
      Stream.value([_timeHabit()]);

  @override
  Stream<List<Habit>> archivedHabitsStream(String userId) =>
      Stream.value(const []);
}

class _SignedIn implements FirebaseAuth {
  @override
  User? get currentUser => FakeAuth().currentUser;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _pump(WidgetTester tester, Widget home) async {
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppState>(
          create: (_) => FakeState(courses: [course('math', 'Math')]),
        ),
        ChangeNotifierProvider<AuthController>(create: (_) => FakeAuth()),
        ChangeNotifierProvider<SyncService>(create: (_) => FakeSync()),
        Provider<HabitService>(create: (_) => _Habits()),
        Provider<FirebaseAuth?>(create: (_) => _SignedIn()),
      ],
      child: MaterialApp(
        theme: NumerTheme.build(
          seed: Colors.indigo,
          brightness: Brightness.light,
        ),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Habit _timeHabit() => Habit(
  id: 'h',
  name: 'Study',
  color: Colors.blue,
  iconCodePoint: 0,
  category: 'Health',
  type: HabitType.time,
  targetValue: 3600,
  comparator: HabitComparator.atLeast,
  frequencyType: HabitFrequencyType.daily,
  connectedCourseIds: const ['math'],
  startDate: DateTime(2025),
  createdAt: DateTime(2025),
);

List<DateTime> _october(int from, int to) => [
  for (var day = from; day <= to; day++) DateTime(2026, 10, day),
];

// central europe moves the clock on 2026-03-29 and 2026-10-25
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('screens across a clock change', () {
    useSessionStorage();

    testWidgets('a bar of the statistics opens its own day', (tester) async {
      await tester.runAsync(() => study(DateTime(2026, 10, 25, 23, 15)));
      await _pump(
        tester,
        Scaffold(
          body: StudyStatistics(
            onOpenCourse: (_, _) {},
            clock: () => DateTime(2026, 10, 25, 23, 50),
          ),
        ),
      );

      await tester.tap(find.bySemanticsLabel(RegExp(r'25 Oct.*30 min')));
      await tester.pumpAndSettle();

      final history = tester.widget<HistoryScreen>(find.byType(HistoryScreen));
      expect(history.startLocal, DateTime(2026, 10, 25));
      expect(history.endLocal, DateTime(2026, 10, 26));
      expect(find.byType(SessionRow), findsOneWidget);
    });

    testWidgets('the logging sheet counts the last hour of the long day', (
      tester,
    ) async {
      await tester.runAsync(() => study(DateTime(2026, 10, 25, 23, 15)));

      await _pump(
        tester,
        Scaffold(
          body: HabitLoggingSheet(
            habit: _timeHabit(),
            date: DateTime(2026, 10, 25),
            userId: 'u1',
          ),
        ),
      );

      expect(find.textContaining('(50%)'), findsOneWidget);
    });

    for (final (week, arrow, label) in [
      (DateTime(2026, 3, 30), Icons.chevron_left_rounded, '23 Mar to 29 Mar'),
      (DateTime(2026, 10, 19), Icons.chevron_right_rounded, '26 Oct to 1 Nov'),
    ]) {
      testWidgets('the week strip moves a whole week to $label', (
        tester,
      ) async {
        await _pump(
          tester,
          Scaffold(
            body: HabitWeekCard(
              habit: _timeHabit(),
              today: week,
              shown: week,
              weekStart: WeekStart.monday,
              onDay: (_) {},
            ),
          ),
        );

        await tester.tap(find.byIcon(arrow));
        await tester.pumpAndSettle();

        expect(find.text(label), findsOneWidget);
      });
    }

    for (final month in [DateTime(2026, 10), DateTime(2026, 3)]) {
      testWidgets('the calendar of month ${month.month} shows each day once', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await _pump(
          tester,
          Scaffold(
            body: HabitCalendarSheet(
              now: () => DateTime(month.year, month.month + 1, 0, 12),
            ),
          ),
        );

        final days = DateTime(month.year, month.month + 1, 0).day;
        for (var day = 1; day <= days; day++) {
          expect(find.text('$day'), findsOneWidget, reason: 'day $day');
        }
      });
    }

    test('the habit week and date picker hold each calendar day once', () {
      expect(weekDatesFor(DateTime(2026, 10, 28), WeekStart.sunday), [
        ..._october(25, 31),
      ]);
      final picker = datePickerDates(DateTime(2026, 10, 10));
      expect(picker, [
        for (var i = -30; i <= 30; i++) DateTime(2026, 10, 10 + i),
      ]);
      final spring = datePickerDates(DateTime(2026, 4, 10));
      expect(spring, [
        for (var i = -30; i <= 30; i++) DateTime(2026, 4, 10 + i),
      ]);
    });
  }, skip: skipUnlessOffsets(1, 2));
}
