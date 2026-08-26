import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:numer_app/shared/widgets/title_button.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    String? label,
    bool isOpen = false,
  }) => tester.pumpWidget(
    MaterialApp(
      home: Center(
        child: SizedBox(
          width: 200,
          child: TitleButton(
            label: label ?? 'Fall 2026',
            isOpen: isOpen,
            onTap: () {},
          ),
        ),
      ),
    ),
  );

  double turns(WidgetTester tester) =>
      tester.widget<AnimatedRotation>(find.byType(AnimatedRotation)).turns;

  testWidgets('the arrow turns up while open', (tester) async {
    await pump(tester);
    expect(turns(tester), 0);

    await pump(tester, isOpen: true);
    expect(turns(tester), 0.5);
  });

  testWidgets('a long name is cut and keeps its arrow', (tester) async {
    await pump(tester, label: 'A very long group name that never ends');
    expect(tester.takeException(), isNull);

    final button = tester.getRect(find.byType(TitleButton));
    final arrow = tester.getRect(find.byType(Icon));
    expect(arrow.right, lessThanOrEqualTo(button.right));
  });
}
