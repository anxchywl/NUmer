import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/history/history.dart';
import 'package:numer_app/features/study/semester_curve.dart';
import 'package:numer_app/features/study/semester_dot.dart';
import 'package:numer_app/features/study/semester_line.dart';
import 'package:numer_app/features/study/semester_study.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';

// newest first
List<SemesterResult> _semesters(List<double?> gpas) => [
  for (final (index, gpa) in gpas.indexed)
    SemesterResult(
      id: '$index',
      name: 'S$index',
      gpa: gpa,
      credits: 6,
      courses: const [],
    ),
];

Future<List<String>> _pump(
  WidgetTester tester,
  List<SemesterResult> semesters,
) async {
  final picked = <String>[];
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(390, 400);
  addTearDown(tester.view.reset);
  var chosen = '0';
  await tester.pumpWidget(
    MaterialApp(
      theme: NumerTheme.build(seed: Colors.blue, brightness: Brightness.light),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => SemesterLine(
            semesters: semesters,
            chosen: chosen,
            drawn: kAlwaysCompleteAnimation,
            onPick: (id) => setState(() {
              chosen = id;
              picked.add(id);
            }),
            onSettled: () {},
          ),
        ),
      ),
    ),
  );
  return picked;
}

StudySession _session(String course, DateTime day, {int hours = 1}) =>
    StudySession(
      id: '$course$day',
      courseId: course,
      start: day,
      end: day.add(Duration(hours: hours)),
    );

void main() {
  testWidgets('many semesters scroll and open at the chosen one', (
    tester,
  ) async {
    final picked = await _pump(
      tester,
      _semesters([3.6, 4, 3.4, 3.5, 3.8, 3.3, 3.5]),
    );
    expect(tester.getCenter(find.text('S0')).dx, inInclusiveRange(200, 390));
    expect(tester.getCenter(find.text('S6')).dx, isNegative);

    await tester.drag(find.text('S0'), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(picked, isEmpty);

    await tester.tap(find.text('S5'));
    await tester.pumpAndSettle();
    expect(picked, ['5']);
  });

  testWidgets('a semester without a gpa can still be picked', (tester) async {
    final picked = await _pump(tester, _semesters([null, 3.5, null]));

    await tester.tap(find.text('S2'));
    await tester.pumpAndSettle();

    expect(picked, ['2']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the dot is pulled along the line and lands on a semester', (
    tester,
  ) async {
    final picked = await _pump(tester, _semesters([3.6, 4, 3.4]));
    final dot = find.byType(SemesterDot);
    final start = tester.getCenter(dot);

    final finger = await tester.startGesture(start);
    for (var i = 0; i < 10; i++) {
      await finger.moveBy(const Offset(-16, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pump(const Duration(milliseconds: 300));
    final held = tester.getCenter(dot);
    expect(held.dx, closeTo(start.dx - 160, 1));
    expect(held.dy, isNot(closeTo(start.dy, 1)));
    expect(picked.last, '1');

    await finger.up();
    await tester.pumpAndSettle();
    expect(tester.getCenter(dot).dx, closeTo(195, 1));
  });

  testWidgets('a dot held at the edge carries a long line on', (tester) async {
    final picked = await _pump(
      tester,
      _semesters([3.6, 4, 3.4, 3.5, 3.8, 3.3, 3.5]),
    );
    final dot = find.byType(SemesterDot);

    final finger = await tester.startGesture(tester.getCenter(dot));
    for (var i = 0; i < 32; i++) {
      await finger.moveBy(const Offset(-10, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    for (var i = 0; i < 120; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(picked.last, '6');

    await finger.up();
    await tester.pumpAndSettle();
    expect(find.text('S6').hitTestable(), findsOneWidget);
  });

  test('the curve goes through its points and stays level outside', () {
    const curve = SemesterCurve([Offset(10, 80), Offset(110, 40)], 90);

    expect(curve.heightAt(0), 80);
    expect(curve.heightAt(60), closeTo(60, 0.01));
    expect(curve.heightAt(110), closeTo(40, 0.01));
    expect(curve.heightAt(200), 40);
    expect(const SemesterCurve([], 90).heightAt(5), 90);
  });

  testWidgets('no gpa at all draws no line', (tester) async {
    await _pump(tester, _semesters([null, null]));

    expect(tester.takeException(), isNull);
  });

  test('a semester counts only its own courses, by weeks', () {
    final start = DateTime(2026, 1, 12, 10);
    final study = SemesterStudy.of(
      StudySessions([
        _session('a', DateTime(2026, 1, 27, 10), hours: 2),
        _session('other', DateTime(2026, 1, 20, 10)),
        _session('b', DateTime(2026, 1, 13, 10)),
        _session('a', start),
      ]),
      {'a', 'b'},
    );

    expect(study.byCourse, {'a': 3 * 3600, 'b': 3600});
    expect(study.bars, [2 * 3600, 0, 2 * 3600]);
    expect(study.total, 4 * 3600);
  });

  test('a long semester keeps to nine bars', () {
    final study = SemesterStudy.of(
      StudySessions([
        _session('a', DateTime(2026, 5, 20)),
        _session('a', DateTime(2026, 1, 12)),
      ]),
      {'a'},
    );

    expect(study.bars.length, lessThanOrEqualTo(9));
    expect(study.bars.first, 3600);
    expect(study.bars.last, 3600);
  });

  test('a semester without study is empty', () {
    final study = SemesterStudy.of(const StudySessions([]), {'a'});

    expect(study.total, 0);
    expect(study.bars, isEmpty);
  });
}
