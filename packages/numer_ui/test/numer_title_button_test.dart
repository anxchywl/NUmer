import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_ui/numer_ui.dart';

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
          child: NumerTitleButton(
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

  testWidgets('a title that leads to a page has an arrow to the right', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: NumerTitleButton(
            label: 'Exam prep',
            leadsAway: true,
            onTap: () {},
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);

    double shift() =>
        tester.widget<AnimatedSlide>(find.byType(AnimatedSlide)).offset.dx;
    final finger = await tester.startGesture(
      tester.getCenter(find.byType(NumerTitleButton)),
    );
    await tester.pumpAndSettle();
    expect(shift(), greaterThan(0));

    await finger.up();
    await tester.pumpAndSettle();
    expect(shift(), 0);
  });

  testWidgets('a long name is cut and keeps its arrow', (tester) async {
    await pump(tester, label: 'A very long group name that never ends');
    expect(tester.takeException(), isNull);

    final button = tester.getRect(find.byType(NumerTitleButton));
    final arrow = tester.getRect(find.byType(Icon));
    expect(arrow.right, lessThanOrEqualTo(button.right));
  });
}
