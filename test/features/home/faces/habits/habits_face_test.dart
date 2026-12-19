import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/features/habits/widgets/habit_logging_sheet.dart';
import 'package:numer_app/features/home/faces/habits/habit_ring.dart';
import 'package:numer_app/features/home/faces/habits/habits_face.dart';
import 'package:numer_app/features/home/faces/habits/habits_face_data.dart';
import 'package:numer_app/features/home/faces/habits/habits_face_view.dart';
import 'package:numer_app/features/home/faces/habits/habits_texts.dart';
import 'package:numer_app/features/home/grid/home_widget.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import '../../home_fakes.dart';
import '../face_harness.dart';

class _Habits extends FakeHabits {
  final toggled = <(String, bool)>[];

  @override
  Stream<String> get historyUpdates => const Stream.empty();

  @override
  Stream<List<HabitCategory>> getCategories(String userId) =>
      const Stream.empty();

  @override
  Future<void> toggleCompletion({
    required String userId,
    required Habit habit,
    required DateTime date,
    required bool completed,
    double? value,
  }) async {
    toggled.add((habit.id, completed));
  }
}

Habit _habit(
  String id, {
  HabitType type = HabitType.yesNo,
  double? today,
  double target = 1,
  HabitComparator comparator = HabitComparator.atLeast,
  DateTime? start,
  Map<String, double> days = const {},
}) => Habit(
  id: id,
  name: id,
  color: Colors.indigo,
  iconCodePoint: 0,
  category: 'Health',
  type: type,
  targetValue: target,
  comparator: comparator,
  frequencyType: HabitFrequencyType.daily,
  startDate: start ?? DateTime(2020),
  createdAt: DateTime(2020),
  last7: {...days, dayKey(DateTime.now()): ?today},
);

HabitFaceItem _item(String id, {bool done = false}) =>
    HabitFaceItem(id: id, name: id, amount: done ? 1 : 0, target: 1);

