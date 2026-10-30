import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:numer_ui/numer_ui.dart';

import 'habit_board_controller.dart';

const _dwell = Duration(milliseconds: 200);
const _edge = 48.0;
const _edgeSpeed = 800.0;
const _maxVelocity = 3000.0;

// rows open up around a lifted one, so only a real move may reorder
const _moveSlop = 30.0;

// one lifted row that follows a finger and scrolls the page at its edges
class HabitRowDrag {
  HabitRowDrag(this._board, this._scroll, TickerProvider vsync) {
    _scroller = vsync.createTicker(_autoScroll);
  }

  final HabitBoardController _board;
  final ScrollController _scroll;
  late final Ticker _scroller;

  // the part of the screen between the header and the tab bar
  double topEdge = 0;
  double bottomEdge = double.infinity;

  Offset _start = Offset.zero;
  Offset _at = Offset.zero;
  double _origin = 0;
  double _startScroll = 0;
  bool _hasMoved = false;
  List<String> _before = const [];
  List<String>? _candidate;
  Timer? _dwelling;
  Duration _lastTick = Duration.zero;

  bool get isActive => _board.heldId != null;

  void begin(String id, Offset at) {
    if (isActive || _board.isArchived(id)) return;
    _start = _at = at;
    _hasMoved = false;
    _before = _board.order;
    _board.lift(id);
    if (!isActive) return;
    _origin = _board.motion(id).y.value;
    _startScroll = _scroll.offset;
    _lastTick = Duration.zero;
    if (!_scroller.isActive) _scroller.start();
    NumerFeedback.play(NumerTouch.lift);
  }

  void move(Offset at) {
    _at = at;
    if (isActive) _follow();
  }

  void _follow() {
    final top = _origin + _at.dy - _start.dy + _scroll.offset - _startScroll;
    _board.hold(top);
    if (!_hasMoved && (top - _origin).abs() < _moveSlop) return;
    _hasMoved = true;
    final order = _board.orderAt(top);
    if (listEquals(order, _board.order)) {
      _forget();
      return;
    }
    if (listEquals(order, _candidate)) return;
    _dwelling?.cancel();
    _candidate = order;
    _dwelling = Timer(_dwell, () {
      _candidate = null;
      if (!isActive) return;
      NumerFeedback.play(NumerTouch.pick);
      _board.reorderHeld(order);
    });
  }

  void _forget() {
    _dwelling?.cancel();
    _candidate = null;
  }

  void _autoScroll(Duration elapsed) {
    final seconds = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    if (!isActive) return _scroller.stop();
    final top = topEdge + _edge;
    final bottom = bottomEdge - _edge;
    var pull = 0.0;
    if (_at.dy < top) pull = -min(1.0, (top - _at.dy) / _edge);
    if (_at.dy > bottom) pull = min(1.0, (_at.dy - bottom) / _edge);
    if (pull == 0) return;
    final position = _scroll.position;
    final to = (position.pixels + pull * _edgeSpeed * seconds)
        .clamp(
          position.minScrollExtent,
          max(position.minScrollExtent, position.maxScrollExtent),
        )
        .toDouble();
    if (to == position.pixels) return;
    _scroll.jumpTo(to);
    _follow();
  }

  // a drop counts at once, only a passing row waits for the dwell
  void end(double velocity) {
    if (!isActive) return cancel();
    if (_candidate case final candidate?) _board.reorderHeld(candidate);
    _stop();
    _board.drop(
      velocity.clamp(-_maxVelocity, _maxVelocity).toDouble(),
      hasMoved: !listEquals(_before, _board.order),
    );
  }

  void cancel() {
    _stop();
    _board.drop(0, hasMoved: !listEquals(_before, _board.order));
  }

  void _stop() {
    _forget();
    if (_scroller.isActive) _scroller.stop();
  }

  void dispose() {
    _forget();
    _scroller.dispose();
  }
}
