import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_ui/numer_ui.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    required bool isOn,
    ValueChanged<bool>? onChanged,
    bool isStill = false,
  }) => tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: isStill),
        child: Center(
          child: NumerBell(
            isOn: isOn,
            label: 'Remind me',
            onChanged: onChanged,
          ),
        ),
      ),
    ),
  );

  double angle(WidgetTester tester) => tester
      .widget<RotationTransition>(
        find.descendant(
          of: find.byType(NumerBell),
          matching: find.byType(RotationTransition),
        ),
      )
      .turns
      .value;

  testWidgets('it asks for the other state and rings once it is on', (
    tester,
  ) async {
    bool? asked;
    await pump(tester, isOn: false, onChanged: (isOn) => asked = isOn);
    await tester.tap(find.byType(NumerBell));
    expect(asked, isTrue);

    await pump(tester, isOn: true, onChanged: (_) {});
    await tester.pump(const Duration(milliseconds: 80));
    expect(angle(tester), isNot(0));
    expect(find.byIcon(Icons.notifications_rounded), findsOneWidget);
    await tester.pumpAndSettle();
    expect(angle(tester), closeTo(0, 0.0001));
  });

  testWidgets('without motion it only fills', (tester) async {
    await pump(tester, isOn: false, isStill: true, onChanged: (_) {});
    await pump(tester, isOn: true, isStill: true, onChanged: (_) {});
    await tester.pump(const Duration(milliseconds: 80));
    expect(angle(tester), 0);
  });
}
