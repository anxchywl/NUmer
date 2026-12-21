import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/schedule/data/class_changes.dart';
import 'package:numer_app/features/schedule/data/class_plan.dart';
import 'package:numer_app/features/schedule/data/class_timetable.dart';
import 'package:numer_app/features/schedule/widgets/class_texts.dart';
import 'package:numer_app/features/schedule/widgets/week_grid.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';

import 'schedule_fixture.dart';
import 'schedule_widget_fixture.dart';

final _fall = ClassTerm(
  id: '825',
  from: DateTime.utc(2026, 8, 10),
  to: DateTime.utc(2026, 11, 27),
  courses: const [],
);
final _summer = ClassTerm(
  id: '827',
  from: DateTime.utc(2027, 6, 7),
  to: DateTime.utc(2027, 7, 22),
  courses: const [],
);
final _older = ClassTerm(
  id: '824',
  from: DateTime.utc(2026, 6, 8),
  to: DateTime.utc(2026, 7, 24),
  courses: const [],
);

final _fourTerms = timetable([_summer, term(), _fall, _older]);

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.tap(target);
  await tester.pumpAndSettle();
}

NumerModeSwitch _semesters(WidgetTester tester) =>
    tester.widget<NumerModeSwitch>(find.byType(NumerModeSwitch).first);

