import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/features/habits/create/habit_schedule_step.dart';
import 'package:numer_app/shared/widgets/choice_mark.dart';

import 'habits_harness.dart';

DateTime day(int ago) => DateTime.now().startOfDay.addDays(-ago);

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<MemoryHabits> open(
  WidgetTester tester,
  Habit habit, {
  Size size = const Size(390, 844),
  double textScale = 1,
  Locale locale = const Locale('en'),
}) async {
  final habits = MemoryHabits([habit]);
  await pumpHabits(
    tester,
    habits,
    size: size,
    textScale: textScale,
    locale: locale,
  );
  final page = tester.element(find.byType(HabitsScreen));
  unawaited(showEditHabitSheet(page, habit));
  await tester.pumpAndSettle();
  return habits;
}

Finder inSheet(String text) =>
    find.descendant(of: find.byType(EditHabitSheet), matching: find.text(text));

bool canSave(WidgetTester tester) =>
    tester
        .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'))
        .onPressed !=
    null;

const starts = 'Today is already logged, so this starts tomorrow';

void main() {
  testWidgets('another category brings its colour and icon', (tester) async {
    final habits = await open(tester, make('Read', category: 'Reading'));
    // gone from this device, but still what the habit has
    expect(inSheet('Reading'), findsOneWidget);
    await tap(tester, inSheet('Sports'));
    await tap(tester, inSheet('Reading'));
    expect(canSave(tester), isFalse);

    await tap(tester, inSheet('Sports'));
    await tap(tester, inSheet('Save'));

    final habit = habits.named('Read');
    expect(habit.category, 'Sports');
    expect(habit.iconCodePoint, Icons.fitness_center_outlined.codePoint);
    expect(habit.color, isNot(Colors.indigo));
  });

  testWidgets('the tracking changes and is saved where it changed', (
    tester,
  ) async {
    final habits = await open(
      tester,
      make('Read', days: {dateKey(day(0)): 1, dateKey(day(1)): 1}),
    );
    await tap(tester, inSheet('How to track it'));
    await tap(tester, inSheet('Amount'));
    // an amount asks for its goal first
    expect(canSave(tester), isFalse);
    await tester.enterText(
      find.byKey(const ValueKey('habit_value_input')).last,
      '20',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Back'));
    expect(inSheet(starts), findsOneWidget);
    await tap(tester, inSheet('Save'));

    final habit = habits.named('Read');
    expect(habit.type, HabitType.numeric);
    expect(habit.targetValue, 20);
    expect(habit.isDoneOn(day(0)), isTrue);
    expect(habit.isDoneOn(day(1)), isTrue);
    expect(find.byType(EditHabitSheet), findsNothing);
  });

  testWidgets('chosen days need at least one', (tester) async {
    final habits = await open(tester, make('Read'));
    await tap(tester, inSheet('Frequency'));
    await tap(tester, inSheet('Specific days'));
    expect(canSave(tester), isFalse);
    await tap(tester, find.byTooltip('Back'));
    expect(inSheet('No days chosen'), findsOneWidget);
    expect(canSave(tester), isFalse);

    await tap(tester, inSheet('Frequency'));
    await tap(tester, find.bySemanticsLabel('Monday'));
    await tap(tester, inSheet('Save'));

    expect(habits.named('Read').weekDays, {DateTime.monday});
    expect(habits.named('Read').ruleOn(day(1)).days, isEmpty);
  });

  testWidgets('a cycle stays until another frequency is chosen', (
    tester,
  ) async {
    final habits = await open(
      tester,
      make('Gym', frequency: HabitFrequencyType.interval, work: 2, goal: 1),
    );
    await tap(tester, inSheet('Frequency'));
    expect(
      find.descendant(
        of: find.byType(EditHabitSheet),
        matching: find.byType(ChoiceMark),
      ),
      findsNothing,
    );
    expect(canSave(tester), isFalse);
    await tap(tester, inSheet('Every day'));
    await tap(tester, inSheet('Save'));
    expect(habits.named('Gym').frequencyType, HabitFrequencyType.daily);
  });

  testWidgets('an end date is set and taken away', (tester) async {
    final habits = await open(tester, make('Read', end: day(-3)));
    await tap(tester, find.byTooltip('Remove the end date'));
    await tap(tester, inSheet('Save'));
    expect(habits.named('Read').endDate, isNull);

    final page = tester.element(find.byType(HabitsScreen));
    unawaited(showEditHabitSheet(page, habits.named('Read')));
    await tester.pumpAndSettle();
    await tap(tester, inSheet('End date'));
    await tap(tester, inSheet('Select'));
    await tap(tester, inSheet('Save'));
    expect(habits.named('Read').endDate, day(-30));
  });

  testWidgets('the start cannot pass a logged day', (tester) async {
    final habits = await open(
      tester,
      make('Read', days: {'2026-02-10': 1}, start: DateTime(2026, 2, 3)),
    );
    await tap(tester, inSheet('Start date'));
    await tap(tester, inSheet('11'));
    await tap(tester, inSheet('Select'));
    expect(canSave(tester), isFalse);

    await tap(tester, inSheet('Start date'));
    await tap(tester, inSheet('10'));
    await tap(tester, inSheet('Select'));
    await tap(tester, inSheet('Save'));
    expect(habits.named('Read').startDate, DateTime(2026, 2, 10));
  });

  testWidgets('back goes one step back and a tap outside closes', (
    tester,
  ) async {
    final habits = MemoryHabits([make('Read')]);
    await pumpHabits(tester, habits);
    await tap(tester, find.text('Read'));
    await tap(tester, find.byTooltip('Edit'));
    await tap(tester, inSheet('Frequency'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(inSheet('Edit habit'), findsOneWidget);

    await tap(tester, inSheet('Frequency'));
    await tester.tapAt(const Offset(195, 60));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(HabitsScreen), findsOneWidget);
  });

  for (final locale in ['en', 'ru', 'kk']) {
    testWidgets('every step fits in $locale at 320 and 1.3', (tester) async {
      await open(
        tester,
        make('Water', type: HabitType.numeric, target: 8, unit: 'glasses'),
        size: const Size(320, 640),
        textScale: 1.3,
        locale: Locale(locale),
      );
      for (var row = 0; row < 4; row++) {
        await tap(tester, find.byType(HabitValueRow).at(row));
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(BottomSheet)).height,
          lessThanOrEqualTo(640 * 0.8 + 0.1),
        );
        await tap(tester, find.byIcon(Icons.arrow_back_rounded));
      }
    });
  }
}
