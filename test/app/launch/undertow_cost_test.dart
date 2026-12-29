import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/launch/launch_controller.dart';
import 'package:numer_app/app/launch/launch_painter.dart';

const _size = Size(390, 844);

int _median(LaunchPainter painter) {
  final times = <int>[];
  final watch = Stopwatch();
  for (var i = 0; i < 41; i++) {
    final recorder = ui.PictureRecorder();
    watch.reset();
    watch.start();
    painter.paint(Canvas(recorder), _size);
    watch.stop();
    times.add(watch.elapsedMicroseconds);
    recorder.endRecording().dispose();
  }
  times.sort();
  return times[times.length ~/ 2];
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('recording Undertow stays under 8 ms in ${brightness.name}', (
      tester,
    ) async {
      final controller = LaunchController(
        reduceMotion: false,
        scheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: brightness,
        ),
      );
      addTearDown(controller.dispose);
      final painter = LaunchPainter(
        controller: controller,
        splash: brightness == Brightness.dark
            ? const Color(0xff121212)
            : Colors.white,
        accent: Colors.indigo,
        mark: Colors.indigo,
      );
      final medians = <int, int>{};
      for (var ms = 0; ms <= 2750; ms += 25) {
        if (ms == 2350) controller.show(LaunchView.home);
        if (ms > 0) controller.tick(0.025);
        if (ms > 850 && ms < 2350) continue;
        final median = _median(painter);
        medians[ms] = median;
        expect(median, lessThan(8000), reason: 'at $ms ms');
      }
      debugPrint(
        'Undertow ${brightness.name}, median recording in µs by ms $medians',
      );
    });
  }
}