void main() {
  testWidgets('the present term leads, even when the next is listed first', (
    tester,
  ) async {
    await openSchedule(tester, shown: _fourTerms, picks: const [physicsPick]);
    expect(_semesters(tester).selected, 1);
    await _tap(tester, find.byTooltip('Build'));
    expect(_semesters(tester).labels, hasLength(4));
    expect(_semesters(tester).selected, 1);
    await _tap(tester, find.text('Fall ’26'));
    expect(_semesters(tester).selected, 2);
    expect(find.text('Nothing yet'), findsOneWidget);
    expect(find.byTooltip('Build'), findsNothing);
    expect(find.byTooltip('Copy variant'), findsNothing);
  });

  testWidgets(
    'between semesters the next opens, and past classes only show details',
    (tester) async {
      await openSchedule(
        tester,
        shown: _fourTerms,
        picks: const [physicsPick],
        now: DateTime.utc(2027, 5, 7),
      );
      expect(_semesters(tester).selected, 0);
      await _tap(tester, find.text('Spring ’27'));
      expect(find.text('23'), findsOneWidget);
      expect(find.byTooltip('Copy variant'), findsNothing);
      await _tap(tester, find.text('PHYS 161').first);
      expect(find.text('Teacher 1L'), findsOneWidget);
      expect(find.byTooltip('Change the time'), findsNothing);
    },
  );

  testWidgets(
    'copy and edit B without changing A, with the chooser still shown',
    (tester) async {
      final plans = await openSchedule(tester, picks: const [physicsPick]);
      expect(_semesters(tester).labels, ['Spring 2027']);
      await _tap(tester, find.byTooltip('Copy variant'));
      expect(plans.picksOf('826~2'), [physicsPick]);
      expect(plans.selectedOf('826'), '826~2');
      expect(find.text('Build'), findsOneWidget);
      expect(_semesters(tester).labels, ['Spring 2027']);

      await _tap(tester, find.text('A'));
      expect(plans.selectedOf('826'), '826');
      expect(find.text('Build'), findsOneWidget);
      await _tap(tester, find.text('B'));
      await _tap(tester, find.text('Lab'));
      await _tap(tester, find.text('15:00'));
      await _tap(tester, find.byTooltip('Save'));
      expect(plans.picksOf('826~2').single.sections['Lb'], '3Lb');
      expect(plans.picksOf('826').single.sections['Lb'], '1Lb');
    },
  );

  testWidgets('a changed class glides within the same week grid', (
    tester,
  ) async {
    final plans = FakePlans([physicsPick])
      ..saved['826~2'] = [
        const ClassPick(
          code: 'PHYS 161',
          color: 0,
          sections: {'L': '1L', 'Lb': '3Lb'},
        ),
      ];
    await openSchedule(tester, stored: plans);
    final lab = find.byKey(ValueKey(blockKey('PHYS 161', 'Lb', 0)));
    final element = tester.element(lab);
    final before = tester.getTopLeft(lab);
    await tester.tap(find.text('B'));
    await tester.pump();
    expect(tester.getTopLeft(lab), before);
    await tester.pump(const Duration(milliseconds: 80));
    final during = tester.getTopLeft(lab);
    await tester.pumpAndSettle();
    final after = tester.getTopLeft(lab);
    expect(during.dx, inExclusiveRange(before.dx, after.dx));
    expect(during.dy, inExclusiveRange(before.dy, after.dy));
    expect(tester.element(lab), same(element));
  });

  testWidgets(
    'four variants fit, deletion asks before closing the gap, and A stays',
    (tester) async {
      final plans = await openSchedule(tester, picks: const [physicsPick]);
      await tester.longPress(find.text('A'));
      await tester.pumpAndSettle();
      expect(find.text('Delete variant A?'), findsNothing);

      for (final letter in ['B', 'C', 'D']) {
        await _tap(tester, find.byTooltip('Copy variant'));
        expect(find.text(letter), findsOneWidget);
      }
      expect(find.byTooltip('Copy variant'), findsNothing);
      await tester.longPress(find.text('B'));
      await tester.pumpAndSettle();
      expect(find.text('Delete variant B?'), findsOneWidget);
      await _tap(tester, find.text('Cancel'));
      expect(plans.idsOf('826'), ['826', '826~2', '826~3', '826~4']);

      await tester.longPress(find.text('B'));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Delete'));
      expect(plans.idsOf('826'), ['826', '826~3', '826~4']);
      expect(find.text('D'), findsNothing);
      expect(find.text('C'), findsOneWidget);
      expect(find.text('Build'), findsOneWidget);
      await _tap(tester, find.byTooltip('Copy variant'));
      expect(plans.idsOf('826'), ['826', '826~3', '826~4', '826~5']);
    },
  );

  testWidgets('only the shown variant acknowledges moved or missing sections', (
    tester,
  ) async {
    final initial = rememberHours([algebraPick], term(), DateTime.utc(2026));
    final plans = FakePlans(initial)
      ..saved['826~2'] = initial
      ..saved['826~3'] = [physicsPick];
    final moved = course('MATH 161', {
      'L': [
        section('2L', [meet(1, 720, 770)]),
      ],
    });
    await openSchedule(
      tester,
      stored: plans,
      shown: timetable([
        term([moved]),
      ]),
    );
    await _tap(tester, find.text('Changed: MATH 161'));
    await tester.tapAt(const Offset(190, 20));
    await tester.pumpAndSettle();
    expect(find.text('Changed: MATH 161'), findsNothing);
    await _tap(tester, find.text('B'));
    expect(find.text('Changed: MATH 161'), findsOneWidget);
    expect(
      plans.picksOf('826~2').single.seen!.atMs,
      DateTime.utc(2026).millisecondsSinceEpoch,
    );
    await _tap(tester, find.text('C'));
    expect(find.text('Choose again: PHYS 161'), findsOneWidget);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets(
      'both choices fit at 320 px and 160% with reduced motion in ${locale.languageCode}',
      (tester) async {
        final plans = FakePlans([physicsPick])..saved['826~2'] = [algebraPick];
        final l10n = await AppLocalizations.delegate.load(locale);
        await openSchedule(
          tester,
          shown: _fourTerms,
          stored: plans,
          locale: locale,
          size: const Size(320, 568),
          scale: 1.6,
          reduceMotion: true,
        );
        final grid = tester.element(find.byType(WeekGrid));
        final date = tester.getTopLeft(find.byType(WeekGrid));
        await tester.tap(find.text('B'));
        await tester.pump();
        expect(tester.element(find.byType(WeekGrid)), same(grid));
        expect(tester.getTopLeft(find.byType(WeekGrid)), date);
        expect(find.text('MATH 161'), findsWidgets);
        await tester.pumpAndSettle();

        expect(find.byTooltip(l10n.scheduleAddVariant), findsOneWidget);
        await _tap(tester, find.text(semesterText(l10n, _older, short: true)));
        expect(find.text(l10n.studyNothingYet), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('a failed local read shows a retry after the skeleton', (
    tester,
  ) async {
    final source = _DelayedTimetable();
    await openSchedule(tester, source: source, settle: false);
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(NumerSkeleton), findsOneWidget);
    source.loading.completeError(const FormatException('invalid timetable'));
    await tester.pumpAndSettle();
    expect(find.text('Could not load the timetable'), findsOneWidget);
    await _tap(tester, find.text('Retry'));
    expect(find.text('Spring 2027'), findsOneWidget);
    expect(find.text('Nothing yet'), findsOneWidget);
  });
}

class _DelayedTimetable extends FakeTimetable {
  _DelayedTimetable() : super(timetable());

  final loading = Completer<ClassTimetable>();

  @override
  Future<ClassTimetable> saved() =>
      reads++ == 0 ? loading.future : Future.value(shown);
}
