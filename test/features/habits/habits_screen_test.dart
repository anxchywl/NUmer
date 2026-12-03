import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/habits/board/habit_board_row.dart';
import 'package:numer_app/features/habits/board/habit_day_strip.dart';
import 'package:numer_app/features/habits/board/habit_row_view.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_ui/numer_ui.dart';

import '../home/home_fakes.dart';
import 'habits_harness.dart';

String key([int ago = 0]) {
  final now = DateTime.now();
  return dateKey(DateTime(now.year, now.month, now.day - ago));
}

// the rows sway for ever while the list is edited
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 60; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

Future<void> hold(WidgetTester tester, String name) async {
  final press = await tester.startGesture(tester.getCenter(find.text(name)));
  await tester.pump(const Duration(milliseconds: 600));
  await press.up();
  await settle(tester);
}

// holds a row and carries it down or up
Future<void> carry(WidgetTester tester, String name, double by) async {
  final press = await tester.startGesture(tester.getCenter(find.text(name)));
  await tester.pump(const Duration(milliseconds: 600));
  await press.moveBy(Offset(0, 12 * by.sign));
  await tester.pump(const Duration(milliseconds: 16));
  for (var i = 0; i < 10; i++) {
    await press.moveBy(Offset(0, by / 10));
    await tester.pump(const Duration(milliseconds: 16));
  }
  await press.up();
  await settle(tester);
}

Future<void> swipe(WidgetTester tester, String name, double by) async {
  await tester.drag(find.text(name), Offset(by, 0));
  await tester.pumpAndSettle();
}

List<String> shown(WidgetTester tester) {
  final rows = tester.widgetList<HabitBoardRow>(find.byType(HabitBoardRow));
  final ids = [for (final row in rows) row.id];
  double top(String id) => tester.getTopLeft(find.text(id)).dy;
  return ids..sort((a, b) => top(a).compareTo(top(b)));
}

