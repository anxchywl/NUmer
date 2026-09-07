import 'dart:math' as math;
import 'dart:ui';

final _token = RegExp(r'[a-zA-Z]|-?(?:\d+\.?\d*|\.\d+)');
const _sizes = {
  ...{'M': 2, 'L': 2, 'T': 2, 'H': 1, 'V': 1, 'C': 6, 'S': 4, 'Q': 4},
  ...{'A': 7, 'Z': 0},
};

typedef _Step = ({String verb, List<double> points});

// an outline whose numbers can be mixed with one of the same build
class SvgPath {
  const SvgPath._(this._steps);

  factory SvgPath.parse(String d) => SvgPath._(_Reader(d).read());

  final List<_Step> _steps;

  static SvgPath lerp(SvgPath from, SvgPath to, double t) => SvgPath._([
    for (final (i, step) in from._steps.indexed)
      (
        verb: step.verb,
        points: [
          for (final (j, value) in step.points.indexed)
            lerpDouble(value, to._steps[i].points[j], t)!,
        ],
      ),
  ]);

  Path build() {
    final path = Path();
    for (final (:verb, :points) in _steps) {
      switch ((verb, points)) {
        case ('M', [final x, final y]):
          path.moveTo(x, y);
        case ('L', [final x, final y]):
          path.lineTo(x, y);
        case ('Q', [final x1, final y1, final x, final y]):
          path.quadraticBezierTo(x1, y1, x, y);
        case ('C', [final x1, final y1, final x2, final y2, final x, final y]):
          path.cubicTo(x1, y1, x2, y2, x, y);
        case (
          'A',
          [
            final rx,
            final ry,
            final turn,
            final large,
            final sweep,
            final x,
            final y,
          ],
        ):
          path.arcToPoint(
            Offset(x, y),
            radius: Radius.elliptical(rx, ry),
            rotation: turn,
            largeArc: large == 1,
            clockwise: sweep == 1,
          );
        case ('Z', _):
          path.close();
        default:
          throw FormatException('unknown path step', verb);
      }
    }
    return path;
  }
}

// turns every command into its absolute long form
class _Reader {
  _Reader(String d) : _tokens = [for (final m in _token.allMatches(d)) m[0]!];

  final List<String> _tokens;
  final _steps = <_Step>[];
  var _at = Offset.zero;
  var _start = Offset.zero;

  // the last handle, for the commands that mirror it
  Offset? _cubic;
  Offset? _quad;

  List<_Step> read() {
    var i = 0;
    var command = 'M';
    while (i < _tokens.length) {
      if (double.tryParse(_tokens[i]) == null) command = _tokens[i++];
      final size = _sizes[command.toUpperCase()]!;
      _add(command, [
        for (final token in _tokens.sublist(i, i + size)) double.parse(token),
      ]);
      i += size;
      // more pairs after a move are lines
      if (command == 'M') command = 'L';
      if (command == 'm') command = 'l';
    }
    return _steps;
  }

  void _add(String command, List<double> values) {
    final verb = command.toUpperCase();
    final from = command == verb ? Offset.zero : _at;
    final (cubic, quad) = (_cubic, _quad);
    _cubic = _quad = null;
    switch (verb) {
      case 'Z':
        _steps.add((verb: 'Z', points: const []));
        _at = _start;
      case 'H':
        _to('L', [], Offset(from.dx + values[0], _at.dy));
      case 'V':
        _to('L', [], Offset(_at.dx, from.dy + values[0]));
      case 'A':
        final end = from + Offset(values[5], values[6]);
        _to('A', values.sublist(0, 5), end);
      default:
        final points = [
          for (var i = 0; i < values.length; i += 2)
            from + Offset(values[i], values[i + 1]),
        ];
        _curve(verb, points, cubic, quad);
    }
  }

  void _curve(String verb, List<Offset> points, Offset? cubic, Offset? quad) {
    final end = points.last;
    Offset mirror(Offset? handle) => _at * 2 - (handle ?? _at);
    final handles = switch (verb) {
      'S' => [mirror(cubic), points.first],
      'T' => [mirror(quad)],
      _ => points.sublist(0, points.length - 1),
    };
    final long = switch (verb) {
      'S' => 'C',
      'T' => 'Q',
      _ => verb,
    };
    if (long == 'C') _cubic = handles.last;
    if (long == 'Q') _quad = handles.last;
    _to(long, [
      for (final h in handles) ...[h.dx, h.dy],
    ], end);
    if (verb == 'M') _start = end;
  }

  void _to(String verb, List<double> before, Offset end) {
    _steps.add((verb: verb, points: [...before, end.dx, end.dy]));
    _at = end;
  }
}

// flutter has no dashed stroke
Path dashed(
  Path path,
  List<double> pattern, {
  double offset = 0,
  double? totalLength,
}) {
  final result = Path();
  for (final metric in path.computeMetrics()) {
    final unit = totalLength == null ? 1.0 : metric.length / totalLength;
    final period = pattern.fold(0.0, (sum, part) => sum + part) * unit;
    var from = -(offset * unit) % period - period;
    var isDash = true;
    for (var i = 0; from < metric.length; i++) {
      final to = from + pattern[i % pattern.length] * unit;
      if (isDash && to > 0) {
        result.addPath(
          metric.extractPath(math.max(0, from), math.min(to, metric.length)),
          Offset.zero,
        );
      }
      isDash = !isDash;
      from = to;
    }
  }
  return result;
}
