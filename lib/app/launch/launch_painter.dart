import 'dart:math';

import 'package:flutter/material.dart';

import 'package:numer_app/app/launch/launch_controller.dart';
import 'package:numer_app/app/launch/launch_timeline.dart';
import 'package:numer_app/app/launch/sky/sky_frame.dart';
import 'package:numer_app/app/launch/sky/sky_palette.dart';
import 'package:numer_app/app/launch/sky/sky_scene.dart';

// how fast the splash colour turns into the page colour
const _pageTurn = 0.3;

class LaunchPainter extends CustomPainter {
  LaunchPainter({required this.controller, required this.splash})
    : super(repaint: controller);

  final LaunchController controller;
  final Color splash;
  final _scene = SkyScene();
  final _page = Paint();
  ColorScheme? _scheme;
  SkyPalette? _palette;
  List<RRect>? _outlines;
  double _turned = 0;

  void dispose() => _scene.dispose();

  void prepare(double seconds) {
    if (controller.isReduced || controller.t < 0) return;
    _turned = min(1, _turned + seconds / _pageTurn);
    _scene.prepare(controller.t, seconds);
  }

  SkyPalette _paletteNow() {
    final scheme = controller.scheme;
    if (_palette != null && identical(scheme, _scheme)) return _palette!;
    _scheme = scheme;
    return _palette = SkyPalette(
      primary: scheme.primary,
      page: scheme.surface,
      dark: scheme.brightness == Brightness.dark,
    );
  }

  // the clock passes this point only once home is laid out
  List<RRect>? _outlinesNow(Size size) {
    if (controller.t <= SkyTime.drawn) return null;
    final centre = SkyFrame.centreOf(size);
    return _outlines ??= [
      for (final outline in controller.entrance.outlines())
        if (outline.top < size.height) outline.shift(-centre),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final plain = controller.isReduced || controller.t < 0;
    final palette = plain ? null : _paletteNow();
    final page = palette == null
        ? splash
        : Color.lerp(splash, palette.page, _turned)!;
    if (controller.veil > 0) {
      _page.color = page.withValues(alpha: controller.veil);
      canvas.drawRect(Offset.zero & size, _page);
    }
    if (palette == null) return;
    _scene.paint(
      canvas,
      size,
      t: controller.t,
      turned: controller.turned,
      light: controller.light,
      palette: palette,
      outlines: _outlinesNow(size),
    );
  }

  @override
  bool shouldRepaint(LaunchPainter old) => old.controller != controller;
}
