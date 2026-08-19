import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/habits/create/habit_form_parts.dart';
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
}
