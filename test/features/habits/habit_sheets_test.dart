import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/habits/create/habit_form_parts.dart';
import 'package:numer_app/features/habits/data/habit_facts.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/features/habits/widgets/habit_logging_sheet.dart';

import 'habits_harness.dart';

String key([int ago = 0]) {
  final now = DateTime.now();
  return dateKey(DateTime(now.year, now.month, now.day - ago));
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder inDetails(String text) => find.descendant(
  of: find.byType(HabitDetailsSheet),
  matching: find.text(text),
);

Future<void> showSheetOf(WidgetTester tester, Habit habit) async {
  final page = tester.element(find.byType(Scaffold).first);
  unawaited(toggleHabit(page, habit, DateTime.now()));
  await tester.pumpAndSettle();
}

Habit water([double amount = 0]) => make(
  'Water',
  type: HabitType.numeric,
  target: 8,
  unit: 'glasses',
  days: {if (amount > 0) key(): amount},
);

void main() {
  group('details', () {
    testWidgets('quick taps on plus count each one', (tester) async {
      final habits = MemoryHabits([water(2)])..gate = Completer();
      await pumpHabits(tester, habits);
      await tap(tester, find.text('Water'));
      final more = tester.getCenter(find.byIcon(Icons.add_rounded).last);

      for (var i = 0; i < 3; i++) {
        await tester.tapAt(more);
        await tester.pump(const Duration(milliseconds: 40));
      }
      expect(inDetails('5'), findsOneWidget);
      habits.gate!.complete();
      await tester.pumpAndSettle();

      expect(habits.named('Water').last7[key()], 5);
      expect(inDetails('5'), findsOneWidget);
    });

    testWidgets('less than stops at its limit', (tester) async {
      final habits = MemoryHabits([
        make(
          'Coffee',
          type: HabitType.numeric,
          target: 2,
          comparator: HabitComparator.lessThan,
          days: {key(): 2},
        ),
      ]);
      await pumpHabits(tester, habits);
      await tap(tester, find.text('Coffee'));

      await tester.tap(find.byIcon(Icons.add_rounded).last);
      await tester.pumpAndSettle();

      expect(habits.logs, isEmpty);
    });

    group('a passed limit', () {
      Future<MemoryHabits> open(WidgetTester tester) async {
        final habits = MemoryHabits([
          make(
            'Games',
            type: HabitType.time,
            target: 7200,
            comparator: HabitComparator.lessThan,
            days: {key(): 10800},
          ),
        ]);
        await pumpHabits(tester, habits);
        return habits;
      }

      testWidgets('goes down one step at a time', (tester) async {
        final habits = await open(tester);
        await tap(tester, find.text('Games'));
        await tester.tap(find.byIcon(Icons.remove_rounded).last);
        await tester.pumpAndSettle();
        expect(habits.named('Games').last7[key()], 10500);
      });

      testWidgets('is not finished by a swipe', (tester) async {
        final habits = await open(tester);
        await tester.drag(find.text('Games'), const Offset(200, 0));
        await tester.pumpAndSettle();
        expect(habits.logs, isEmpty);
      });

      testWidgets('is kept by an update without a change', (tester) async {
        final habits = await open(tester);
        await showSheetOf(tester, habits.named('Games'));
        await tap(tester, find.text('Update progress'));
        expect(habits.named('Games').last7[key()], 10800);
      });
    });

    testWidgets('a sheet closed during its save leaves the page', (
      tester,
    ) async {
      final habits = MemoryHabits([water(3)]);
      await pumpHabits(tester, habits);
      await tap(tester, find.text('Water'));
      await showSheetOf(tester, habits.named('Water'));
      habits.gate = Completer();
      await tester.tap(find.text('Update progress'));
      await tester.pump();
      await tester.tapAt(const Offset(195, 60));
      await tester.pump(const Duration(milliseconds: 50));
      habits.gate!.complete();
      await tester.pumpAndSettle();

      expect(find.byType(HabitLoggingSheet), findsNothing);
      expect(find.byType(HabitDetailsSheet), findsOneWidget);
    });

    testWidgets('closes when the habit is deleted elsewhere', (tester) async {
      final habits = MemoryHabits([water(), make('Read')]);
      await pumpHabits(tester, habits);
      await tap(tester, find.text('Water'));

      habits.all = [make('Read')];
      habits.tell();
      await tester.pumpAndSettle();

      expect(find.byType(HabitDetailsSheet), findsNothing);
      expect(find.text('Read'), findsOneWidget);
    });

    testWidgets('a past day of the week can be marked', (tester) async {
      final habits = MemoryHabits([make('Read')]);
      await pumpHabits(tester, habits);
      await tap(tester, find.text('Read'));
      await tap(tester, find.byIcon(Icons.chevron_left_rounded));

      await tap(tester, inDetails('Mon'));

      final now = DateTime.now();
      final monday = DateTime(now.year, now.month, now.day - now.weekday - 6);
      expect(habits.logs.single, ('Read', dateKey(monday), 1.0));
    });

    testWidgets('delete asks and can be undone from the page', (tester) async {
      final habits = MemoryHabits([water(3)]);
      await pumpHabits(tester, habits);
      await tap(tester, find.text('Water'));
      await tap(tester, inDetails('Delete'));
      await tap(tester, find.text('Delete').last);
      expect(habits.all, isEmpty);

      await tap(tester, find.text('Undo'));

      expect(habits.named('Water').last7, {key(): 3});
    });

    testWidgets('the history can be reset and brought back', (tester) async {
      final habits = MemoryHabits([water(3)]);
      await pumpHabits(tester, habits);
      await tap(tester, find.text('Water'));
      await tap(tester, inDetails('Edit'));
      await tap(tester, find.text('Reset habit progress'));
      expect(habits.named('Water').last7, {key(): 3});
      await tap(tester, find.text('Reset').last);
      expect(habits.named('Water').last7, isEmpty);
      expect(find.byType(EditHabitSheet), findsNothing);

      await tap(tester, find.text('Undo'));

      expect(habits.named('Water').last7, {key(): 3});
    });
  });

  group('calendar', () {
    testWidgets('lists a chosen day with its states', (tester) async {
      await pumpHabits(
        tester,
        MemoryHabits([
          make('Read', days: {key(): 1}),
          water(5),
          make('Gym'),
        ]),
      );
      await tap(tester, find.byTooltip('Calendar'));
      Finder state(String text) => find.descendant(
        of: find.byType(HabitCalendarSheet),
        matching: find.text(text),
      );

      expect(state('1 of 3'), findsOneWidget);
      expect(state('5 of 8 glasses'), findsOneWidget);
      expect(state('Not done'), findsOneWidget);
    });

    testWidgets('has no month after this one', (tester) async {
      await pumpHabits(tester, MemoryHabits([make('Read')]));
      await tap(tester, find.byTooltip('Calendar'));

      final next = find.bySemanticsLabel('Next month');
      expect(
        tester.getSemantics(next),
        isNot(matchesSemantics(hasTapAction: true)),
      );
    });
  });

  testWidgets('a new habit shows and can be taken back', (tester) async {
    final habits = MemoryHabits();
    await pumpHabits(tester, habits);
    await tap(tester, find.byTooltip('Add habit'));
    await tester.enterText(find.byType(TextFormField), 'Run');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      await tap(tester, find.text('Next'));
    }
    await tap(tester, find.text('Create habit'));
    expect(find.text('Run'), findsOneWidget);
    expect(find.text('Run added'), findsOneWidget);

    await tap(tester, find.text('Undo'));

    expect(habits.all, isEmpty);
  });

  group('sheets fit', () {
    for (final locale in ['en', 'ru', 'kk']) {
      testWidgets('$locale at 320 and 1.3', (tester) async {
        Future<void> look() async {
          expect(tester.takeException(), isNull);
          final sheet = find.byType(BottomSheet).last;
          expect(
            tester.getSize(sheet).height,
            lessThanOrEqualTo(640 * 0.8 + 0.1),
          );
        }

        final habit = make(
          'Water',
          type: HabitType.time,
          target: 5400,
          comparator: HabitComparator.lessThan,
          courses: ['c1', 'gone'],
        );
        await pumpHabits(
          tester,
          MemoryHabits([habit]),
          size: const Size(320, 640),
          textScale: 1.3,
          isReduced: true,
          locale: Locale(locale),
        );
        final page = tester.element(find.byType(HabitsScreen));
        for (final open in [
          () => showEditHabitSheet(page, habit),
          () => showHabitCalendar(page),
        ]) {
          unawaited(open());
          await tester.pumpAndSettle();
          await look();
          Navigator.of(page).pop();
          await tester.pumpAndSettle();
        }
        unawaited(showAddHabitSheet(page));
        await tester.pumpAndSettle();
        await look();
        await tester.enterText(find.byType(TextFormField), 'Run');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        await tap(tester, find.byType(FilledButton));
        for (final index in [1, 2]) {
          await tap(tester, find.byType(HabitChoice).at(index));
          await look();
        }
        await tap(tester, find.byType(FilledButton));
        for (final index in [1, 2, 3]) {
          await tap(tester, find.byType(HabitChoice).at(index));
          await look();
        }
        await tap(tester, find.byType(HabitChoice).first);
        await tap(tester, find.byType(FilledButton));
        await look();
      });
    }
  });

  group('kept', () {
    final today = DateTime(2026, 6, 30);
    Map<String, double> days(Iterable<int> agos) => {
      for (final ago in agos) dateKey(DateTime(2026, 6, 30 - ago)): 1,
    };

    test('is unknown before anything was due', () {
      final habit = make('Read', start: today);
      expect(habitKept(habit, today, mondayFirst: true), isNull);
    });

    test('leaves out an open today and days off', () {
      final habit = make(
        'Read',
        start: DateTime(2026, 6, 20),
        days: days([1, 2, 3, 4, 5]),
      );
      expect(habitKept(habit, today, mondayFirst: true), 0.5);
    });

    test('counts a period goal once', () {
      final habit = make(
        'Run',
        start: DateTime(2026, 6, 15),
        frequency: HabitFrequencyType.repeatsInPeriod,
        goal: 2,
        days: days([15, 14, 13, 8]),
      );
      expect(habitKept(habit, today, mondayFirst: true), 0.75);
    });

    test('leaves out the weeks after the end', () {
      final habit = make(
        'Run',
        start: DateTime(2026, 6, 8),
        end: DateTime(2026, 6, 14),
        frequency: HabitFrequencyType.repeatsInPeriod,
        goal: 1,
        days: days([20]),
      );
      expect(habitKept(habit, today, mondayFirst: true), 1);
    });
  });
}
