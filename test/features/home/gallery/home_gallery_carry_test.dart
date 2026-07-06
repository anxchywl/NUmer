import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/home/gallery/home_gallery_wall.dart';
import 'package:numer_app/features/home/home.dart';

import '../home_harness.dart';

void main() {
  for (final (name, leave) in <(String, Future<void> Function(WidgetTester))>[
    ('back', (tester) async => tester.binding.handlePopRoute()),
    (
      'a change of account',
      (tester) async => tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .popUntil((route) => route.isFirst),
    ),
  ]) {
    testWidgets('$name during a carry closes only the sheet', (tester) async {
      phoneSize(tester);
      final home = HomeHarness();
      await home.pump(tester);
      home.grid(tester).enterEdit();
      await waitHome(tester);
      await tester.tapAt(home.screen(tester).anchors.plusRect!.center);
      await waitHome(tester);
      final finger = await tester.startGesture(
        tester.getCenter(find.text('preview habits small')),
      );
      await tester.pump(const Duration(milliseconds: 400));
      await finger.moveBy(const Offset(0, 40));
      await waitHome(tester, 5);
      expect(home.grid(tester).heldId, 5);

      await leave(tester);
      await waitHome(tester);
      await finger.up();
      await waitHome(tester);

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(HomeGalleryWall), findsNothing);
      expect(home.grid(tester).heldId, isNull);
      expect(home.grid(tester).drag.isActive, isFalse);
      expect(tester.takeException(), isNull);
    });
  }
}
