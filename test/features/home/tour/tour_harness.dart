import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/home/tour/home_tour.dart';
import 'package:numer_app/features/home/tour/home_tour_bubble.dart';
import 'package:numer_app/features/home/tour/home_tour_gate.dart';
import 'package:numer_app/features/home/tour/home_tour_layer.dart';
import 'package:numer_app/shared/launch/entrance.dart';
import 'package:provider/provider.dart';

import '../home_harness.dart';

const tourDue = {'home_tour_due_v1_u1': true};
const homeReady = Entrance(EntrancePhase.done);

final tourLayer = find.byType(HomeTourLayer);
final tourBubble = find.byType(HomeTourBubble);

// home hops and jiggles for as long as it is asked to, so nothing ever settles
Future<void> waitTour(WidgetTester tester, [int tenths = 10]) async {
  for (var i = 0; i < tenths; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void setScreen(
  WidgetTester tester,
  Size size, {
  EdgeInsets safe = EdgeInsets.zero,
}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.view.padding = tester.view.viewPadding = FakeViewPadding(
    left: safe.left,
    top: safe.top,
    right: safe.right,
    bottom: safe.bottom,
  );
  addTearDown(tester.view.reset);
}

class TourHarness {
  TourHarness({HomeHarness? home}) : home = home ?? HomeHarness();

  final HomeHarness home;
  final gate = HomeTourGate();

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    double textScale = 1,
    Brightness brightness = Brightness.light,
    bool reduceMotion = false,
    Map<String, Object> stored = tourDue,
    EntranceController? entrance,
    Widget Function(Widget home)? wrap,
  }) async {
    if (tester.view.physicalSize.width > 1000) {
      setScreen(
        tester,
        const Size(390, 844),
        safe: const EdgeInsets.only(top: 47, bottom: 34),
      );
    }
    await home.pump(
      tester,
      locale: locale,
      textScale: textScale,
      brightness: brightness,
      reduceMotion: reduceMotion,
      stored: stored,
      wrap: (screen) {
        final gated = Provider<HomeTourGate>.value(value: gate, child: screen);
        final page = wrap?.call(gated) ?? gated;
        if (entrance == null) return page;
        return EntranceScope(controller: entrance, child: page);
      },
    );
  }

  Future<void> open(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 300));
    await waitTour(tester);
  }

  HomeTour tour(WidgetTester tester) => home.screen(tester).tour;

  bool seen() => home.layout.isTourDone('u1');

  // presses the arrows until the step is reached, holds and drags for the last
  Future<void> goTo(WidgetTester tester, HomeTourStep step) async {
    while (tour(tester).step.index < step.index) {
      if (tour(tester).step == HomeTourStep.move) {
        await drag(tester, const Offset(-200, 0));
      } else {
        await tester.tap(find.byTooltip('Continue'));
      }
      await waitTour(tester);
    }
  }

  Future<void> drag(WidgetTester tester, Offset by) async {
    final finger = await tester.startGesture(
      home.tile(tester, tour(tester).tileId!).center,
    );
    await tester.pump(const Duration(milliseconds: 550));
    for (var i = 0; i < 10; i++) {
      await finger.moveBy(by / 10);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await waitTour(tester, 4);
    await finger.up();
    await waitTour(tester, 15);
  }
}
