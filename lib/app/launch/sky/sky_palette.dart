import 'dart:math';
import 'dart:ui';

const colourSteps = 16;
const warmColour = colourSteps;

const _white = Color.from(alpha: 1, red: 1, green: 1, blue: 1);

Color _tint(double red, double green, double blue) =>
    Color.from(alpha: 1, red: red, green: green, blue: blue);

Color _blend(Color a, Color b, double k) => Color.lerp(a, b, k)!;

// every colour of the picture grows out of the app's primary colour
class SkyPalette {
  factory SkyPalette({
    required Color primary,
    required Color page,
    required bool dark,
  }) {
    if (dark) {
      return SkyPalette._(
        page: page,
        dark: true,
        core: _tint(1, 0.93, 0.82),
        mid: _blend(primary, _white, 0.12),
        outer: _blend(primary, _tint(0.32, 0.38, 0.92), 0.5),
        warm: _tint(1, 0.76, 0.42),
      );
    }
    return SkyPalette._(
      page: page,
      dark: false,
      core: _blend(primary, _tint(0.1, 0.16, 0.34), 0.35),
      mid: _blend(primary, _tint(0.23, 0.51, 0.96), 0.28),
      outer: _blend(primary, _tint(0.45, 0.5, 0.98), 0.5),
      warm: _tint(0.93, 0.56, 0.1),
    );
  }

  SkyPalette._({
    required this.page,
    required this.dark,
    required this.core,
    required this.mid,
    required this.outer,
    required this.warm,
  });

  final Color page;
  final bool dark;
  final Color core;
  final Color mid;
  final Color outer;
  final Color warm;

  BlendMode get blend => dark ? BlendMode.plus : BlendMode.srcOver;

  // light adds up on a dark page, so each layer gives less of it
  double get strength => dark ? 0.6 : 1;

  // colours of the disc from its core outwards, then the warm stars
  late final List<int> stars = [
    for (var i = 0; i < colourSteps; i++)
      _rgb(_atRadius(i / (colourSteps - 1))),
    _rgb(warm),
  ];

  // colours of the open sky
  late final List<int> field = [
    for (var i = 0; i < colourSteps; i++)
      _rgb(_blend(mid, outer, i / (colourSteps - 1))),
    _rgb(warm),
  ];

  // the first half runs from the core to the arms, the second along the arms
  Color _atRadius(double k) =>
      k < 0.5 ? _blend(core, mid, k * 2) : _blend(mid, outer, k * 2 - 1);

  // a star's heart is brighter than its colour on a dark page
  int _rgb(Color colour) =>
      _blend(colour, _white, dark ? 0.25 : 0).toARGB32() & 0xFFFFFF;
}

int withLight(int rgb, double alpha) =>
    (min(255, (alpha * 255).round()) << 24) | rgb;
