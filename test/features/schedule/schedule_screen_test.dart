import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/schedule/data/class_changes.dart';
import 'package:numer_app/features/schedule/data/class_plan.dart';
import 'package:numer_app/features/schedule/widgets/course_line.dart';
import 'package:numer_app/features/schedule/widgets/week_grid.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'schedule_fixture.dart';
import 'schedule_widget_fixture.dart';

const _both = [physicsPick, algebraPick];

void main() {
  testWidgets('it opens on the whole week and a swipe turns it', (
    tester,
  ) async {
    await openSchedule(tester, picks: _both);
    expect(find.text('PHYS 161'), findsNWidgets(3));
    expect(find.text('MATH 161'), findsNWidgets(2));
    expect(find.text('22'), findsOneWidget);
    await tester.fling(find.text('PHYS 161').first, const Offset(-200, 0), 800);
    await tester.pumpAndSettle();
    expect(find.text('29'), findsOneWidget);
    expect(find.text('22'), findsNothing);
  });

  testWidgets('before the term it opens on the first week', (tester) async {
    await openSchedule(tester, picks: _both, now: DateTime.utc(2026, 12, 28));
    expect(find.text('PHYS 161'), findsNWidgets(3));
    expect(find.text('11'), findsWidgets);
    await tester.fling(find.text('PHYS 161').first, const Offset(200, 0), 800);
    await tester.pumpAndSettle();
    expect(find.text('PHYS 161'), findsNWidgets(3));
  });

  testWidgets('a weekend without classes shows the week to come', (
    tester,
  ) async {
    await openSchedule(tester, picks: _both, now: DateTime.utc(2027, 1, 17, 6));
    expect(find.text('22'), findsOneWidget);
  });

  testWidgets('the pencil turns the page into the builder and back', (
    tester,
  ) async {
    await openSchedule(tester, picks: _both);
    final grid = tester.element(find.byType(WeekGrid));
    await tester.tap(find.byTooltip('Build'));
    await tester.pumpAndSettle();
    expect(find.text('Spring ’27'), findsOneWidget);
    expect(find.text('Schedule'), findsNothing);
    expect(find.byType(CourseLine), findsOneWidget);
    expect(tester.element(find.byType(WeekGrid)), same(grid));

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Schedule'), findsOneWidget);
    expect(tester.element(find.byType(WeekGrid)), same(grid));
  });

  testWidgets('as a tab the builder has its own way back', (tester) async {
    await openSchedule(tester, picks: _both, isTab: true);
    expect(find.byType(BackButton), findsNothing);
    await tester.tap(find.byTooltip('Build'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Schedule'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('a break and the exams have no classes', (tester) async {
    await openSchedule(tester, picks: _both, now: DateTime.utc(2027, 3, 1, 6));
    expect(find.text('No classes'), findsOneWidget);
    await openSchedule(tester, picks: _both, now: DateTime.utc(2027, 4, 27, 6));
    await tester.pumpWidget(const SizedBox());
    await openSchedule(tester, picks: _both, now: DateTime.utc(2027, 4, 27, 6));
    expect(find.text('Exams'), findsOneWidget);
  });

  testWidgets('after the exams the archive waits for a semester choice', (
    tester,
  ) async {
    await openSchedule(tester, picks: _both, now: DateTime.utc(2027, 7));
    expect(find.text('Choose a semester'), findsOneWidget);
    await tester.tap(find.text('Spring ’27'));
    await tester.pumpAndSettle();
    expect(find.text('23'), findsOneWidget);
    expect(find.text('PHYS 161'), findsWidgets);
    expect(find.byTooltip('Build'), findsOneWidget);
  });

  testWidgets('a class opens with what the course asks for', (tester) async {
    await openSchedule(tester, picks: _both);
    await tester.tap(find.text('PHYS 161').first);
    await tester.pumpAndSettle();
    expect(find.text('Calculus I'), findsOneWidget);
    expect(find.text('C or higher'), findsOneWidget);
    expect(find.text('SoE'), findsOneWidget);
    await tester.tap(find.byTooltip('Change the time'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Courses'), findsOneWidget);
    expect(find.text('Mon, Wed 09:00'), findsOneWidget);
  });

  testWidgets('a section gone from the timetable is named', (tester) async {
    await openSchedule(
      tester,
      picks: const [
        physicsPick,
        ClassPick(code: 'MATH 161', color: 1, sections: {'L': '9L'}),
      ],
    );
    expect(find.text('Choose again: MATH 161'), findsOneWidget);
  });

  testWidgets('a moved class is told until its change was looked at', (
    tester,
  ) async {
    final moved = course('MATH 161', {
      'L': [
        section('2L', [meet(1, 720, 770, room: '8.105')]),
      ],
    });
    final plans = await openSchedule(
      tester,
      picks: rememberHours(const [algebraPick], term(), DateTime.utc(2026)),
      shown: timetable([
        term([moved]),
      ]),
    );
    await tester.tap(find.text('Changed: MATH 161'));
    await tester.pumpAndSettle();
    expect(find.text('Mon, Wed 11:00 to 11:50, 7E.329'), findsOneWidget);
    expect(find.text('Mon 12:00 to 12:50, 8.105'), findsOneWidget);

    await tester.tapAt(const Offset(195, 40));
    await tester.pumpAndSettle();
    expect(find.text('Changed: MATH 161'), findsNothing);
    expect(plans.picksOf('826').single.seen!.meets['L'], [
      [1, 720, 770, '8.105'],
    ]);
  });

  testWidgets('a course gone from the timetable is removed by hand', (
    tester,
  ) async {
    final plans = await openSchedule(
      tester,
      picks: _both,
      shown: timetable([
        term([algebra]),
      ]),
    );
    expect(find.text('Choose again: PHYS 161'), findsOneWidget);
    await tester.tap(find.byTooltip('Build'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Courses'));
    await tester.pumpAndSettle();
    expect(find.text('Not in the timetable any more'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove the course'));
    await tester.pumpAndSettle();
    expect(find.text('Not in the timetable any more'), findsNothing);
    await tester.tapAt(const Offset(195, 20));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();
    expect(plans.picksOf('826'), [algebraPick]);
  });

  testWidgets('an old timetable says its day', (tester) async {
    await openSchedule(tester, picks: _both);
    expect(find.textContaining('The timetable is from'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await openSchedule(tester, picks: _both, now: DateTime.utc(2026, 12, 28));
    expect(find.textContaining('The timetable is from'), findsNothing);
  });

  testWidgets('from nothing to a saved week', (tester) async {
    final plans = await openSchedule(tester);
    expect(find.text('Nothing yet'), findsOneWidget);
    await tester.tap(find.byTooltip('Build'));
    await tester.pumpAndSettle();
    for (final (query, code) in [('phys', 'PHYS 161'), ('math', 'MATH 161')]) {
      await tester.enterText(find.byType(TextField), query);
      await tester.pumpAndSettle();
      await tester.tap(find.text(code));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Add'));
      await tester.pumpAndSettle();
    }
    await tester.tapAt(const Offset(195, 20));
    await tester.pumpAndSettle();
    // the builder shows the best week only, a swipe leaves it
    List<Object?> hours() => [
      for (final block in tester.widget<WeekGrid>(find.byType(WeekGrid)).blocks)
        (block.key, block.meet.weekday, block.meet.from),
    ];
    final shown = hours();
    await tester.fling(find.byType(WeekGrid), const Offset(-200, 0), 800);
    await tester.pumpAndSettle();
    expect(hours(), shown);
    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();
    expect(plans.picksOf('826'), hasLength(2));
    expect(find.text('Schedule'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the cross takes an opened course out of the week', (
    tester,
  ) async {
    final plans = await openSchedule(
      tester,
      picks: const [physicsPick, algebraPick],
    );
    await tester.tap(find.byTooltip('Build'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove the course'), findsNothing);
    await tester.tap(find.text('Lab'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove the course'));
    await tester.pumpAndSettle();
    expect(find.text('PHYS 161'), findsNothing);
    expect(find.byTooltip('Remove the course'), findsNothing);
    // the saved week changes with the check only
    expect(plans.picksOf('826'), hasLength(2));
    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();
    expect(plans.picksOf('826').single.code, 'MATH 161');
  });

  for (final (now, said) in [
    (DateTime.utc(2027, 1, 1, 1), 'seats left as of 05:00'),
    (DateTime.utc(2027, 1, 2, 1), 'seats left as of Jan 1, 05:00'),
  ]) {
    testWidgets('an opened class says "$said"', (tester) async {
      await openSchedule(tester, picks: const [physicsPick], now: now);
      await tester.tap(find.byTooltip('Build'));
      await tester.pumpAndSettle();
      expect(find.textContaining(said), findsNothing);
      await tester.tap(find.text('Lab'));
      await tester.pumpAndSettle();
      expect(find.textContaining(said).hitTestable(), findsOneWidget);
    });
  }

  testWidgets('a tapped class shows its other times and moves there', (
    tester,
  ) async {
    final plans = await openSchedule(tester, picks: const [physicsPick]);
    await tester.tap(find.byTooltip('Build'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lab'));
    await tester.pumpAndSettle();
    expect(find.text('Tue 10:00'), findsOneWidget);
    await tester.tap(find.text('15:00'));
    await tester.pumpAndSettle();
    expect(find.text('Thu 15:00'), findsOneWidget);
    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();
    expect(plans.picksOf('826').single.sections['Lb'], '3Lb');
  });

  testWidgets('a full class says so across its faded words', (tester) async {
    final full = course('ART 1', {
      'L': [
        section('1L', [meet(1, 600, 780)], taken: 10),
      ],
    });
    await openSchedule(
      tester,
      shown: timetable([
        term([full]),
      ]),
      picks: const [
        ClassPick(code: 'ART 1', color: 0, sections: {'L': '1L'}),
      ],
    );
    expect(find.text('Full'), findsNothing);
    await tester.tap(find.byTooltip('Build'));
    await tester.pumpAndSettle();
    expect(find.text('Full'), findsOneWidget);
    expect(find.text('Lecture'), findsOneWidget);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('fits a small phone with large text, ${locale.languageCode}', (
      tester,
    ) async {
      await openSchedule(
        tester,
        picks: _both,
        locale: locale,
        scale: 1.6,
        size: const Size(320, 568),
      );
      final l10n = await AppLocalizations.delegate.load(locale);
      await tester.tap(find.text('PHYS 161').first);
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(160, 20));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(l10n.buildTitle));
      await tester.pumpAndSettle();
      await tester.tap(find.text('PHYS 161').first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
