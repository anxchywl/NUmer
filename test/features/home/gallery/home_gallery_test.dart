import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/home/gallery/home_gallery_sizes.dart';
import 'package:numer_app/features/home/gallery/home_gallery_wall.dart';
import 'package:numer_app/features/home/grid/home_grid_controller.dart';
import 'package:numer_app/features/home/grid/home_widget.dart';

import '../home_harness.dart';

Future<void> _wait(WidgetTester tester, [int tenths = 10]) async {
  for (var i = 0; i < tenths; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _open(WidgetTester tester, HomeHarness home) async {
  home.grid(tester).enterEdit();
  await _wait(tester);
  await tester.tapAt(home.screen(tester).anchors.plusRect!.center);
  await _wait(tester);
}

void _size(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
}

void main() {
  test('without gpa the wall leaves no small widget alone', () {
    expect(homeWallRows({}), hasLength(5));
    for (final hidden in [
      <HomeWidgetKind>{},
      {HomeWidgetKind.gpa},
      {HomeWidgetKind.market},
      {HomeWidgetKind.gpa, HomeWidgetKind.market},
    ]) {
      for (final row in homeWallRows(hidden)) {
        if (row.length == 1) expect(row.single.$2, HomeWidgetSize.medium);
      }
    }
  });

  testWidgets('a tap opens the sizes and the button adds the shown one', (
    tester,
  ) async {
    _size(tester, const Size(390, 844));
    final home = HomeHarness();
    await home.pump(tester);
    final added = <HomePlacement?>[];
    home.grid(tester).events.listen((event) {
      if (event.change == HomeGridChange.added) added.add(event.tile);
    });
    await _open(tester, home);
    expect(find.text('On Home'), findsWidgets);

    await tester.tap(find.text('Habits').last);
    await _wait(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(HomeGallerySizes),
        matching: find.text('Large'),
      ),
    );
    await _wait(tester);
    await tester.tap(find.byType(FilledButton));
    await _wait(tester, 20);

    expect(find.byType(HomeGalleryWall), findsNothing);
    expect(home.layout.tiles('u1').last.size, HomeWidgetSize.large);
    expect(home.kinds.last, 'habits');
    expect(added.single?.id, 5);
    // the page scrolled to it and the copy is gone
    expect(find.text('habits large'), findsOneWidget);
    expect(find.text('preview habits large'), findsNothing);
  });

  testWidgets('a held preview is carried onto home', (tester) async {
    _size(tester, const Size(390, 844));
    final home = HomeHarness();
    await home.pump(tester);
    await _open(tester, home);

    final finger = await tester.startGesture(
      tester.getCenter(find.text('preview habits small')),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(home.grid(tester).heldId, 5);
    for (var i = 0; i < 20; i++) {
      await finger.moveTo(
        Offset.lerp(const Offset(290, 330), const Offset(100, 230), i / 19)!,
      );
      await tester.pump(const Duration(milliseconds: 30));
    }
    await _wait(tester, 4);
    // the sheet left, but its route waits for the finger
    expect(home.grid(tester).heldId, 5);
    await finger.up();
    await _wait(tester);

    expect(home.kinds, ['habits', 'today', 'habits', 'upcoming', 'week']);
    expect(find.byType(HomeGalleryWall), findsNothing);
    expect(home.grid(tester).isEditing, isTrue);
    expect(tester.takeException(), isNull);

    // the grid takes touches again
    await tester.tapAt(home.tile(tester, 1).center);
    await _wait(tester);
    expect(home.grid(tester).menuId, 1);
  });

  testWidgets('back goes from the sizes to the wall', (tester) async {
    _size(tester, const Size(390, 844));
    final home = HomeHarness();
    await home.pump(tester);
    await _open(tester, home);
    await tester.tap(find.text('Habits').last);
    await _wait(tester);

    await tester.binding.handlePopRoute();
    await _wait(tester);

    expect(find.byType(HomeGallerySizes), findsNothing);
    expect(find.byType(HomeGalleryWall), findsOneWidget);
  });

  testWidgets('a tap outside closes it from the sizes too', (tester) async {
    _size(tester, const Size(390, 844));
    final home = HomeHarness();
    await home.pump(tester);
    await _open(tester, home);
    await tester.tap(find.text('Habits').last);
    await _wait(tester);

    await tester.tapAt(const Offset(195, 60));
    await _wait(tester);

    expect(find.byType(HomeGallerySizes), findsNothing);
    expect(find.byType(HomeGalleryWall), findsNothing);
  });

  testWidgets('a swipe down or a tap outside closes it, without a cross', (
    tester,
  ) async {
    _size(tester, const Size(390, 844));
    final home = HomeHarness();
    await home.pump(tester);

    await _open(tester, home);
    expect(find.byIcon(Icons.close), findsNothing);
    await tester.fling(find.text('Add widget'), const Offset(0, 400), 1500);
    await _wait(tester);
    expect(find.byType(HomeGalleryWall), findsNothing);

    await _open(tester, home);
    expect(find.byType(HomeGalleryWall), findsOneWidget);
    await tester.tapAt(const Offset(195, 60));
    await _wait(tester);
    expect(find.byType(HomeGalleryWall), findsNothing);
  });

  testWidgets('with reduced motion adding shows the tile at once', (
    tester,
  ) async {
    _size(tester, const Size(390, 844));
    final home = HomeHarness();
    await home.pump(tester, reduceMotion: true);
    await _open(tester, home);
    await tester.tap(find.text('Habits').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(home.kinds, hasLength(5));
    expect(home.grid(tester).motionOf(5).opacity.value, 1);
  });

  testWidgets('gpa is offered only when it can open', (tester) async {
    _size(tester, const Size(390, 2400));
    final home = HomeHarness();
    await home.pump(tester, hasGpa: false);
    await _open(tester, home);

    expect(find.text('preview group small'), findsOneWidget);
    expect(find.text('preview gpa small'), findsNothing);
  });

  for (final locale in ['en', 'ru', 'kk']) {
    testWidgets('the sheet fits 320 points in $locale', (tester) async {
      _size(tester, const Size(320, 568));
      final home = HomeHarness();
      await home.pump(
        tester,
        locale: Locale(locale),
        textScale: 1.3,
        brightness: Brightness.dark,
      );
      await _open(tester, home);
      await tester.tap(find.text('preview today small'), warnIfMissed: false);
      await _wait(tester);

      expect(find.byType(HomeGallerySizes), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
