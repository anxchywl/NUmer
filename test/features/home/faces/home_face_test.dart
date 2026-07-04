import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/home/faces/home_face.dart';
import 'package:numer_app/features/home/faces/home_face_frame.dart';
import 'package:numer_app/features/home/grid/home_grid_packing.dart';
import 'package:numer_app/features/home/grid/home_widget.dart';

import 'face_harness.dart';

void main() {
  testWidgets('the frame limits text scaling and keeps the tile size', (
    tester,
  ) async {
    late double scaled;
    await pumpFace(
      tester,
      HomeFaceFrame(
        size: HomeWidgetSize.medium,
        child: Builder(
          builder: (context) {
            scaled = MediaQuery.textScalerOf(context).scale(100);
            return const SizedBox.expand();
          },
        ),
      ),
      textScale: 2,
    );
    expect(scaled, closeTo(115, 0.01));
    expect(
      tester.getSize(find.byType(HomeFaceFrame)),
      homeTileSize(HomeWidgetSize.medium),
    );
  });

  testWidgets('a part of a tile opens its own page or that of the tile', (
    tester,
  ) async {
    final taps = <String>[];
    await pumpFace(
      tester,
      HomeFaceFrame(
        size: HomeWidgetSize.small,
        onTap: () => taps.add('tile'),
        child: Column(
          children: [
            HomeFaceBounce(
              onTap: () => taps.add('part'),
              child: const Text('part'),
            ),
            const HomeFaceBounce(child: Text('plain')),
          ],
        ),
      ),
    );
    await tester.tap(find.text('part'));
    await tester.tap(find.text('plain'));
    await tester.tapAt(tester.getCenter(find.byType(HomeFaceFrame)));
    expect(taps, ['part', 'tile', 'tile']);
  });

  testWidgets('examples fill their tile and ignore taps', (tester) async {
    for (final kind in const [
      HomeWidgetKind.today,
      HomeWidgetKind.habits,
      HomeWidgetKind.upcoming,
      HomeWidgetKind.week,
    ]) {
      for (final size in HomeWidgetSize.values) {
        await pumpFace(tester, HomeFacePreview(kind: kind, size: size));
        expect(find.byType(HomeFaceFrame), findsOneWidget, reason: kind.name);
        expect(find.byType(HomeFaceFrame).hitTestable(), findsNothing);
      }
    }
  });
}
