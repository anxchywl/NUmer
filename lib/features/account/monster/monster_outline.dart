import 'data/monster_kind.dart';
import 'monster_markup.dart';

const _steps = 24;

typedef _Point = (double x, double y);

// the edge of a body, and how wide it is at any height
class MonsterOutline {
  MonsterOutline(MonsterKind kind) : _top = kind.top {
    final numbers = kind.profile.split(' ').map(double.parse).toList();
    final side = [
      for (var i = 0; i < numbers.length; i += 2) (numbers[i], numbers[i + 1]),
    ];
    final points = [
      (0.0, kind.top),
      ...side,
      for (final (x, y) in side.reversed) (-x, y),
    ];
    path = _trace(points, side.length);
  }

  final double _top;
  final _widths = <_Point>[];
  late final String path;

  String _trace(List<_Point> points, int last) {
    final d = StringBuffer('M100 ${n(points.first.$2)}');
    _Point at(int i) => points[(i + points.length) % points.length];
    for (var i = 0; i < points.length; i++) {
      final (before, from, to, after) = (
        at(i - 1),
        at(i),
        at(i + 1),
        at(i + 2),
      );
      final out = i == last ? from : _handle(from, before, to);
      final into = i == last ? to : _handle(to, after, from);
      d.write(
        'C${[out, into, to].map((p) => '${r1(100 + p.$1)} ${r1(p.$2)}').join(' ')}',
      );
      if (i < last) _measure(from, out, into, to);
    }
    return '${d}z';
  }

  static _Point _handle(_Point at, _Point behind, _Point ahead) =>
      (at.$1 + (ahead.$1 - behind.$1) / 6, at.$2 + (ahead.$2 - behind.$2) / 6);

  void _measure(_Point from, _Point out, _Point into, _Point to) {
    for (var k = 0; k < _steps; k++) {
      final u = k / _steps, v = 1 - u;
      double mix(double a, double b, double c, double d) =>
          v * v * v * a + 3 * v * v * u * b + 3 * v * u * u * c + u * u * u * d;
      _widths.add((
        mix(from.$1, out.$1, into.$1, to.$1),
        mix(from.$2, out.$2, into.$2, to.$2),
      ));
    }
  }

  double widthAt(num y) =>
      _widths.reduce((a, b) => (b.$2 - y).abs() < (a.$2 - y).abs() ? b : a).$1;

  // the edge without what is above a brim
  String pathBelow(num y) {
    final side = [
      (widthAt(y), y),
      for (final point in _widths)
        if (point.$2 > y) point,
    ];
    final edge = [...side, for (final (x, y) in side.reversed) (-x, y)];
    return 'M${edge.map((p) => '${r1(100 + p.$1)} ${r1(p.$2)}').join('L')}z';
  }

  // the first height that is wide enough for a brim
  double heightFor(num width) {
    for (final (x, y) in _widths) {
      if (x >= width) return y;
    }
    return _top + 12;
  }

  double widestBetween(num from, num to) => _widths
      .where((p) => p.$2 > from && p.$2 < to)
      .fold(0, (widest, p) => p.$1 > widest ? p.$1 : widest);
}
