import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/home/faces/gpa/gpa_course_strip.dart';
import 'package:numer_app/features/home/faces/gpa/gpa_face.dart';
import 'package:numer_app/features/home/faces/gpa/gpa_face_data.dart';
import 'package:numer_app/features/home/faces/gpa/gpa_face_view.dart';
import 'package:numer_app/features/home/grid/home_widget.dart';

import 'face_fit_harness.dart';

GpaFaceData _data({
  double? gpa = 3.42,
  double? cgpa = 3.31,
  double? target,
  int courses = 2,
}) => GpaFaceData(
  semester: 'Fall 2026',
  gpa: gpa,
  cgpa: cgpa,
  target: target,
  credits: 22,
  courses: [
    for (var i = 0; i < courses; i++)
      GpaFaceCourse(name: 'Course$i', letter: 'B', credits: 6),
  ],
);

CourseResult _course(String id, String? letter, double? points) => CourseResult(
  id: id,
  name: id,
  code: '',
  credits: 6,
  letter: letter,
  points: points,
);

void main() {
  testFaceFits('gpa', (size) => GpaFaceExample(size: size));
  testFaceFits(
    'gpa without a target',
    (size) => GpaFaceView(size: size, data: _data(courses: 5)),
  );
  testFaceFits(
    'gpa without grades',
    (size) => GpaFaceView(size: size, data: _data(gpa: null, courses: 0)),
  );

  test('only graded courses are shown and one of them is the best', () {
    final data = GpaFaceData.of(
      GradesOverview(
        current: SemesterResult(
          id: 's',
          name: 'Fall',
          gpa: 3.5,
          credits: 18,
          courses: [
            _course('a', 'B', 3),
            _course('b', 'A', 4),
            _course('c', 'A', 4),
            _course('d', null, null),
            _course('e', 'P', null),
          ],
        ),
      ),
    );
    expect(data.courses.map((c) => c.name), ['a', 'b', 'c', 'e']);
    expect(data.courses.where((c) => c.isBest).map((c) => c.name), ['b']);
  });

  test('a long name gives way to the code and then to its first words', () {
    GpaFaceCourse named(String name, [String code = '']) =>
        GpaFaceCourse(name: name, code: code, letter: 'A', credits: 6);
    expect(named('Physics').nameIn(8), 'Physics');
    expect(named('Linear algebra', 'MATH 273').nameIn(8), 'MATH 273');
    expect(named('Art of the novel').nameIn(8), 'Art of');
  });

  testWidgets('the distance to the target follows the printed numbers', (
    tester,
  ) async {
    for (final (gpa, target, line) in [
      (3.424, 3.5, '0.08 below target'),
      (3.6, 3.5, '0.10 above target'),
      (3.4999, 3.5, 'On target'),
    ]) {
      await pumpFace(
        tester,
        GpaFaceView(
          size: HomeWidgetSize.small,
          data: _data(gpa: gpa, target: target),
        ),
      );
      expect(find.text(line), findsOneWidget);
    }
  });

  testWidgets('no target leaves no trace of one', (tester) async {
    for (final size in faceSizes) {
      await pumpFace(tester, GpaFaceView(size: size, data: _data()));
      expect(find.textContaining('arget'), findsNothing, reason: '$size');
      expect(find.text('3.31'), findsOneWidget, reason: '$size');
    }
  });

  testWidgets('the courses scroll without turning the page around them', (
    tester,
  ) async {
    final pages = PageController();
    addTearDown(pages.dispose);
    await pumpFace(
      tester,
      PageView(
        controller: pages,
        children: [
          Center(
            child: GpaFaceView(
              size: HomeWidgetSize.medium,
              data: _data(courses: 6),
              onOpen: () {},
            ),
          ),
          const SizedBox(),
        ],
      ),
    );
    final before = tester.getTopLeft(find.text('Course1')).dx;
    await tester.drag(find.text('Course1'), const Offset(-100, 0));
    await tester.pumpAndSettle();
    expect(pages.page, 0);
    // rests with a course at the inset, one step is 84 and a gap of 8
    final moved = before - tester.getTopLeft(find.text('Course1')).dx;
    expect(moved % 92, closeTo(0, 0.5));
    expect(moved, greaterThan(0));

    // courses that fit leave the swipe to the page
    await pumpFace(
      tester,
      PageView(
        controller: pages,
        children: [
          Center(
            child: GpaFaceView(
              size: HomeWidgetSize.medium,
              data: _data(courses: 3),
              onOpen: () {},
            ),
          ),
          const SizedBox(),
        ],
      ),
    );
    await tester.drag(find.text('Course1'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(pages.page, 1);
  });

  testWidgets('neither end of the courses turns the page', (tester) async {
    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      final pages = PageController(initialPage: 1);
      addTearDown(pages.dispose);
      await pumpFace(
        tester,
        PageView(
          key: ValueKey(platform),
          controller: pages,
          children: [
            const SizedBox(),
            for (final size in [HomeWidgetSize.medium, HomeWidgetSize.large])
              Center(
                child: GpaFaceView(
                  size: size,
                  data: _data(courses: 9),
                  onOpen: () {},
                ),
              ),
            const SizedBox(),
          ],
        ),
        platform: platform,
      );
      for (final page in [1, 2]) {
        pages.jumpToPage(page);
        await tester.pumpAndSettle();
        final strip = find.byType(GpaStrip);
        // the first drag of each direction starts at an end of the list
        for (final dx in [300.0, -300.0, -300.0, -300.0, -300.0, -300.0]) {
          await tester.fling(strip, Offset(dx, 0), 1500);
          await tester.pumpAndSettle();
          expect(pages.page, page, reason: '$platform $dx');
        }
        final list = tester.state<ScrollableState>(
          find.descendant(of: strip, matching: find.byType(Scrollable)),
        );
        expect(list.position.pixels, list.position.maxScrollExtent);
      }
    }
  });

  testWidgets('the tile and a course both open gpa', (tester) async {
    var opened = 0;
    await pumpFace(
      tester,
      GpaFaceView(
        size: HomeWidgetSize.large,
        data: _data(),
        onOpen: () => opened++,
      ),
    );
    await tester.tap(find.text('Fall 2026'));
    await tester.tap(find.text('Course0'));
    await tester.pumpAndSettle();
    expect(opened, 2);
    expect(find.bySemanticsLabel('Course0, B, 6 credits'), findsOneWidget);
  });

  testWidgets('credits are written the way the gpa is', (tester) async {
    await pumpFace(
      tester,
      const GpaFaceView(
        size: HomeWidgetSize.large,
        data: GpaFaceData(gpa: 3.5, cgpa: 3.5, credits: 1.5),
      ),
      locale: const Locale('ru'),
    );
    expect(find.text('1,5 кредита'), findsOneWidget);
  });

  testWidgets('a semester of passes has grades and no gpa', (tester) async {
    await pumpFace(
      tester,
      const GpaFaceView(
        size: HomeWidgetSize.small,
        data: GpaFaceData(
          courses: [GpaFaceCourse(name: 'Sport', letter: 'P', credits: 2)],
        ),
      ),
    );
    expect(find.text('No GPA yet'), findsOneWidget);
    expect(find.text('No grades yet'), findsNothing);
  });
}