void main() {
  group('a day', () {
    testWidgets('a tap on the ring marks and unmarks a habit', (tester) async {
      final habits = MemoryHabits([make('Read')]);
      await pumpHabits(tester, habits);

      await tester.tap(find.bySemanticsLabel('Mark Read done'));
      await tester.pumpAndSettle();
      expect(habits.named('Read').last7, {key(): 1});

      await tester.tap(find.bySemanticsLabel('Undo Read'));
      await tester.pumpAndSettle();
      expect(habits.named('Read').last7, isEmpty);
    });

    testWidgets('a swipe finishes and one back takes one away', (tester) async {
      final habits = MemoryHabits([
        make('Water', type: HabitType.numeric, target: 8, unit: 'glasses'),
      ]);
      await pumpHabits(tester, habits);

      await swipe(tester, 'Water', 160);
      expect(habits.named('Water').last7[key()], 8);

      await swipe(tester, 'Water', -160);
      expect(habits.named('Water').last7[key()], 7);
    });

    testWidgets('a time habit returns to what it had', (tester) async {
      final habits = MemoryHabits([
        make('Swim', type: HabitType.time, target: 3600, days: {key(): 2100}),
      ]);
      await pumpHabits(tester, habits);

      await swipe(tester, 'Swim', 160);
      expect(habits.named('Swim').last7[key()], 3600);
      await swipe(tester, 'Swim', -160);

      expect(habits.named('Swim').last7[key()], 2100);
    });

    testWidgets('a limit takes one more by each swipe', (tester) async {
      final habits = MemoryHabits([
        make(
          'Coffee',
          type: HabitType.numeric,
          target: 2,
          comparator: HabitComparator.lessThan,
        ),
      ]);
      await pumpHabits(tester, habits);
      HabitRowView row() => tester.widget(find.byType(HabitRowView));
      expect(row().isDone, isFalse);

      await swipe(tester, 'Coffee', 160);
      expect(habits.named('Coffee').last7[key()], 1);
      expect(row().isDone, isTrue);
      await swipe(tester, 'Coffee', 160);
      await swipe(tester, 'Coffee', 160);
      expect(habits.named('Coffee').last7[key()], 3);
      expect(row().isDone, isFalse);

      await swipe(tester, 'Coffee', -160);
      expect(habits.named('Coffee').last7[key()], 2);
    });

    testWidgets('an empty day of a limit is kept once it is over', (
      tester,
    ) async {
      await pumpHabits(
        tester,
        MemoryHabits([
          make(
            'Coffee',
            type: HabitType.numeric,
            target: 2,
            comparator: HabitComparator.lessThan,
          ),
        ]),
      );
      final now = DateTime.now();
      final yesterday = DateTime(now.year, now.month, now.day - 1);
      await tester.tap(find.text('${yesterday.day}').hitTestable().first);
      await tester.pumpAndSettle();
      final row = tester.widget<HabitRowView>(find.byType(HabitRowView));
      expect(row.isDone, isTrue);
    });

    testWidgets('an exact goal goes back as a whole', (tester) async {
      final habits = MemoryHabits([
        make(
          'Laps',
          type: HabitType.numeric,
          target: 5,
          comparator: HabitComparator.exactly,
          days: {key(): 5},
        ),
      ]);
      await pumpHabits(tester, habits);
      await swipe(tester, 'Laps', -160);
      expect(habits.named('Laps').last7, isEmpty);
    });

    testWidgets('a short swipe changes nothing', (tester) async {
      final habits = MemoryHabits([make('Read')]);
      await pumpHabits(tester, habits);

      await swipe(tester, 'Read', 60);

      expect(habits.logs, isEmpty);
    });

    testWidgets('a day to come takes no marks', (tester) async {
      final habits = MemoryHabits([make('Read')]);
      await pumpHabits(tester, habits);
      final now = DateTime.now();
      final next = DateTime(now.year, now.month, now.day + 1);

      await tester.tap(find.text('${next.day}').hitTestable());
      await tester.pumpAndSettle();
      await swipe(tester, 'Read', 160);

      expect(habits.logs, isEmpty);
    });

    testWidgets('a habit that is not due waits for its day', (tester) async {
      final tomorrow = DateTime.now().add(const Duration(days: 1)).weekday;
      await pumpHabits(
        tester,
        MemoryHabits([
          make(
            'Gym',
            frequency: HabitFrequencyType.specificDays,
            weekDays: {tomorrow},
          ),
        ]),
      );

      expect(find.text('Nothing'), findsOneWidget);
      final strip = tester.getBottomLeft(find.byType(HabitDayStrip)).dy;
      final page = tester.getSize(find.byType(HabitsScreen)).height;
      expect(
        tester.getCenter(find.text('Nothing')).dy,
        closeTo((strip + page) / 2, 60),
      );
      expect(find.text('No habits yet'), findsNothing);
    });

    testWidgets('midnight moves the page to the new day', (tester) async {
      final now = DateTime.now();
      var clock = DateTime(now.year, now.month, now.day, 23, 59, 50);
      await pumpHabits(
        tester,
        MemoryHabits([make('Read')]),
        home: HabitsScreen(now: () => clock),
      );
      final next = DateTime(now.year, now.month, now.day + 1);

      clock = next.add(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 11));
      await tester.pumpAndSettle();

      final pill = find.ancestor(
        of: find.text('${next.day}'),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Semantics && (widget.properties.selected ?? false),
        ),
      );
      expect(pill, findsOneWidget);
    });
  });

  group('no habits', () {
    testWidgets('says so in plain text', (tester) async {
      await pumpHabits(tester, MemoryHabits());

      expect(find.text('No habits yet'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);
    });

    testWidgets('fifty habits scroll to the last one', (tester) async {
      await pumpHabits(
        tester,
        MemoryHabits([for (var i = 0; i < 50; i++) make('Habit $i')]),
      );

      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, -6000),
        9000,
      );
      await tester.pumpAndSettle();
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, -6000),
        9000,
      );
      await tester.pumpAndSettle();

      expect(find.text('Habit 49').hitTestable(), findsOneWidget);
    });
  });

  group('a held habit', () {
    testWidgets('offers edit and delete', (tester) async {
      await pumpHabits(tester, MemoryHabits([make('Read'), make('Gym')]));

      await hold(tester, 'Read');

      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      expect(find.text('Archive'), findsNothing);
    });

    testWidgets('a deleted one leaves without a message', (tester) async {
      final habits = MemoryHabits([make('Read'), make('Gym')]);
      await pumpHabits(tester, habits);

      await hold(tester, 'Read');
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Delete Read?'), findsOneWidget);
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();

      expect([for (final habit in habits.all) habit.id], ['Gym']);
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  group('editing the list', () {
    testWidgets('a carried habit keeps its new place', (tester) async {
      final habits = MemoryHabits([make('A'), make('B'), make('C')]);
      await pumpHabits(tester, habits);

      await carry(tester, 'A', 184);

      expect(habits.orders.last, ['B', 'C', 'A']);
      expect(shown(tester), ['B', 'C', 'A']);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(shown(tester), ['B', 'C', 'A']);
    });

    testWidgets('a sync in the middle of a save does not move it back', (
      tester,
    ) async {
      final habits = MemoryHabits([make('A'), make('B'), make('C')]);
      await pumpHabits(tester, habits);
      habits.gate = Completer();

      await carry(tester, 'A', 184);
      habits.tell();
      await settle(tester);
      expect(shown(tester), ['B', 'C', 'A']);

      habits.gate!.complete();
      await settle(tester);
      expect(shown(tester), ['B', 'C', 'A']);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
    });

    testWidgets('archived habits are listed and return', (tester) async {
      final habits = MemoryHabits([make('A'), make('Old', archived: true)]);
      await pumpHabits(tester, habits);
      expect(find.text('Old').hitTestable(), findsNothing);

      await carry(tester, 'A', 20);
      expect(find.text('Archived'), findsOneWidget);
      await tester.tap(find.text('Restore'));
      await settle(tester);

      expect(habits.named('Old').archived, isFalse);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
    });

    testWidgets('an ended habit is still reached by holding the page', (
      tester,
    ) async {
      final habits = MemoryHabits([
        make('Ended', end: DateTime(2025, 2)),
        make('Old', archived: true),
      ]);
      await pumpHabits(tester, habits);
      expect(find.text('Ended').hitTestable(), findsNothing);

      await tester.longPress(find.text('Nothing'));
      await settle(tester);

      expect(find.text('Ended').hitTestable(), findsOneWidget);
      expect(find.text('Restore').hitTestable(), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
    });

    testWidgets('a habit put back in its place lets a synced order in', (
      tester,
    ) async {
      final habits = MemoryHabits([make('A'), make('B'), make('C')]);
      await pumpHabits(tester, habits);
      final press = await tester.startGesture(tester.getCenter(find.text('A')));
      await tester.pump(const Duration(milliseconds: 600));
      for (final by in [92.0, -92.0]) {
        for (var i = 0; i < 10; i++) {
          await press.moveBy(Offset(0, by / 10));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await settle(tester);
      }
      await press.up();
      await settle(tester);
      expect(habits.orders, isEmpty);

      habits.all = [make('C'), make('A'), make('B')];
      habits.tell();
      await settle(tester);

      expect(shown(tester), ['C', 'A', 'B']);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
    });

    testWidgets('a held habit that is deleted elsewhere leaves the order', (
      tester,
    ) async {
      final habits = MemoryHabits([make('A'), make('B'), make('C')]);
      await pumpHabits(tester, habits);
      final press = await tester.startGesture(tester.getCenter(find.text('A')));
      await tester.pump(const Duration(milliseconds: 600));
      for (var i = 0; i < 10; i++) {
        await press.moveBy(const Offset(0, 9.2));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await settle(tester);
      habits.all = [make('C'), make('B')];
      habits.tell();
      await settle(tester);
      await press.up();
      await settle(tester);

      expect(shown(tester), ['C', 'B']);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
    });

    testWidgets('archived habits show without any live one', (tester) async {
      await pumpHabits(tester, MemoryHabits([make('Old', archived: true)]));

      expect(find.text('Restore').hitTestable(), findsOneWidget);
      expect(find.text('No habits yet'), findsNothing);
    });

    testWidgets('escape and an empty tap leave it', (tester) async {
      await pumpHabits(tester, MemoryHabits([make('A'), make('B')]));

      await carry(tester, 'A', 20);
      expect(find.text('Done'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Calendar').hitTestable(), findsOneWidget);

      await carry(tester, 'A', 20);
      await tester.tapAt(const Offset(195, 700));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Calendar').hitTestable(), findsOneWidget);
    });
  });

  testWidgets('another account sees none of the habits before', (tester) async {
    final auth = FakeAuth();
    final habits = MemoryHabits([make('Read')]);
    await pumpHabits(tester, habits, auth: auth);
    await carry(tester, 'Read', 20);
    habits.all = [];

    auth.switchTo('u2');
    await tester.pumpAndSettle();

    expect(find.text('Read'), findsNothing);
    expect(find.text('No habits yet'), findsOneWidget);
    expect(find.text('Done'), findsNothing);
  });

  testWidgets('every control is large enough and has a name', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpHabits(
      tester,
      MemoryHabits([make('Read'), make('Old', archived: true)]),
    );

    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    semantics.dispose();
  });

  group('fits', () {
    final long = List.filled(4, 'Habit').join(' ');
    List<Habit> many() => [
      make('$long 1', type: HabitType.time, target: 5400, days: {key(): 3661}),
      make(
        '$long 2',
        type: HabitType.numeric,
        target: 10000,
        unit: 'very long units',
      ),
      make(
        '$long 3',
        frequency: HabitFrequencyType.repeatsInPeriod,
        goal: 200,
        period: HabitPeriod.year,
      ),
      make('$long 4', archived: true),
    ];
    for (final locale in ['en', 'ru', 'kk']) {
      for (final brightness in Brightness.values) {
        testWidgets('$locale ${brightness.name} at 320 and 1.3', (
          tester,
        ) async {
          await pumpHabits(
            tester,
            MemoryHabits(many()),
            size: const Size(320, 640),
            textScale: 1.3,
            isReduced: true,
            brightness: brightness,
            locale: Locale(locale),
          );
          await carry(tester, '$long 1', 20);
          expect(tester.takeException(), isNull);
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
          await tester.tap(find.text('$long 1'));
          await tester.pumpAndSettle();
          expect(find.byType(HabitDetailsSheet), findsOneWidget);
          expect(tester.takeException(), isNull);
          expect(
            tester.getSize(find.byType(HabitDetailsSheet)).height,
            lessThanOrEqualTo(640 * 0.8 + 0.1),
          );
        });
      }
    }
  });

  testWidgets('reduced motion shows an outline instead of a sway', (
    tester,
  ) async {
    await pumpHabits(tester, MemoryHabits([make('A')]), isReduced: true);

    await carry(tester, 'A', 20);
    await tester.pumpAndSettle();

    expect(find.text('Done'), findsOneWidget);
    expect(find.byType(NumerPressable), findsWidgets);
  });
}
