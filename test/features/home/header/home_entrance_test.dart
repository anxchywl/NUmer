import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/shared/launch/entrance.dart';

import '../home_harness.dart';

void main() {
  testWidgets('tiles come in one after another and only once', (tester) async {
    final entrance = EntranceController(const Entrance(EntrancePhase.waiting));
    addTearDown(entrance.dispose);
    final home = HomeHarness();
    await home.pump(
      tester,
      wrap: (home) => EntranceScope(controller: entrance, child: home),
    );
    double shown(String text) => tester
        .widgetList<FadeTransition>(
          find.ancestor(
            of: find.text(text, skipOffstage: false),
            matching: find.byType(FadeTransition, skipOffstage: false),
          ),
        )
        .map((fade) => fade.opacity.value)
        .reduce((a, b) => a * b);
    expect(shown('today small'), 0);
    expect(shown('Edit Home'), 0);
    entrance.value = const Entrance(EntrancePhase.playing);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(shown('today small'), greaterThan(shown('upcoming medium')));
    await tester.pumpAndSettle();
    entrance.value = const Entrance(EntrancePhase.done);
    await tester.pump();
    expect(shown('week medium'), 1);

    await tester.drag(find.text('upcoming medium'), const Offset(0, -300));
    await tester.pump();
    expect(shown('today small'), 1);
  });
}