void main() {
  final calls = FaceCalls();
  late _Habits habits;
  late FakeSync sync;
  setUp(() {
    calls.opened.clear();
    habits = _Habits();
    sync = FakeSync();
  });

  Future<void> pump(
    WidgetTester tester,
    List<Habit> list, [
    HomeWidgetSize size = HomeWidgetSize.large,
    AppState? state,
  ]) async {
    await pumpFace(
      tester,
      HabitsFace(size: size, actions: calls.actions()),
      providers: [
        ChangeNotifierProvider<AppState>.value(value: state ?? FakeState()),
        ChangeNotifierProvider<SyncService>.value(value: sync),
        ChangeNotifierProvider<AuthController>(create: (_) => FakeAuth()),
        Provider<HabitService>.value(value: habits),
      ],
    );
    habits.emit(list);
    await tester.pump();
    await tester.pump();
  }

  group('picking four', () {
    List<String> pick(String due, String before) => [
      for (final item in pickHabits([
        for (final id in due.split(' '))
          _item(id.toLowerCase(), done: id == id.toUpperCase()),
      ], before.split(' ').toSet()))
        item.id,
    ];

    test('open ones come first, in the order of the tab', () {
      expect(pick('A b C d e f', ''), ['b', 'd', 'e', 'f']);
      expect(pick('A b C D E', ''), ['a', 'b', 'c', 'd']);
    });

    test('a habit that was just checked off keeps its place', () {
      expect(pick('a B c d e', 'a b c d'), ['a', 'b', 'c', 'd']);
    });

    test('the open rest follows once all four are done', () {
      expect(pick('A B C D e f', 'a b c d'), ['a', 'b', 'e', 'f']);
      expect(pick('A B C D E F', 'c d e f'), ['c', 'd', 'e', 'f']);
    });
  });

  test('the week counts each day as the tab does', () {
    final now = DateTime.now();
    final data = habitsFaceDataOf(
      [
        _habit('a', today: 1, days: {dayKey(now.addDays(-1)): 1}),
        _habit('b', days: {dayKey(now.addDays(-1)): 1}),
      ],
      now,
      WeekStart.monday,
      const {},
    );
    expect((data.done, data.total), (1, 2));
    expect(data.week[5], (done: 2, total: 2));
    expect(data.fullDays, 1);
  });

  test('a timed habit shows minutes and is never rounded up to done', () async {
    const timed = HabitFaceItem(
      id: 't',
      name: 't',
      amount: 1200,
      target: 2700,
      type: HabitType.time,
    );
    expect(shortProgress(timed), '20/45');
    expect(longProgress(await l10nOf('en'), timed), '20 min of 45 min');
    const almost = HabitFaceItem(id: 'n', name: 'n', amount: 7.99, target: 8);
    expect(shortProgress(almost), '7.9/8');
  });

  for (final size in [HomeWidgetSize.medium, HomeWidgetSize.large]) {
    testWidgets('a tap checks off and back at ${size.name}', (tester) async {
      await pump(tester, [_habit('gym'), _habit('read', today: 1)], size);
      await tester.tap(find.text('gym'));
      await tester.tap(find.text('read'));
      expect(habits.toggled, [('gym', true), ('read', false)]);
      expect(calls.opened, isEmpty);
    });
  }

  test('a limit counts an empty today only for the streak', () {
    final now = DateTime.now().startOfDay;
    for (final (amount, done, streak) in [
      (null, false, 2),
      (2.0, true, 2),
      (3.0, true, 2),
      (4.0, false, 0),
    ]) {
      final data = habitsFaceDataOf(
        [_coffee('coffee', amount, start: now.addDays(-1))],
        now,
        WeekStart.monday,
        const {},
      );
      final item = data.shown.single;
      expect(item.isDone, done);
      expect(item.streak, streak);
      expect(data.week[5], (done: 1, total: 1));
      expect(data.week[6], (done: done ? 1 : 0, total: 1));
      expect(item.progress, amount == null ? 0 : 1);
    }
  });

  test('numeric and timed limits use the wording of the Habits tab', () async {
    for (final (lang, expected) in [
      ('en', '2, at most 3'),
      ('ru', '2, не больше 3'),
      ('kk', '2, ең көбі 3'),
    ]) {
      final l10n = await l10nOf(lang);
      const item = HabitFaceItem(
        id: 'coffee',
        name: 'coffee',
        amount: 2,
        target: 3,
        type: HabitType.numeric,
        comparator: HabitComparator.lessThan,
      );
      expect(longProgress(l10n, item), expected);
    }
    const timed = HabitFaceItem(
      id: 'phone',
      name: 'phone',
      amount: 1250,
      target: 2700,
      type: HabitType.time,
      comparator: HabitComparator.lessThan,
    );
    expect(
      longProgress(await l10nOf('en'), timed),
      '20 min 50 s, at most 45 min',
    );
  });

  for (final size in [HomeWidgetSize.medium, HomeWidgetSize.large]) {
    testWidgets('limit rows show status and still log at ${size.name}', (
      tester,
    ) async {
      final start = DateTime.now().startOfDay;
      await pump(tester, [
        _coffee('coffee', 2, start: start),
        _coffee('tea', null, start: start),
        _coffee('soda', 4, start: start),
      ], size);
      if (size == HomeWidgetSize.medium) {
        expect(find.text('4'), findsOneWidget);
      } else {
        expect(find.text('2, at most 3'), findsOneWidget);
        expect(find.text('At most 3'), findsOneWidget);
        expect(find.text('4, at most 3'), findsOneWidget);
      }
      final items = find.byWidgetPredicate(
        (widget) =>
            widget is NumerPressable &&
            widget.semanticLabel?.toLowerCase().contains('at most') == true,
      );
      expect(items, findsNWidgets(3));
      final selected = tester
          .widgetList<NumerPressable>(items)
          .where((item) => item.selected == true);
      expect(selected.single.semanticLabel, startsWith('coffee,'));
      final check = find.byIcon(Icons.check_rounded);
      expect(find.descendant(of: items, matching: check), findsOneWidget);
      if (size == HomeWidgetSize.medium) {
        expect(find.text('1 of 3'), findsOneWidget);
        final ring = tester.widget<HabitRing>(
          find.ancestor(of: check, matching: find.byType(HabitRing)),
        );
        expect(ring.progress, 1);
      } else {
        expect(find.text('1 of 3 today'), findsOneWidget);
        expect(find.byIcon(Icons.add_rounded), findsNWidgets(2));
      }
      await tester.tap(find.text('coffee'));
      await tester.pumpAndSettle();
      final sheet = tester.widget<HabitLoggingSheet>(
        find.byType(HabitLoggingSheet),
      );
      expect(sheet.initialValue, 2);
      expect(habits.toggled, isEmpty);
    });
  }

  test('a weekly streak follows the week start', () {
    // a sunday and the monday after it
    final habit = Habit(
      id: 'swim',
      name: 'swim',
      color: Colors.blue,
      iconCodePoint: 0,
      type: HabitType.yesNo,
      targetValue: 1,
      comparator: HabitComparator.atLeast,
      category: '',
      frequencyType: HabitFrequencyType.repeatsInPeriod,
      frequencyPeriod: HabitPeriod.week,
      frequencyGoal: 2,
      startDate: DateTime(2026, 11, 22),
      createdAt: DateTime(2026, 11, 22),
      last7: const {'2026-11-22': 1, '2026-11-23': 1},
    );
    int streak(WeekStart start) => habitsFaceDataOf(
      [habit],
      DateTime(2026, 12, 1),
      start,
      const {},
    ).shown.single.streak;
    expect(streak(WeekStart.sunday), 1);
    expect(streak(WeekStart.monday), 0);
  });

  testWidgets('a numeric habit opens the logging sheet of the tab', (
    tester,
  ) async {
    await pump(tester, [
      _habit('water', type: HabitType.numeric, today: 5, target: 8),
    ]);
    expect(find.text('5 of 8'), findsOneWidget);
    await tester.tap(find.text('water'));
    await tester.pumpAndSettle();
    final sheet = tester.widget<HabitLoggingSheet>(
      find.byType(HabitLoggingSheet),
    );
    expect(sheet.initialValue, 5);
    expect(habits.toggled, isEmpty);
  });

  testWidgets('listens again after a pull and stops when it goes', (
    tester,
  ) async {
    await pump(tester, [_habit('old')]);
    await sync.listeners.single();
    expect(habits.controllers.first.hasListener, isFalse);
    expect(find.text('old'), findsOneWidget);
    habits.emit([_habit('new')]);
    await tester.pump();
    await tester.pump();
    expect(find.text('new'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    expect(sync.listeners, isEmpty);
    expect(habits.controllers.last.hasListener, isFalse);
  });

  testWidgets('no habits offers to add one', (tester) async {
    await pump(tester, []);
    expect(find.text('No habits yet'), findsOneWidget);
    await tester.tap(find.text('Add habit'));
    await tester.pump();
    expect(find.byType(AddHabitSheet), findsOneWidget);
    expect(calls.opened, isEmpty);
  });

  testWidgets('the tile opens the tab', (tester) async {
    await pump(tester, [_habit('gym')], HomeWidgetSize.small);
    await tester.tap(find.byType(HabitsFace));
    expect(calls.opened, ['habits']);
  });

  testWidgets('a reader hears each habit and its state', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, [_habit('gym', today: 1)]);
    expect(
      tester.getSemantics(find.bySemanticsLabel('gym, 1 day')),
      containsSemantics(isButton: true, isSelected: true, hasTapAction: true),
    );
    handle.dispose();
  });

  for (final size in HomeWidgetSize.values) {
    testWidgets('fits at ${size.name}', (tester) async {
      final long = [
        for (var i = 0; i < 4; i++)
          HabitFaceItem(
            id: '$i',
            name: 'Practice conversational Kazakh with a language partner',
            amount: 36000,
            target: 80000,
            type: HabitType.time,
            comparator: i.isEven
                ? HabitComparator.lessThan
                : HabitComparator.atLeast,
            streak: 1234,
          ),
      ];
      HabitsFaceData data(List<HabitFaceItem> shown, HabitDay today) =>
          HabitsFaceData(
            shown: shown,
            hasHabits: today.total > 0,
            week: List.filled(7, today),
          );
      await expectFits(
        tester,
        (l10n) => HabitsFaceView(data: habitsExample(l10n), size: size),
      );
      for (final face in [
        data(long, (done: 10, total: 24)),
        data(long, (done: 24, total: 24)),
        data([], (done: 0, total: 0)),
        HabitsFaceData(
          shown: const [],
          hasHabits: true,
          week: List.filled(7, (done: 0, total: 0)),
        ),
      ]) {
        await expectFits(tester, (_) => HabitsFaceView(data: face, size: size));
      }
    });
  }
}

Habit _coffee(String name, double? amount, {required DateTime start}) => _habit(
  name,
  type: HabitType.numeric,
  today: amount,
  target: 3,
  comparator: HabitComparator.lessThan,
  start: start,
);
