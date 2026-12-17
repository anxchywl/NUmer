import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/shared/widgets/custom_color_picker.dart';
import 'package:numer_app/features/habits/calendar/habit_day_cell.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/features/habits/widgets/habit_logging_sheet.dart';
import 'package:numer_ui/numer_ui.dart';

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

Habit limit([double amount = 0]) => make(
  'Coffee',
  type: HabitType.numeric,
  target: 2,
  comparator: HabitComparator.lessThan,
  days: {if (amount > 0) key(): amount},
);

Habit exact(double amount) => make(
  'Laps',
  type: HabitType.numeric,
  target: 5,
  comparator: HabitComparator.exactly,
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

    testWidgets('a limit can be passed', (tester) async {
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

      expect(habits.named('Coffee').last7[key()], 3);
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

      testWidgets('takes one more step by a swipe', (tester) async {
        final habits = await open(tester);
        await tester.drag(find.text('Games'), const Offset(200, 0));
        await tester.pumpAndSettle();
        expect(habits.named('Games').last7[key()], 11100);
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

    testWidgets('a typed amount may pass a limit', (tester) async {
      final habits = MemoryHabits([limit(1)]);
      await pumpHabits(tester, habits);
      await showSheetOf(tester, habits.named('Coffee'));
      await tester.enterText(find.byType(TextField), '4');
      await tap(tester, find.text('Update progress'));
      expect(habits.named('Coffee').last7[key()], 4);
    });

    testWidgets('the row and the day say what kind of goal it is', (
      tester,
    ) async {
      await pumpHabits(
        tester,
        MemoryHabits([limit(1), exact(0), water(3)]),
        size: const Size(320, 844),
      );
      expect(find.text('1, at most 2'), findsOneWidget);
      expect(find.text('Exactly 5'), findsOneWidget);
      expect(find.text('3 of 8 glasses'), findsOneWidget);

      await tap(tester, find.text('Coffee'));
      expect(inDetails('at most 2'), findsOneWidget);
    });

    testWidgets('a met exact goal says that it can be taken back', (
      tester,
    ) async {
      final habits = MemoryHabits([exact(5)]);
      await pumpHabits(tester, habits);
      await tap(tester, find.bySemanticsLabel('Undo Laps'));
      expect(habits.named('Laps').last7, isEmpty);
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

    testWidgets('delete asks and closes the sheet', (tester) async {
      final habits = MemoryHabits([water(3)]);
      await pumpHabits(tester, habits);
      await tap(tester, find.text('Water'));
      await tap(tester, find.byTooltip('Edit'));
      await tap(tester, find.byTooltip('Delete'));
      await tap(tester, find.text('Delete').last);

      expect(habits.all, isEmpty);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('the form turns into the delete question and back', (
      tester,
    ) async {
      final habits = MemoryHabits([water(3)]);
      await pumpHabits(tester, habits);
      await tap(tester, find.text('Water'));
      await tap(tester, find.byTooltip('Edit'));
      final name = find.byKey(const ValueKey('habit_name_input'));
      await tester.enterText(name, 'Tea');
      tester.testTextInput.hide();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tap(tester, find.byTooltip('Delete'));

      expect(find.byType(BottomSheet), findsOneWidget);
      expect(name.hitTestable(), findsNothing);
      expect(find.text('Delete Water?').hitTestable(), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(habits.all, hasLength(1));
      expect(find.text('Delete Water?'), findsNothing);
      expect(find.text('Tea').hitTestable(), findsOneWidget);
    });

    testWidgets('the pen turns the sheet into its form and back', (
      tester,
    ) async {
      final habits = MemoryHabits([water(3)]);
      await pumpHabits(tester, habits);
      await tap(tester, find.text('Water'));

      await tap(tester, find.byTooltip('Edit'));
      expect(find.byType(EditHabitSheet), findsOneWidget);
      expect(find.byType(BottomSheet), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(EditHabitSheet), findsNothing);
      expect(find.byType(HabitDetailsSheet), findsOneWidget);

      await tap(tester, find.byTooltip('Edit'));
      await tester.enterText(
        find.byKey(const ValueKey('habit_name_input')),
        'Tea',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await tap(tester, find.text('Save'));

      expect(find.byType(EditHabitSheet), findsNothing);
      expect(inDetails('Tea'), findsOneWidget);
    });
  });

  group('a tap outside closes', () {
    testWidgets('a later step of a new habit, back only goes one back', (
      tester,
    ) async {
      await pumpHabits(tester, MemoryHabits([]));
      await tap(tester, find.byTooltip('Add habit'));
      await tap(tester, find.byTooltip('Create custom'));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Create new habit'), findsOneWidget);

      await tap(tester, find.byTooltip('Create custom'));
      await tester.tapAt(const Offset(195, 60));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('the edit form, back returns to the habit', (tester) async {
      await pumpHabits(tester, MemoryHabits([water()]));
      await tap(tester, find.text('Water'));
      await tap(tester, find.byTooltip('Edit'));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byTooltip('Edit'), findsOneWidget);

      await tap(tester, find.byTooltip('Edit'));
      await tester.tapAt(const Offset(195, 60));
      await tester.pumpAndSettle();
      expect(find.byType(HabitDetailsSheet), findsNothing);
    });
  });

  testWidgets('a colour cut by the edge of the screen is tapped', (
    tester,
  ) async {
    await pumpHabits(tester, MemoryHabits([]));
    await tap(tester, find.byTooltip('Add habit'));
    await tap(tester, find.byTooltip('Create custom'));
    final width = tester.getSize(find.byType(BottomSheet)).width;
    final last = tester.getRect(find.byType(HueCircle));
    expect(last.left, lessThan(width));
    expect(last.right, greaterThan(width));

    await tester.tapAt(Offset(width - 4, last.center.dy));
    await tester.pumpAndSettle();

    expect(find.byType(CustomColorPicker), findsOneWidget);
  });

  group('calendar', () {
    Finder today() => find
        .descendant(
          of: find.byType(HabitCalendarSheet),
          matching: find.text('${DateTime.now().day}'),
        )
        .hitTestable();

    // making it visible would turn the page, today is on screen anyway
    Future<void> tapToday(WidgetTester tester) async {
      await tester.tap(today());
      await tester.pumpAndSettle();
    }

    testWidgets('a tap marks a day of the chosen habit', (tester) async {
      final habits = MemoryHabits([make('Read'), make('Gym')]);
      await pumpHabits(tester, habits);
      await tap(tester, find.byTooltip('Calendar'));
      await tap(
        tester,
        find.descendant(
          of: find.byType(HabitCalendarSheet),
          matching: find.text('Gym'),
        ),
      );
      await tapToday(tester);
      expect(habits.named('Gym').last7[key()], 1);
      expect(habits.named('Read').last7, isEmpty);

      await tapToday(tester);
      expect(habits.named('Gym').last7[key()] ?? 0, 0);
    });

    testWidgets('an amount is filled at once and never thrown away', (
      tester,
    ) async {
      final habits = MemoryHabits([water()]);
      await pumpHabits(tester, habits);
      await tap(tester, find.byTooltip('Calendar'));
      await tapToday(tester);
      expect(habits.named('Water').last7[key()], 8);

      await tapToday(tester);
      expect(habits.named('Water').last7[key()], 8);
      expect(find.byType(HabitLoggingSheet), findsOneWidget);
    });

    testWidgets('a limit is never filled by a tap', (tester) async {
      final habits = MemoryHabits([limit()]);
      await pumpHabits(tester, habits);
      await tap(tester, find.byTooltip('Calendar'));
      await tapToday(tester);
      expect(habits.logs, isEmpty);
      expect(find.byType(HabitLoggingSheet), findsOneWidget);
    });

    testWidgets('an exact goal is taken back by a tap', (tester) async {
      final habits = MemoryHabits([exact(5)]);
      await pumpHabits(tester, habits);
      await tap(tester, find.byTooltip('Calendar'));
      await tapToday(tester);
      expect(habits.named('Laps').last7, isEmpty);
    });

    testWidgets('a line follows what its own month asked', (tester) async {
      final now = DateTime.now();
      final month = DateTime(now.year, now.month);
      final before = DateTime(now.year, now.month - 1);
      final length = DateTime(now.year, now.month, 0).day;
      final habit =
          make(
            'Swim',
            frequency: HabitFrequencyType.repeatsInPeriod,
            goal: 2,
            start: before,
            days: {dateKey(before): 1, dateKey(month): 1},
          ).copyWith(
            previousRules: [
              HabitRule(
                until: month,
                type: HabitType.yesNo,
                target: 1,
                cycleStart: before,
              ),
            ],
          );
      await pumpHabits(tester, MemoryHabits([habit]));
      await tap(tester, find.byTooltip('Calendar'));
      expect(find.text('1 day'), findsOneWidget);
      await tap(tester, find.bySemanticsLabel('Previous month'));
      expect(find.text('1 of $length days'), findsOneWidget);
    });

    testWidgets('a day says rest and what it holds', (tester) async {
      final now = DateTime.now();
      final habit = water(3).copyWith(
        frequencyType: HabitFrequencyType.specificDays,
        weekDays: {now.weekday},
      );
      await pumpHabits(tester, MemoryHabits([habit]));
      await tap(tester, find.byTooltip('Calendar'));
      final cells = tester.widgetList<HabitDayCell>(find.byType(HabitDayCell));
      String said(int day) => cells
          .where((cell) => cell.day == day)
          .map((cell) => cell.label)
          .firstWhere((label) => label.contains('$day '));
      expect(said(now.day), endsWith(', 3 of 8 glasses'));
      expect(said(now.day > 1 ? now.day - 1 : 2), endsWith(', Rest'));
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

  testWidgets('a new habit shows without a message', (tester) async {
    final habits = MemoryHabits();
    await pumpHabits(tester, habits);
    await tap(tester, find.byTooltip('Add habit'));
    await tester.enterText(find.byType(TextFormField), 'Run');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      await tap(tester, find.byTooltip('Next'));
    }
    await tap(tester, find.text('Create habit'));
    expect(find.text('Run'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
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
        await tap(tester, find.byIcon(Icons.add_rounded).last);
        await look();
        await tap(tester, find.byType(HueCircle));
        await look();
        await tap(tester, find.byIcon(Icons.arrow_back_rounded));
        await tap(tester, find.byIcon(Icons.arrow_back_rounded));
        final next = find.byIcon(Icons.arrow_forward_rounded);
        await tap(tester, next);
        Finder option(int index) => find
            .descendant(
              of: find.byType(NumerModeSwitch).first,
              matching: find.byType(NumerPressable),
            )
            .at(index);
        for (final index in [1, 2]) {
          await tap(tester, option(index));
          await look();
        }
        await tap(tester, next);
        for (final index in [1, 2, 0]) {
          await tap(tester, option(index));
          await look();
        }
        await tap(tester, next);
        await look();
      });
    }
  });
}
