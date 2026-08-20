import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/habits/create/habit_course_choices.dart';
import 'package:numer_app/features/habits/create/habit_form.dart';
import 'package:numer_app/features/habits/create/habit_form_parts.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/choice_mark.dart';
import 'package:numer_ui/numer_ui.dart';

void main() {
  testWidgets('the line under a course has its colour', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NumerTheme.build(
          seed: Colors.indigo,
          brightness: Brightness.light,
        ),
        home: Scaffold(
          body: HabitChoice(
            label: 'Algebra',
            isSelected: true,
            color: Colors.orange,
            onTap: () {},
          ),
        ),
      ),
    );

    final line = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(ChoiceMark),
        matching: find.byType(DecoratedBox),
      ),
    );
    expect((line.decoration as BoxDecoration).color, Colors.orange);
  });

  testWidgets('the line is centred under the words, not the icon', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: HabitChoice(
              label: 'Study',
              isSelected: true,
              leading: const Icon(Icons.school_outlined),
              onTap: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getCenter(find.byType(ChoiceMark)).dx,
      tester.getCenter(find.text('Study')).dx,
    );
  });

  testWidgets('a course not chosen yet shows a stub of its line', (
    tester,
  ) async {
    double shown() => tester
        .widget<Transform>(
          find
              .ancestor(
                of: find.byType(ChoiceMark),
                matching: find.byType(Transform),
              )
              .first,
        )
        .transform
        .storage[0];
    final form = HabitForm();
    addTearDown(form.dispose);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ListenableBuilder(
            listenable: form,
            builder: (context, _) => HabitCourseChoices(
              form: form,
              courses: const [
                Course(
                  id: 'algebra',
                  name: 'Algebra',
                  day: 'Mon',
                  start: '09:00',
                  end: '10:00',
                  colorValue: 0xFF2196F3,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    var widest = 0.0;
    for (var tick = 0; tick < 30; tick++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (shown() > widest) widest = shown();
    }
    expect(widest, greaterThan(0.6));
    await tester.pumpAndSettle();
    expect(shown(), closeTo(0.3, 0.01));

    await tester.tap(find.text('Algebra'));
    await tester.pumpAndSettle();
    expect(shown(), closeTo(1, 0.01));
  });
}
