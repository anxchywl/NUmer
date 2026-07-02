import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:numer_app/app/launch/sky/galaxy_data.dart';
import 'package:numer_app/app/launch/sky/sky_frame.dart';
import 'package:numer_app/app/launch/sky/sky_math.dart';

const _lens = 620.0;
const _twinkles = 32;
const _gone = 3.6;

// where the light of the core and of the flash falls off
const _falloff = [0.0, 0.04, 0.1, 0.2, 0.32, 0.46, 0.62, 0.8, 1.0];

class GalaxyLayer {
  GalaxyLayer(this._data, this._gas);

  final GalaxyData _data;
  final Image _gas;
  final _twinkle = Float32List(_twinkles);
  final _soft = Paint()..filterQuality = FilterQuality.low;

  void dispose() => _gas.dispose();

  void paint(SkyFrame frame, double shown) {
    final t = frame.t;
    if (t >= _gone || shown <= 0) return;
    final near = max(8.0, cameraAt(t));
    final tilt = lerp(0.36, 0.86, inOut(seg(t, 0.6, 3)));
    final lean = lerp(-0.6, -0.15, sine(seg(t, 0.4, 3)));
    final spin = 0.5 + (t + frame.turned) * 0.3;
    _paintGas(frame, _lens / near, tilt, lean, spin, shown);
    _paintGlow(frame, _lens / near, tilt, lean, shown);
    _addStars(frame, near, tilt, lean, spin, shown);
  }

  void _paintGas(
    SkyFrame frame,
    double zoom,
    double tilt,
    double lean,
    double spin,
    double shown,
  ) {
    final t = frame.t;
    final palette = frame.palette;
    final gas =
        (palette.dark ? 1.25 : 0.75) *
        sine(seg(t, 0.6, 1.7)) *
        (1 - seg(t, 2.55, 3)) *
        shown *
        frame.light;
    if (gas <= 0) return;
    final tint = Color.lerp(palette.mid, palette.outer, 0.5)!;
    _soft
      ..shader = null
      ..blendMode = palette.blend
      ..colorFilter = ColorFilter.mode(
        tint.withValues(alpha: min(1, gas)),
        BlendMode.srcIn,
      );
    final scale = zoom * frame.unit;
    frame.canvas
      ..save()
      ..rotate(lean)
      ..scale(scale, scale * tilt)
      ..rotate(spin)
      ..drawImageRect(
        _gas,
        const Rect.fromLTWH(0, 0, gasSize * 1.0, gasSize * 1.0),
        const Rect.fromLTRB(-gasReach, -gasReach, gasReach, gasReach),
        _soft,
      )
      ..restore();
  }

  void _paintGlow(
    SkyFrame frame,
    double zoom,
    double tilt,
    double lean,
    double shown,
  ) {
    final t = frame.t;
    final palette = frame.palette;
    final light = shown * frame.light;
    final core =
        (palette.dark ? 0.95 : 0.55) *
        sine(seg(t, 0.3, 1.3)) *
        (1 - seg(t, 2.7, 3.1)) *
        light;
    final canvas = frame.canvas;
    if (core > 0) {
      canvas
        ..save()
        ..rotate(lean)
        ..scale(1, lerp(tilt, 1, 0.55));
      _light(frame, 110 * zoom * frame.unit, palette.core, palette.core, core, (
        d,
      ) {
        return exp(-d * 110 / 9) * 0.95 + exp(-d * 110 / 27) * 0.4;
      });
      canvas.restore();
    }
    final bright =
        pow(seg(t, 2.35, 3.05), 2) * (1 - sine(seg(t, 3, 3.38))).toDouble();
    if (bright <= 0) return;
    final reach = (20 + 120 * bright) * frame.unit;
    final flash = (palette.dark ? 0.42 : 0.34) * bright * light;
    final rim = Color.lerp(palette.mid, palette.core, 0.15)!;
    _light(frame, reach * 6, palette.core, rim, flash, (d) {
      return exp(-d * 6) + 0.55 * exp(-d * d * 4);
    });
  }

  void _light(
    SkyFrame frame,
    double radius,
    Color heart,
    Color rim,
    double strength,
    double Function(double distance) profile,
  ) {
    final edge = profile(1);
    _soft
      ..colorFilter = null
      ..blendMode = frame.palette.blend
      ..shader = Gradient.radial(Offset.zero, radius, [
        for (final d in _falloff)
          Color.lerp(rim, heart, exp(-d * 6))!.withValues(
            alpha: ((profile(d) - edge) * strength).clamp(0.0, 0.92),
          ),
      ], _falloff);
    frame.canvas.drawCircle(Offset.zero, radius, _soft);
  }

  void _addStars(
    SkyFrame frame,
    double near,
    double tilt,
    double lean,
    double spin,
    double shown,
  ) {
    final t = frame.t;
    final show = sine(seg(t, 0.45, 1.6)) * (1 - seg(t, 2.95, 3.2)) * shown;
    if (show <= 0) return;
    for (var i = 0; i < _twinkles; i++) {
      _twinkle[i] =
          (0.8 + 0.2 * sin(t * (2 + i * 0.09) + i * 1.3)) * show * 1.7;
    }
    final side = sqrt(1 - tilt * tilt);
    final cosSpin = cos(spin), sinSpin = sin(spin);
    final cosLean = cos(lean), sinLean = sin(lean);
    final data = _data;
    final colours = frame.palette.stars;
    for (var i = 0; i < data.count; i++) {
      final x = data.x[i], y = data.y[i], height = data.height[i];
      final across = x * cosSpin - y * sinSpin;
      final along = x * sinSpin + y * cosSpin;
      final distance = near - along * side + height * tilt;
      if (distance < 6) continue;
      final k = _lens / distance;
      final down = along * tilt - height * side;
      final fade = distance > 70 ? 1.0 : smooth(6, 70, distance);
      frame.star(
        (across * cosLean - down * sinLean) * k * frame.unit,
        (across * sinLean + down * cosLean) * k * frame.unit,
        data.size[i] * k.clamp(0.35, 5.0),
        data.light[i] * _twinkle[i % _twinkles] * fade,
        colours[data.colour[i]],
      );
    }
  }
}
