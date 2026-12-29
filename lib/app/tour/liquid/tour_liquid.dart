import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../launch/liquid_mark.dart';
import 'tour_cursor.dart';

const _points = 96;
const _calm = 1.35;
const _rim = 6.5;
const _dropRadius = LiquidMark.releasedRadius * markScale;

class TourLiquid extends ChangeNotifier {
  TourLiquid(TickerProvider vsync) {
    _ticker = vsync.createTicker(_tick);
  }

  late final Ticker _ticker;
  final _positions = List.filled(_points, Offset.zero);
  final _velocities = List.filled(_points, Offset.zero);
  final _forces = List.filled(_points, Offset.zero);
  final _stiffness = List.filled(_points, 1.0);
  List<Offset> _goal = const [];
  Duration _last = Duration.zero;
  double _age = 0;
  double _gap = 0;
  double _gapVelocity = 0;
  double _gapGoal = 0;
  double _dimGoal = 1;
  Offset? tip;
  double cursor = 0;
  double press = 0;
  double ring = 1;
  double _pressGoal = 0;
  double dim = 1;
  double mark = 1;
  bool wholeMark = true;
  double _markGoal = 1;
  // the form a frame is given, and the one that is shown on its way there
  double _seed = 1;
  double _shape = 1;
  double _phase = 0;
  double _size = 0;
  double _wob = 0;
  bool _open = false;
  bool reduced = false;
  bool _paused = false;
  Rect? _target;
  double _fade = 1;
  Rect? _fadeTarget;
  Rect? _fadeFrom;

  static Offset dotOf(Size size) =>
      size.center(Offset.zero) + LiquidMark.releasedDot * markScale;

  void begin(Size size) {
    wholeMark = reduced;
    _aim(Rect.fromCircle(center: dotOf(size), radius: _dropRadius), jump: true);
  }

  void leaveMark() {
    _markGoal = 0;
    _wake();
  }

  // the same frame around something that changes its size keeps its form
  void open(Rect target, {double radius = 24, bool isSame = false}) {
    if (_target == target && _open) return;
    _target = target;
    _open = true;
    tip = null;
    _dimGoal = 1;
    if (!isSame) _seed += 2.1;
    _size = target.inflate(_rim).shortestSide / 2;
    if (reduced) _fadeTo(target);
    _aim(
      target.inflate(_rim),
      radius: radius + _rim,
      spread: 0.42,
      jump: reduced,
    );
  }

  // the drop turns into a cursor, the screen under it is lit a little more
  void point(Offset at) {
    _target = null;
    _open = false;
    _dimGoal = 0.8;
    tip = at;
    _move(tourCursor(at), at + const Offset(14, 14), 0.3, false);
  }

  void push() {
    _pressGoal = 1;
    ring = 0;
    _wake();
  }

  void lift() {
    _pressGoal = 0;
    _wake();
  }

  void drop(Offset center, {double radius = 18}) {
    _target = null;
    _open = false;
    tip = null;
    _dimGoal = 1;
    if (reduced) _fadeTo(null);
    _aim(
      Rect.fromCircle(center: center, radius: radius),
      spread: 0.6,
      jump: reduced,
    );
  }

  // a sheet dims the screen itself, so the veil goes and the drop melts where it pressed
  void clear() {
    drop(tip ?? _center(), radius: 2);
    _dimGoal = 0;
  }

  // rides along with what it shows while the screen moves
  void carry(Offset by) {
    _target = _target?.shift(by);
    _fadeTarget = _fadeTarget?.shift(by);
    tip = tip == null ? null : tip! + by;
    _goal = [for (final point in _goal) point + by];
    for (var i = 0; i < _points; i++) {
      _positions[i] += by;
    }
  }

  void stir() => _wake();

  void _fadeTo(Rect? target) {
    _fadeFrom = _fade >= 0.5 ? _fadeTarget : _fadeFrom;
    _fadeTarget = target;
    _fade = 0;
  }

  void returnToMark(Size size) {
    _markGoal = 1;
    wholeMark = reduced;
    drop(dotOf(size), radius: _dropRadius);
  }

  void land() {
    wholeMark = true;
    notifyListeners();
  }

  void reveal() {
    _markGoal = 0;
    _dimGoal = 0;
    _wake();
  }

  void pause(bool value) {
    _paused = value;
    if (value) {
      _ticker.stop();
    } else if (_goal.isNotEmpty) {
      _wake();
    }
  }

