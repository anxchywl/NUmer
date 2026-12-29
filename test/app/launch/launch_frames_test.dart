import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_theme.dart';
import 'package:numer_app/app/launch/launch_controller.dart';
import 'package:numer_app/app/launch/launch_host.dart';
import 'package:numer_app/app/launch/launch_painter.dart';
import 'package:numer_app/app/launch/launch_scope.dart';
import 'package:numer_app/app/launch/launch_timeline.dart';
import 'package:numer_app/shared/launch/entrance_reveal.dart';

const _size = Size(390, 844);
const _accent = Color(0xff2f46ff);
const _frames = [0, 200, 400, 600, 850, 950, 1025, 1100, 1175, 1250, 1400];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(
    () => (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load(),
  );
  for (final brightness in Brightness.values) {
    testWidgets('render the ${brightness.name} launch and handover', (
      tester,
    ) async {
      tester.view
        ..physicalSize = _size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final theme = buildAppTheme(_accent, brightness);
      final splash = brightness == Brightness.light
          ? Colors.white
          : const Color(0xff121212);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: LaunchHost(
            scheme: theme.colorScheme,
            accent: _accent,
            splash: splash,
            child: Theme(
              data: theme,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: LaunchMarker(
                  view: LaunchView.home,
                  child: _home(theme.colorScheme),
                ),
              ),
            ),
          ),
        ),
      );
      final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
      await tester.pump();
      var elapsed = 0;
      for (final ms in _frames) {
        while (elapsed < ms) {
          await tester.pump(const Duration(milliseconds: 25));
          elapsed += 25;
        }
        final path = 'build/launch_frames/${brightness.name}_$ms.png';
        await tester.runAsync(() => _save(box, path));
      }
    });
  }

  testWidgets('the settled outline and dot match the launcher alpha mask', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final png = await File('assets/icon/app_icon_mark.png').readAsBytes();
      final codec = await ui.instantiateImageCodec(png);
      final icon = (await codec.getNextFrame()).image;
      codec.dispose();
      final width = icon.width;
      final reference = await _rgba(icon);
      final controller = LaunchController(
        reduceMotion: false,
        scheme: const ColorScheme.light(),
      );
      for (var frame = 0; frame < 30 && controller.t < homeAt; frame++) {
        controller.tick(0.05);
      }
      final painter = LaunchPainter(
        controller: controller,
        splash: Colors.white,
        accent: Colors.black,
        mark: Colors.black,
      );
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)
        ..translate(width / 2, width / 2)
        ..scale(width * 0.54 / 88)
        ..translate(-_size.width / 2, -_size.height / 2);
      painter.paint(canvas, _size);
      final picture = recorder.endRecording();
      final rendered = await _rgba(await picture.toImage(width, width));
      picture.dispose();
      controller.dispose();
      var difference = 0;
      var area = 0;
      for (var i = 0; i < rendered.length; i += 4) {
        final alpha = reference[i + 3];
        area += alpha;
        difference += (alpha - rendered[i]).abs();
      }
      expect(difference / area, lessThan(0.002));
    });
  });
}

Future<Uint8List> _rgba(ui.Image image) async {
  final bytes = await image.toByteData();
  image.dispose();
  return bytes!.buffer.asUint8List();
}

Future<void> _save(RenderRepaintBoundary box, String path) async {
  final image = await box.toImage();
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  final file = File(path);
  await file.parent.create(recursive: true);
  await file.writeAsBytes(bytes!.buffer.asUint8List());
}

// the real entrance wrappers with fixed tile sizes, independent of account data
Widget _home(ColorScheme scheme) {
  Widget tile(int order, double x, double y, double width) => Positioned(
    left: x,
    top: y,
    width: width,
    height: 170,
    child: EntranceReveal.tile(
      order: order,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(24),
        ),
      ),
    ),
  );

  return ColoredBox(
    color: scheme.surface,
    child: Stack(
      children: [
        Positioned(
          left: 18,
          top: 54,
          right: 18,
          child: EntranceReveal.header(
            child: Row(
              children: [
                Icon(Icons.calendar_today, size: 32, color: scheme.primary),
                const Spacer(),
                CircleAvatar(backgroundColor: scheme.primary),
              ],
            ),
          ),
        ),
        tile(0, 18, 112, 354),
        tile(1, 18, 296, 170),
        tile(2, 202, 296, 170),
        tile(3, 18, 480, 354),
        Positioned(
          bottom: 40,
          left: 18,
          right: 18,
          child: EntranceReveal.bar(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final icon in [
                  Icons.home,
                  Icons.check,
                  Icons.school,
                  Icons.group,
                  Icons.apartment,
                ])
                  Icon(icon, color: scheme.primary),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
