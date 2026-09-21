import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/launch/sky/sky_palette.dart';
import 'package:numer_app/app/launch/sky/sky_scene.dart';

const _size = Size(390, 844);

// unoptimised test code on a shared machine, a phone runs it compiled
const _slowestMedian = Duration(milliseconds: 8);

Duration _median(SkyScene scene, SkyPalette palette, double t) {
  final times = <Duration>[];
  for (var i = 0; i < 41; i++) {
    final recorder = ui.PictureRecorder();
    final watch = Stopwatch()..start();
    scene.paint(
      Canvas(recorder),
      _size,
      t: t,
      turned: i * 0.03,
      light: 1,
      palette: palette,
    );
    times.add(watch.elapsed);
    recorder.endRecording().dispose();
  }
  times.sort();
  return times[times.length ~/ 2];
}

void main() {
  for (final dark in [false, true]) {
    testWidgets('every moment of the sky is cheap to record, dark $dark', (
      tester,
    ) async {
      final scene = SkyScene();
      addTearDown(scene.dispose);
      await tester.runAsync(() async {
        await scene.loadSprites();
        await scene.loadDisc();
      });
      scene.prepare(1);
      final palette = SkyPalette(
        primary: Colors.indigo,
        page: dark ? Colors.black : Colors.white,
        dark: dark,
      );
      for (final t in [0.0, 0.4, 0.8, 1.2, 1.7, 2.1, 2.6]) {
        final median = _median(scene, palette, t);
        expect(median, lessThan(_slowestMedian), reason: 'at $t');
      }
    });
  }

  testWidgets('a scene closed while it loads throws nothing', (tester) async {
    final scene = SkyScene();
    await tester.runAsync(() async {
      final loading = Future.wait([scene.loadSprites(), scene.loadDisc()]);
      scene.dispose();
      await loading;
    });
  });
}
