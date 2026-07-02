import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

const _width = 128;
const _height = 72;

class _Cell {
  const _Cell(this.x, this.y, this.size);

  final double x;
  final double y;
  final double size;
}

// each star uses the cell close to its own size, so no texture is shrunk far
const _dot = _Cell(2, 2, 8);
const _glow = _Cell(14, 2, 32);
const _flare = _Cell(54, 2, 64);

Future<Image> pixelImage(Uint8List pixels, int width, int height) {
  final done = Completer<Image>();
  decodeImageFromPixels(
    pixels,
    width,
    height,
    PixelFormat.rgba8888,
    done.complete,
  );
  return done.future;
}

Future<Image> starSprites() {
  final pixels = Uint8List(_width * _height * 4);
  for (final cell in [_dot, _glow, _flare]) {
    for (var y = 0; y < cell.size; y++) {
      for (var x = 0; x < cell.size; x++) {
        final alpha = _lightAt(
          (x + 0.5) / cell.size * 2 - 1,
          (y + 0.5) / cell.size * 2 - 1,
          flared: cell == _flare,
        );
        final at = ((cell.y.toInt() + y) * _width + cell.x.toInt() + x) * 4;
        pixels.fillRange(at, at + 4, (alpha * 255).round());
      }
    }
  }
  return pixelImage(pixels, _width, _height);
}

double _lightAt(double x, double y, {required bool flared}) {
  final d = x * x + y * y;
  if (d >= 1) return 0;
  final glow = exp(-d * 7.5);
  if (!flared) return glow * (1 - d);
  final cross =
      exp(-x.abs() * 22 - y.abs() * 4) + exp(-y.abs() * 22 - x.abs() * 4);
  return min(1, (glow + 0.4 * cross) * (1 - d));
}

// all stars of one frame in one draw call, the buffers are used again
class StarBatch {
  StarBatch(int capacity)
    : _transforms = Float32List(capacity * 4),
      _cells = Float32List(capacity * 4),
      _colours = Int32List(capacity);

  final Float32List _transforms;
  final Float32List _cells;
  final Int32List _colours;
  final _paint = Paint()..filterQuality = FilterQuality.low;
  var _count = 0;

  int get count => _count;

  void add(
    double x,
    double y,
    double diameter,
    int argb, {
    bool flare = false,
  }) {
    final cell = flare ? _flare : (diameter > 10 ? _glow : _dot);
    final at = _count * 4;
    final scale = diameter / cell.size;
    _transforms[at] = scale;
    _transforms[at + 1] = 0;
    _transforms[at + 2] = x - diameter / 2;
    _transforms[at + 3] = y - diameter / 2;
    _cells[at] = cell.x;
    _cells[at + 1] = cell.y;
    _cells[at + 2] = cell.x + cell.size;
    _cells[at + 3] = cell.y + cell.size;
    _colours[_count++] = argb;
  }

  void flush(Canvas canvas, Image sprites, BlendMode blend) {
    if (_count == 0) return;
    canvas.drawRawAtlas(
      sprites,
      Float32List.sublistView(_transforms, 0, _count * 4),
      Float32List.sublistView(_cells, 0, _count * 4),
      Int32List.sublistView(_colours, 0, _count),
      BlendMode.modulate,
      null,
      _paint..blendMode = blend,
    );
    _count = 0;
  }
}
