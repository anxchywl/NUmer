import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/home/tour/home_tour.dart';
import 'package:numer_app/shared/launch/entrance.dart';

import '../home_fakes.dart';
import '../home_harness.dart';
import 'tour_harness.dart';

const _playing = Entrance(EntrancePhase.playing, firstRun: true);

void main() {
  EntranceController launch({bool firstRun = true}) {
    final entrance = EntranceController(
      Entrance(EntrancePhase.waiting, firstRun: firstRun),
    );
    addTearDown(entrance.dispose);
    return entrance;
  }

  testWidgets('the first run shows it a moment after the picture', (
    tester,
  ) async {
    final tour = TourHarness();
    final entrance = launch();
    await tour.pump(tester, stored: const {}, entrance: entrance);
    expect(find.byType(FirstRunCreditsGate, skipOffstage: false), findsNothing);
    entrance.value = _playing;
    await waitTour(tester, 20);
    expect(tourLayer, findsNothing);

    entrance.value = const Entrance(EntrancePhase.done, firstRun: true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(tourLayer, findsNothing);
    expect(tour.gate.isOpen, isFalse);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump();
    expect(tourLayer, findsOneWidget);
  });

  testWidgets('an account that only updated the app never sees it', (
    tester,
  ) async {
    final tour = TourHarness();
    final entrance = launch(firstRun: false);
    await tour.pump(tester, stored: const {}, entrance: entrance);
    entrance.value = const Entrance(EntrancePhase.playing);
    await waitTour(tester);
    entrance.value = homeReady;
    await tour.open(tester);

    expect(tourLayer, findsNothing);
    expect(tour.gate.isOpen, isTrue);
    expect(
      find.byType(FirstRunCreditsGate, skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('closing the app during the picture keeps it for the next one', (
    tester,
  ) async {
    final tour = TourHarness();
    await tour.pump(tester, stored: const {}, entrance: launch());
    await tester.pumpWidget(const SizedBox());

    expect(tour.home.layout.isTourDue('u1'), isTrue);
    expect(tour.home.layout.isTourDue('u2'), isFalse);
  });

  testWidgets('a tour that was seen does not come back', (tester) async {
    final tour = TourHarness();
    await tour.pump(
      tester,
      stored: const {...tourDue, 'home_tour_done_v1_u1': true},
    );
    await tour.open(tester);
    expect(tourLayer, findsNothing);
    expect(tour.gate.isOpen, isTrue);
  });

  testWidgets('a running session puts it off', (tester) async {
    final state = FakeState()..timerRunning = {'c': true};
    final tour = TourHarness(home: HomeHarness(state: state));
    await tour.pump(tester);
    await tour.open(tester);
    expect(tourLayer, findsNothing);
    expect(tour.gate.isOpen, isTrue);
    expect(tour.home.layout.isTourDue('u1'), isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('one widget has no second place, so there is no tour', (
    tester,
  ) async {
    final tour = TourHarness();
    await tour.pump(
      tester,
      stored: const {
        ...tourDue,
        'home_layout_v1_u1': '[{"id":1,"kind":"today","size":"small"}]',
      },
    );
    await tour.open(tester);
    expect(tourLayer, findsNothing);
    expect(tour.gate.isOpen, isTrue);
  });

  testWidgets('another account ends it and it stays planned', (tester) async {
    final tour = TourHarness();
    await tour.pump(tester);
    await tour.open(tester);
    await tour.goTo(tester, HomeTourStep.add);

    tour.home.auth.switchTo('u2');
    await waitTour(tester);

    expect(tourLayer, findsNothing);
    expect(tour.home.layout.isTourDue('u1'), isTrue);
    expect(tour.home.layout.isTourDone('u2'), isFalse);
    expect(tour.gate.isOpen, isTrue);
  });

  testWidgets('a page opened over home ends it at once', (tester) async {
    final tour = TourHarness();
    await tour.pump(tester);
    await tour.open(tester);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => const Text('module')),
    );
    await tester.pump();
    await tester.pump();
    expect(tourLayer, findsNothing);
    expect(tour.home.layout.isTourDue('u1'), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('module'), findsOneWidget);
  });

  testWidgets('another tab ends it at once', (tester) async {
    final tour = TourHarness();
    final pages = PageController();
    addTearDown(pages.dispose);
    await tour.pump(
      tester,
      wrap: (home) => PageView(
        controller: pages,
        children: [home, const Text('other tab')],
      ),
    );
    await tour.open(tester);
    expect(tourLayer, findsOneWidget);

    pages.jumpToPage(1);
    await tester.pump();
    await tester.pump();
    expect(tourLayer, findsNothing);
    expect(tour.gate.isOpen, isTrue);
  });

  testWidgets('turning the phone keeps the light on its target', (
    tester,
  ) async {
    final tour = TourHarness();
    await tour.pump(tester);
    await tour.open(tester);
    await tour.goTo(tester, HomeTourStep.move);

    tester.view.physicalSize = const Size(844, 390);
    await waitTour(tester);

    final bubble = tester.getRect(tourBubble);
    final target = tour.home.tile(tester, 2);
    expect(bubble.overlaps(target), isFalse);
    expect(const Rect.fromLTWH(0, 0, 844, 390).contains(bubble.center), isTrue);
    expect(find.text('Make Home yours'), findsOneWidget);
  });

  testWidgets('leaving the app in the middle changes nothing', (tester) async {
    final tour = TourHarness();
    await tour.pump(tester);
    await tour.open(tester);
    await tour.goTo(tester, HomeTourStep.widgets);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await waitTour(tester);
    expect(find.text('Your widgets'), findsOneWidget);
    await tester.tap(find.byTooltip('Continue'));
    await waitTour(tester);
    expect(find.text('Make Home yours'), findsOneWidget);
  });
}
