import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:numer_app/app/launch/sky/galaxy_data.dart';
import 'package:numer_app/app/launch/sky/galaxy_layer.dart';
import 'package:numer_app/app/launch/sky/sky_frame.dart';
import 'package:numer_app/app/launch/sky/sky_math.dart';
import 'package:numer_app/app/launch/sky/sky_palette.dart';
import 'package:numer_app/app/launch/sky/star_field.dart';
import 'package:numer_app/app/launch/sky/star_sprites.dart';

// the galaxy may arrive after its moment, it then fades in this fast
const _arrival = 0.25;

// the whole picture, its buffers live only as long as it is on screen
class SkyScene {
  late final _outside = StarField(outsideStars, 480, 940, 5);
  final _batch = StarBatch(galaxyStars + outsideStars);
  Image? _sprites;
  GalaxyLayer? _galaxy;
  bool _asksGalaxy = false;
  bool _asksSprites = false;
  bool _disposed = false;
  double _shown = 0;

  void dispose() {
    _disposed = true;
    _sprites?.dispose();
    _galaxy?.dispose();
  }

  void prepare(double seconds) {
    if (!_asksSprites) unawaited(loadSprites());
    if (!_asksGalaxy) unawaited(loadDisc());
    if (_galaxy != null) _shown = min(1, _shown + seconds / _arrival);
  }

  Future<void> loadSprites() async {
    _asksSprites = true;
    final sprites = await starSprites();
    if (_disposed) return sprites.dispose();
    _sprites = sprites;
  }

  Future<void> loadDisc() async {
    _asksGalaxy = true;
    final data = await loadGalaxy();
    if (_disposed) return;
    final gas = await pixelImage(data.gas, gasSize, gasSize);
    if (_disposed) return gas.dispose();
    _galaxy = GalaxyLayer(data, gas);
  }

  void paint(
    Canvas canvas,
    Size size, {
    required double t,
    required double turned,
    required double light,
    required SkyPalette palette,
  }) {
    final sprites = _sprites;
    if (sprites == null || size.isEmpty) return;
    final centre = SkyFrame.centreOf(size);
    final frame = SkyFrame(
      canvas: canvas,
      size: size,
      t: t,
      turned: turned,
      light: light,
      palette: palette,
      batch: _batch,
    );
    canvas
      ..save()
      ..translate(centre.dx, centre.dy);
    _galaxy?.paint(frame, _shown);
    _outside.paint(frame, zoom: 1 + 2.2 * divingIn(t));
    _batch.flush(canvas, sprites, palette.blend);
    canvas.restore();
  }
}
