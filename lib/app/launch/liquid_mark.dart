import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

const markScale = 88.0;
const _radius = 0.18;

double smooth(double start, double end, double t) {
  final u = ((t - start) / (end - start)).clamp(0.0, 1.0);
  return u * u * (3 - 2 * u);
}

double _length(double x, double y) => sqrt(x * x + y * y);

double _merge(double a, double b, double k) {
  final h = max(0.0, k - (a - b).abs());
  return min(a, b) - h * h / (4 * k);
}

// the icon's signed distances, in units of 0.54 times the icon width
double _body(double x, double y) {
  final l = x + 0.4;
  final r = x - 0.4;
  final left = _length(l, y - y.clamp(-0.4, 0.4)) - 0.1;
  final right = _length(r, y - y.clamp(0.0, 0.4)) - 0.1;
  final p = ((x + y) * 0.5).clamp(-0.4, 0.4);
  final diagonal = _length(x - p, y - p) - 0.065;
  var d = _merge(_merge(left, right, 0.1), diagonal, 0.36);
  d = _merge(d, _length(l, y + 0.42) - 0.205, 0.22);
  d = _merge(d, _length(r, y - 0.42) - 0.205, 0.22);
  return _merge(d, _length(l, y - 0.44) - 0.158, 0.22);
}

class LiquidMark {
  final _outline = Path();
  final _moving = Path();
  final _seen = Uint8List(_side * _side);
  final _heights = Float64List(_side);
  final _joins = Float64List(_side);

  // only the moving contour uses the coarse lattice, independent of screen density
  static const _side = 67;
  static const _step = 0.025;
  static const _fine = 0.00625;
  static const _centre = _side ~/ 2;

  double _inset = 0;
  double _dropY = 0;
  double _radiusNow = 0;
  double _neck = 0;
  bool _hasOutline = false;

  void drawRising(
    Canvas canvas,
    Paint paint,
    double t,
    double level,
    double amplitude,
    double phase,
  ) {
    final grow = smooth(0.16, 0.535, t);
    final lift = smooth(0.35, 0.71, t);
    _inset = 0.055 * (1 - grow);
    _dropY = 0.17 - 0.62 * lift;
    _radiusNow = _radius * grow;
    _neck = 0.25 * (1 - lift) + 0.001;
    for (var i = 0; i < _side; i++) {
      final x = (i - _centre) * _step;
      _heights[i] =
          (level + amplitude * sin(x * markScale * 0.016 + phase)) / markScale;
      _joins[i] = 0.19 * smooth(0, 0.22, 0.8 - x.abs()) + 0.001;
    }
    _moving.reset();
    _seen.fillRange(0, _seen.length, 0);
    for (var row = 1; row < _side - 1; row++) {
      _scan(row);
    }
    canvas.drawPath(_moving, paint);
  }

  // distance bounds the next crossing, so long empty stretches need no samples
  void _scan(int row) {
    var col = 1;
    var inside = false;
    while (col < _side - 1) {
      final d = _sample(col, row, _step);
      if (d < 0 && !inside && _seen[row * _side + col] == 0) {
        _trace(_moving, col, row, _step);
      }
      inside = d < 0;
      col += max(1, (d.abs() / (_step * 1.5)).floor());
    }
  }

  double _sample(int col, int row, double step) {
    if (step == _fine) return _body(col * _fine, row * _fine);
    if (col <= 0 || row <= 0 || col >= _side - 1 || row >= _side - 1) {
      return 1;
    }
    final x = (col - _centre) * _step;
    final y = (row - _centre) * _step;
    final drop = _length(x - 0.4, y - _dropY) - _radiusNow;
    final letter = _merge(_body(x, y) + _inset, drop, _neck);
    return _merge(letter, y - _heights[col], _joins[col]);
  }

  // walk only crossed edges, keeping the inside vertex on the same side
  void _trace(Path path, int startX, int startY, double step) {
    final origin = step == _fine ? 0 : _centre;
    var x = startX, y = startY;
    var dx = -1, dy = 0;
    var a = _sample(x, y, step);
    var b = _sample(x - 1, y, step);
    var first = true;
    do {
      if (step == _step && dx == -1) _seen[y * _side + x] = 1;
      final f = a / (a - b);
      final u = (x - origin + dx * f) * step;
      final v = (y - origin + dy * f) * step;
      if (first) {
        path.moveTo(u, v);
        first = false;
      } else {
        path.lineTo(u, v);
      }
      final nx = -dy, ny = dx;
      final c = _sample(x + nx, y + ny, step);
      if (c >= 0) {
        dx = nx;
        dy = ny;
        b = c;
        continue;
      }
      final d = _sample(x + dx + nx, y + dy + ny, step);
      x += nx;
      y += ny;
      if (d < 0) {
        x += dx;
        y += dy;
        dx = -nx;
        dy = -ny;
        a = d;
      } else {
        a = c;
        b = d;
      }
    } while (x != startX || y != startY || dx != -1);
    path.close();
  }

  void drawReleased(
    Canvas canvas,
    Paint paint,
    double t,
    double breath,
    double drain,
  ) {
    drawBody(canvas, paint);
    final y = 0.17 - 0.62 * smooth(0.35, 0.71, t);
    canvas.translate(0.4, y + (-45 * drain - 6 * breath) / markScale);
    canvas.drawCircle(Offset.zero, _radius, paint);
  }

  static const releasedDot = Offset(0.4, -0.45);
  static const releasedRadius = _radius;

  void drawBody(Canvas canvas, Paint paint) {
    if (!_hasOutline) {
      var x = (-0.75 / _fine).round();
      while (_sample(x, 0, _fine) >= 0) {
        x++;
      }
      _trace(_outline, x, 0, _fine);
      _hasOutline = true;
    }
    canvas.drawPath(_outline, paint);
  }
}
