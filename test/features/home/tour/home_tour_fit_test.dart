import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/home/tour/home_tour.dart';
import 'package:numer_app/features/home/tour/home_tour_place.dart';
import 'package:numer_ui/numer_ui.dart';

import 'tour_harness.dart';

const _screens = [
  ('iPhone SE', Size(375, 667), EdgeInsets.only(top: 20), 1.3),
  ('a narrow phone', Size(320, 568), EdgeInsets.only(top: 20), 1.0),
  ('iPhone', Size(390, 844), EdgeInsets.only(top: 47, bottom: 34), 1.3),
  (
    'a narrow phone with large text',
    Size(320, 568),
    EdgeInsets.only(top: 20),
    1.6,
  ),
  ('a phone on its side', Size(667, 375), EdgeInsets.zero, 1.6),
  ('a tablet', Size(820, 1180), EdgeInsets.only(top: 24, bottom: 20), 1.3),
];

Rect _target(WidgetTester tester, TourHarness tour) {
  final anchors = tour.home.screen(tester).anchors;
  return switch (tour.tour(tester).step) {
    HomeTourStep.streak => anchors.streakRect!,
    HomeTourStep.add => anchors.plusRect!,
    HomeTourStep.widgets => anchors.tileRect(1)!,
    HomeTourStep.move => anchors.tileRect(2)!,
  };
}

void main() {
  for (final (name, size, safe, scale) in _screens) {
    for (final (language, brightness) in [
      ('en', Brightness.dark),
      ('ru', Brightness.light),
      ('kk', Brightness.dark),
    ]) {
      testWidgets('the bubble leaves its target free on $name in $language', (
        tester,
      ) async {
        setScreen(tester, size, safe: safe);
        final tour = TourHarness();
        await tour.pump(
          tester,
          locale: Locale(language),
          brightness: brightness,
          textScale: scale,
        );
        await tour.open(tester);
        for (final step in HomeTourStep.values) {
          if (step == HomeTourStep.add) {
            tour.tour(tester).moveForMe();
          } else if (step != HomeTourStep.streak) {
            tour.tour(tester).next();
          }
          await waitTour(tester, 15);
          expect(tour.tour(tester).step, step);

          final bubble = tester.getRect(tourBubble);
          expect(
            bubble.overlaps(_target(tester, tour)),
            isFalse,
            reason: '${step.name}: $bubble',
          );
          expect(bubble.top, greaterThanOrEqualTo(safe.top));
          expect(bubble.bottom, lessThanOrEqualTo(size.height - safe.bottom));
          expect(bubble.left, greaterThanOrEqualTo(0));
          expect(bubble.right, lessThanOrEqualTo(size.width));
          expect(tester.takeException(), isNull);
        }
      });
    }
  }

  testWidgets('the page comes to a widget that is under the tab bar', (
    tester,
  ) async {
    setScreen(
      tester,
      const Size(375, 667),
      safe: const EdgeInsets.only(top: 20),
    );
    final tour = TourHarness();
    await tour.pump(
      tester,
      stored: {
        ...tourDue,
        'home_layout_v1_u1':
            '[{"id":1,"kind":"week","size":"large"},'
            '{"id":2,"kind":"upcoming","size":"large"},'
            '{"id":3,"kind":"today","size":"small"}]',
      },
    );
    await tour.open(tester);
    await tour.goTo(tester, HomeTourStep.move);
    await waitTour(tester, 15);

    final target = _target(tester, tour);
    final barTop = 667 - NumerTabBar.topOf(tester.element(tourLayer));
    expect(target.bottom, lessThanOrEqualTo(barTop));
    expect(target.top, greaterThanOrEqualTo(20));
    expect(tester.getRect(tourBubble).overlaps(target), isFalse);
    expect(tester.takeException(), isNull);
  });

  group('placeHomeTour', () {
    const screen = HomeTourScreen(
      size: Size(390, 844),
      safe: EdgeInsets.only(top: 47),
      barTop: 756,
    );
    HomeTourSpot place(List<Rect> targets) => placeHomeTour(
      targets: targets,
      radius: NumerRadius.tile,
      screen: screen,
      heightOf: (_) => 146,
    );

    test('goes below, then above', () {
      expect(
        place([const Rect.fromLTWH(18, 143, 170, 170)]).side,
        HomeTourSide.below,
      );
      expect(
        place([const Rect.fromLTWH(18, 520, 170, 170)]).side,
        HomeTourSide.above,
      );
    });

    test('takes a smaller target before it covers anything', () {
      const small = Rect.fromLTWH(18, 143, 354, 170);
      final spot = place([const Rect.fromLTWH(18, 143, 354, 560), small]);
      expect(spot.target, small);
    });

    test('docks when nothing fits', () {
      final spot = place([const Rect.fromLTWH(18, 60, 354, 700)]);
      expect(spot.side, HomeTourSide.docked);
      expect(spot.bubble.bottom, lessThanOrEqualTo(844));
    });
  });
}
