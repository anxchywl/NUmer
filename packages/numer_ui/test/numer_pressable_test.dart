import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_ui/numer_ui.dart';

double _scale(WidgetTester tester) => tester
    .widget<Transform>(
      find.descendant(
        of: find.byType(NumerPressable),
        matching: find.byType(Transform),
      ),
    )
    .transform
    .storage[0];

Widget _app({VoidCallback? onTap, bool reduced = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduced),
    child: Center(
      child: NumerPressable(
        onTap: onTap,
        semanticLabel: 'Open',
        child: const SizedBox.square(dimension: 60),
      ),
    ),
  ),
);

void main() {
  testWidgets('shrinks while held, springs back and taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_app(onTap: () => taps++));
    final finger = await tester.startGesture(
      tester.getCenter(find.byType(NumerPressable)),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 400));
    expect(_scale(tester), closeTo(0.96, 0.005));
    await finger.up();
    await tester.pumpAndSettle();
    expect(_scale(tester), closeTo(1, 0.001));
    expect(taps, 1);
  });

  testWidgets('reduce motion keeps the size', (tester) async {
    await tester.pumpWidget(_app(onTap: () {}, reduced: true));
    final finger = await tester.startGesture(
      tester.getCenter(find.byType(NumerPressable)),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 400));
    expect(_scale(tester), 1);
    await finger.up();
    await tester.pumpAndSettle();
  });

  testWidgets('is one labelled button', (tester) async {
    await tester.pumpWidget(_app(onTap: () {}));
    expect(
      tester.getSemantics(find.byType(NumerPressable)),
      matchesSemantics(
        label: 'Open',
        isButton: true,
        isEnabled: true,
        hasEnabledState: true,
        hasTapAction: true,
      ),
    );
  });

  testWidgets('a held control does not move the tile around it', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: NumerPressable(
            onTap: () {},
            style: NumerPressStyle.tile,
            child: SizedBox.square(
              dimension: 200,
              child: Center(
                child: NumerPressable(
                  key: const Key('inner'),
                  onTap: () {},
                  child: const SizedBox.square(dimension: 60),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    List<double> scales() => [
      for (final transform in tester.widgetList<Transform>(
        find.descendant(
          of: find.byType(NumerPressable),
          matching: find.byType(Transform),
        ),
      ))
        transform.transform.storage[0],
    ];
    final finger = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('inner'))),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 400));
    expect(scales().first, 1);
    expect(scales().last, closeTo(0.96, 0.005));
    await finger.up();
    await tester.pumpAndSettle();

    final edge = await tester.startGesture(
      tester.getTopLeft(find.byType(NumerPressable).first) + const Offset(8, 8),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 400));
    expect(scales().first, closeTo(0.98, 0.005));
    await edge.up();
    await tester.pumpAndSettle();
  });
}
