import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/courses/widgets/course_swatches.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../../time_zones/session_storage.dart';
import '../study/study_fakes.dart';

Future<StudyState> _open(
  WidgetTester tester, {
  String language = 'en',
  double textScale = 1,
  Brightness brightness = Brightness.light,
  Size size = const Size(390, 844),
}) async {
  final state = StudyState(courses: []);
  await pumpStudy(
    tester,
    state,
    Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => showAddCourseSheet(context),
          child: const Text('open'),
        ),
      ),
    ),
    language: language,
    textScale: textScale,
    brightness: brightness,
    size: size,
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return state;
}

Future<void> _press(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _more(WidgetTester tester, int times) async {
  for (var i = 0; i < times; i++) {
    await _press(tester, find.bySemanticsLabel('More credits'));
  }
}

Future<void> _name(WidgetTester tester, String name) async {
  await tester.enterText(find.byType(TextField), name);
  tester.testTextInput.hide();
  await tester.pumpAndSettle();
}

VoidCallback? _save(WidgetTester tester) =>
    tester.widget<FilledButton>(find.byType(FilledButton)).onPressed;

void main() {
  useSessionStorage();

  testWidgets('a course is added without credits', (tester) async {
    final state = await _open(tester);
    expect(_save(tester), isNull);
    await _name(tester, '  ');
    expect(_save(tester), isNull);

    await _name(tester, 'Algebra ');
    await _press(tester, find.text('Save'));

    final added = state.added.single;
    expect(
      (added.name, added.credits, added.expLevel),
      ('Algebra', null, null),
    );
    expect(find.byType(AddCourseSheet), findsNothing);
  });

  testWidgets('colour, credits and level are kept', (tester) async {
    final state = await _open(tester);
    await _name(tester, 'Algebra');
    expect(tester.getSize(find.bySemanticsLabel('Teal')), const Size(48, 48));
    await _press(tester, find.bySemanticsLabel('Teal'));
    await _more(tester, 6);
    await tester.drag(find.byType(Slider).last, const Offset(400, 0));
    await tester.pumpAndSettle();
    await _press(tester, find.text('Save'));

    final added = state.added.single;
    expect((added.credits, added.expLevel), (6, 5));
    expect(
      added.colorValue,
      courseColorChoices[courseColorNames.indexOf('teal')].toARGB32(),
    );
  });

  testWidgets('credits end at 24 and go back to none', (tester) async {
    final state = await _open(tester);
    await _name(tester, 'Algebra');
    await _more(tester, 26);
    expect(find.text('24'), findsOneWidget);

    for (var i = 0; i < 25; i++) {
      await _press(tester, find.bySemanticsLabel('Fewer credits'));
    }
    await _press(tester, find.text('Save'));
    expect(state.added.single.credits, isNull);
    expect(state.added.single.expLevel, isNull);
  });

  for (final language in ['en', 'ru', 'kk']) {
    testWidgets('fits a small phone in $language', (tester) async {
      await _open(
        tester,
        language: language,
        textScale: 1.3,
        brightness: Brightness.dark,
        size: const Size(320, 640),
      );
      final l10n = lookupAppLocalizations(Locale(language));
      await _press(tester, find.bySemanticsLabel(l10n.creditsMore));

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(BottomSheet)).height,
        lessThanOrEqualTo(640 * 0.8),
      );
    });
  }
}
