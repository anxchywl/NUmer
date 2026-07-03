import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/home/gallery/home_gallery_wall.dart';
import 'package:numer_app/features/home/tour/home_tour.dart';

import 'tour_harness.dart';

void main() {
  late TourHarness tour;
  setUp(() => tour = TourHarness());

  testWidgets('it points at the streak first and moves on with the arrows', (
    tester,
  ) async {
    await tour.pump(tester);
    await tour.open(tester);
    expect(find.text('Your streak'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.byTooltip('Back'), findsNothing);

    await tester.tap(find.byTooltip('Continue'));
    await waitTour(tester);
    expect(find.text('Your widgets'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);

    await tester.tap(find.byTooltip('Back'));
    await waitTour(tester);
    expect(find.text('Your streak'), findsOneWidget);
    expect(tour.seen(), isFalse);
  });

  testWidgets('a tap in the light goes on, a tap beside it does nothing', (
    tester,
  ) async {
    await tour.pump(tester);
    await tour.open(tester);

    await tester.tapAt(const Offset(300, 600));
    await waitTour(tester);
    expect(find.text('Your streak'), findsOneWidget);
    expect(tour.home.opened, isEmpty);

    await tester.tapAt(const Offset(60, 90));
    await waitTour(tester);
    expect(find.text('Your widgets'), findsOneWidget);
  });

  testWidgets('skip closes it for good', (tester) async {
    await tour.pump(tester);
    await tour.open(tester);

    await tester.tap(find.text('Skip'));
    await waitTour(tester);

    expect(tourLayer, findsNothing);
    expect(tour.seen(), isTrue);
    expect(tour.gate.isOpen, isTrue);
    await tester.tap(find.text('today small'));
    await tester.pumpAndSettle();
    expect(tour.home.opened, ['today']);
  });

  testWidgets('a real hold and move leads to the plus, which opens the sheet', (
    tester,
  ) async {
    await tour.pump(tester);
    await tour.open(tester);
    await tour.goTo(tester, HomeTourStep.move);
    expect(find.byTooltip('Continue'), findsNothing);

    await tour.drag(tester, const Offset(-190, 0));

    expect(tour.home.kinds.take(2), ['habits', 'today']);
    expect(find.text('Add a widget'), findsOneWidget);
    expect(tour.home.grid(tester).isMenuOpen, isFalse);

    await tester.tapAt(tour.home.screen(tester).anchors.plusRect!.center);
    await waitTour(tester);

    expect(tourLayer, findsNothing);
    expect(find.byType(HomeGalleryWall), findsOneWidget);
    expect(tour.seen(), isTrue);
    expect(tour.gate.isOpen, isFalse);

    Navigator.of(tester.element(find.byType(HomeGalleryWall))).pop();
    await waitTour(tester);
    expect(tour.gate.isOpen, isFalse, reason: 'home is still being edited');
    tour.home.grid(tester).leaveEdit();
    await waitTour(tester);
    expect(tour.gate.isOpen, isTrue);
  });

  testWidgets('a widget put back where it was asks again', (tester) async {
    await tour.pump(tester);
    await tour.open(tester);
    await tour.goTo(tester, HomeTourStep.move);

    await tour.drag(tester, const Offset(0, 12));

    expect(find.text('Now move it'), findsOneWidget);
    expect(
      find.text('Not moved yet. Drag it onto another widget.'),
      findsOneWidget,
    );
    await waitTour(tester, 20);
    expect(find.text('Drag it to a new spot, then let go.'), findsOneWidget);

    await tour.drag(tester, const Offset(-190, 0));
    expect(find.text('Add a widget'), findsOneWidget);
  });

  testWidgets('a quick drop over a new place counts', (tester) async {
    await tour.pump(tester);
    await tour.open(tester);
    await tour.goTo(tester, HomeTourStep.move);

    final finger = await tester.startGesture(tour.home.tile(tester, 2).center);
    await tester.pump(const Duration(milliseconds: 550));
    await finger.moveBy(const Offset(-190, 0));
    await tester.pump(const Duration(milliseconds: 60));
    await finger.moveBy(const Offset(-1, 0));
    await finger.up();
    await waitTour(tester, 15);

    expect(tour.home.kinds.first, 'habits');
    expect(find.text('Add a widget'), findsOneWidget);
  });

  testWidgets('a tap or a swipe on the lit widget only repeats the hint', (
    tester,
  ) async {
    await tour.pump(tester);
    await tour.open(tester);
    await tour.goTo(tester, HomeTourStep.move);
    final at = tour.home.tile(tester, 2).center;

    await tester.tapAt(at);
    await waitTour(tester, 3);
    expect(find.text('Keep holding until the ring fills.'), findsOneWidget);
    expect(tour.home.opened, isEmpty);

    await tester.dragFrom(at, const Offset(0, -200));
    await waitTour(tester, 3);
    expect(tour.home.tile(tester, 2).center, at);
    expect(find.text('Make Home yours'), findsOneWidget);
  });

  testWidgets('no other widget answers while one is lit', (tester) async {
    await tour.pump(tester);
    await tour.open(tester);
    await tour.goTo(tester, HomeTourStep.move);

    await tester.longPressAt(tour.home.tile(tester, 1).center);
    await waitTour(tester, 5);

    expect(tour.home.grid(tester).isMenuOpen, isFalse);
    expect(tour.home.grid(tester).heldId, isNull);
  });

  testWidgets('back from the plus ends editing and lights the widget again', (
    tester,
  ) async {
    await tour.pump(tester);
    await tour.open(tester);
    await tour.goTo(tester, HomeTourStep.add);

    await tester.tap(find.byTooltip('Back'));
    await waitTour(tester, 15);

    expect(tour.home.grid(tester).isEditing, isFalse);
    expect(find.text('Make Home yours'), findsOneWidget);
    await tour.drag(tester, const Offset(190, 0));
    expect(find.text('Add a widget'), findsOneWidget);
  });

  for (final step in HomeTourStep.values) {
    testWidgets('the back button skips it on ${step.name}', (tester) async {
      await tour.pump(tester);
      await tour.open(tester);
      await tour.goTo(tester, step);

      await tester.binding.handlePopRoute();
      await waitTour(tester);

      expect(tourLayer, findsNothing);
      expect(tour.seen(), isTrue);
      expect(tour.home.grid(tester).isEditing, isFalse);
      expect(tour.gate.isOpen, isTrue);
    });
  }

  testWidgets('back while the widget is in the hand lets go of it', (
    tester,
  ) async {
    await tour.pump(tester);
    await tour.open(tester);
    await tour.goTo(tester, HomeTourStep.move);
    final finger = await tester.startGesture(tour.home.tile(tester, 2).center);
    await tester.pump(const Duration(milliseconds: 550));
    expect(tour.home.grid(tester).heldId, 2);

    await tester.binding.handlePopRoute();
    await waitTour(tester);
    await finger.up();
    await waitTour(tester);

    expect(tour.home.grid(tester).heldId, isNull);
    expect(tourLayer, findsNothing);
  });

  testWidgets('escape skips it', (tester) async {
    await tour.pump(tester);
    await tour.open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await waitTour(tester);
    expect(tourLayer, findsNothing);
  });

  testWidgets('a screen reader hears the tip and can do every step', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final focused = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler(
      SystemChannels.accessibility,
      (message) async {
        if (message case {'type': 'focus'}) focused.add(message);
        return null;
      },
    );
    await tour.pump(tester);
    await tour.open(tester);
    expect(
      find.semantics.byLabel(RegExp(r'^Tip 1 of 4\. Your streak\.')),
      findsOneWidget,
    );
    // the page under it is not read
    expect(find.semantics.byLabel(RegExp('today')), findsNothing);
    expect(focused, hasLength(1));

    void act(String label) => tester.semantics.performAction(
      find.semantics.byLabel(label),
      SemanticsAction.tap,
    );
    act('Continue');
    await waitTour(tester);
    act('Continue');
    await waitTour(tester);
    act('Move this widget for me');
    await waitTour(tester, 15);
    expect(tour.home.kinds.first, 'habits');
    expect(focused, hasLength(4));
    expect(
      find.semantics.byLabel(RegExp(r'^Tip 4 of 4\. Add a widget\.')),
      findsOneWidget,
    );
    act('Add widget');
    await waitTour(tester);
    expect(find.byType(HomeGalleryWall), findsOneWidget);
    expect(tour.seen(), isTrue);
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler(
      SystemChannels.accessibility,
      null,
    );
    semantics.dispose();
  });

  testWidgets('with reduce motion nothing hops and every step works', (
    tester,
  ) async {
    await tour.pump(tester, reduceMotion: true);
    await tour.open(tester);
    await tour.goTo(tester, HomeTourStep.move);
    await tester.pumpAndSettle();
    await tour.drag(tester, const Offset(-190, 0));
    await tester.pumpAndSettle();
    expect(find.text('Add a widget'), findsOneWidget);
  });
}