  void _aim(Rect rect, {double? radius, double spread = 0, bool jump = false}) {
    final base = radius ?? rect.shortestSide / 2;
    Radius corner(int index) => Radius.circular(
      math.min(
        rect.shortestSide / 2,
        base *
            (radius == null
                ? 1
                : 1.05 + 0.42 * math.sin(_seed * 1.3 + index * 2.2)),
      ),
    );
    final path = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          rect,
          topLeft: corner(0),
          topRight: corner(1),
          bottomRight: corner(2),
          bottomLeft: corner(3),
        ),
      );
    _move(path, rect.center, spread, jump);
  }

  void _move(Path path, Offset center, double spread, bool jump) {
    final contour = path.computeMetrics().first;
    final start = _center();
    _goal = _turned([
      for (var i = 0; i < _points; i++)
        contour.getTangentForOffset(contour.length * i / _points)!.position,
    ], center - start);
    final travel = center - start;
    final distance = travel.distance;
    for (var i = 0; i < _points; i++) {
      final normal = _goal[i] - center;
      final alignment = distance == 0 || normal.distance == 0
          ? 0.0
          : (normal.dx * travel.dx + normal.dy * travel.dy) /
                (normal.distance * distance);
      _stiffness[i] = 1 + alignment * math.min(1, distance / 160) * spread;
      if (jump) {
        _positions[i] = _goal[i];
        _velocities[i] = Offset.zero;
      }
    }
    _wake();
  }

  // each point goes to the nearest side of the new form, so nothing twists
  List<Offset> _turned(List<Offset> goal, Offset travel) {
    var turn = 0;
    var nearest = double.infinity;
    for (var by = 0; by < _points; by++) {
      var way = 0.0;
      for (var i = 0; i < _points; i += 4) {
        way +=
            (goal[(i + by) % _points] - travel - _positions[i]).distanceSquared;
      }
      if (way >= nearest) continue;
      nearest = way;
      turn = by;
    }
    return [for (var i = 0; i < _points; i++) goal[(i + turn) % _points]];
  }

  double _reach(Offset center) {
    var result = 0.0;
    for (final point in _positions) {
      result += (point - center).distance;
    }
    return result / _points;
  }

  Offset _center() {
    var result = Offset.zero;
    for (final point in _positions) {
      result += point;
    }
    return result / _points.toDouble();
  }

  void _wake() {
    _age = 0;
    if (_paused || _ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration time) {
    final elapsed = ((time - _last).inMicroseconds / 1000000).clamp(0.0, 0.034);
    _last = time;
    _age += elapsed;
    final dt = elapsed / _calm;
    // it comes to rest instead of stopping short
    _phase += elapsed * (1 - _age / 2.4).clamp(0.0, 1.0);
    _shape = _approach(_shape, _seed, dt, 3);
    // the opening keeps to the size of the drop, so the rim stays thin
    final reach = _reach(_center());
    _gapGoal = _open
        ? (reach >= math.min(26, _size * 0.6) ? 1 : 0)
        : (reach > 34 ? 1 : 0);
    dim = _approach(dim, _dimGoal, dt, 9);
    mark = _approach(mark, _markGoal, dt, 10);
    cursor = _approach(cursor, tip == null ? 0 : 1, dt, 12);
    press = _approach(press, _pressGoal, dt, 34);
    ring = _approach(ring, 1, dt, 7);
    _fade = _approach(_fade, 1, dt, 16);
    _wob = _approach(_wob, _open ? 1 : (tip == null ? 0 : 0.15), dt, 6);
    if (!reduced) {
      for (var i = 0; i < 5; i++) {
        _integrate(dt / 5);
      }
    }
    if (_age >= (reduced ? 0.36 : 2.4)) _ticker.stop();
    notifyListeners();
  }

  void _integrate(double dt) {
    final center = _center();
    for (var i = 0; i < _points; i++) {
      final a = (i + _points - 1) % _points;
      final b = (i + 1) % _points;
      final tangent = _goal[b] - _goal[a];
      final length = tangent.distance;
      final angle = i * 2 * math.pi / _points;
      final wave =
          _wob *
          (1.3 +
              1.1 * math.sin(angle * 2 + _shape + _phase * 0.55) +
              0.6 * math.sin(angle * 3 + _shape * 2.3 - _phase * 0.8));
      final normal = length == 0
          ? Offset.zero
          : Offset(tangent.dy, -tangent.dx) / length;
      final neighbor =
          (_positions[a] + _positions[b] - _goal[a] - _goal[b]) / 2;
      final k = 230 * _stiffness[i];
      final damping = 2 * math.sqrt(k) * (_open ? 0.78 : 0.9);
      final error = _positions[i] - _goal[i];
      final outset = (_positions[i] - center).distance < 2
          ? Offset.zero
          : normal * wave;
      _forces[i] =
          (outset - error) * k -
          _velocities[i] * damping +
          (neighbor - error) * 5200;
    }
    for (var i = 0; i < _points; i++) {
      _velocities[i] += _forces[i] * dt;
      _positions[i] += _velocities[i] * dt;
    }
    _gapVelocity += (240 * (_gapGoal - _gap) - 22 * _gapVelocity) * dt;
    _gap += _gapVelocity * dt;
  }

  static double _approach(double from, double to, double dt, double speed) =>
      to + (from - to) * math.exp(-dt * speed);

  Path outer() => _trace(_positions);

  Path? hole() {
    if (reduced) {
      final target = _fade < 0.5 ? _fadeFrom : _fadeTarget;
      return target == null
          ? null
          : (Path()..addRRect(
              RRect.fromRectAndRadius(target, const Radius.circular(20)),
            ));
    }
    final gap = _gap.clamp(0.0, 1.0);
    if (gap < 0.03) return null;
    final center = _center();
    return _trace(
      List.generate(_points, (i) {
        final tangent =
            _positions[(i + 2) % _points] -
            _positions[(i + _points - 2) % _points];
        final speed = _velocities[i].distance;
        final rim =
            _rim +
            2.5 *
                math.sin(i * 2 * math.pi / _points + _shape - _phase * 0.45) *
                _wob +
            math.min(16, speed * 0.012);
        final inside = tangent.distance == 0
            ? Offset.zero
            : Offset(-tangent.dy, tangent.dx) * (rim / tangent.distance);
        return Offset.lerp(center, _positions[i] + inside, gap)!;
      }),
    );
  }

  Path _trace(List<Offset> ring) {
    final start = (ring.last + ring.first) / 2;
    final path = Path()..moveTo(start.dx, start.dy);
    for (var i = 0; i < _points; i++) {
      final point = ring[i];
      final end = (point + ring[(i + 1) % _points]) / 2;
      path.quadraticBezierTo(point.dx, point.dy, end.dx, end.dy);
    }
    return path..close();
  }

  bool get hasDrop => _goal.isNotEmpty && !wholeMark;
  double get fade => reduced ? (2 * _fade - 1).abs() : 1;

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}
