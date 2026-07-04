import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/widgets/tab_swipe_lock.dart';

import 'home_grid_controller.dart';
import 'home_grid_order.dart';

const homeDragSlop = 10.0;
const _holdThrough = Duration(milliseconds: 1500);
const _dwell = Duration(milliseconds: 200);
const _tickGap = Duration(milliseconds: 100);
const _edge = 48.0;
const _edgeSpeed = 800.0;
const _maxVelocity = 3000.0;

// follows one finger through the pointer router, so a drag outlives the widget it began on
class HomeTileDrag {
  HomeTileDrag(this._grid, TickerProvider vsync)
    : _slack = AnimationController.unbounded(vsync: vsync, value: 0) {
    _slack.addListener(_place);
    _scroller = vsync.createTicker(_autoScroll);
  }

  final HomeGridController _grid;
  // the tile trails the first few points of the drag instead of jumping there
  final AnimationController _slack;
  late final Ticker _scroller;

  // the shell must not turn the page under a tile that moves sideways
  TabSwipeLock? swipeLock;

  int? _pointer;
  int _id = 0;
  bool _isLifted = false;
  bool _opensMenu = false;
  Offset _start = Offset.zero;
  Offset _at = Offset.zero;
  Offset _origin = Offset.zero;
  Offset _lead = Offset.zero;
  double _startScroll = 0;
  VelocityTracker? _velocity;
  Timer? _hold;
  Timer? _dwelling;
  List<int>? _candidate;
  Duration _lastTick = Duration.zero;
  final _sinceHaptic = Stopwatch();

  bool get isActive => _pointer != null;

  // a tap opens the menu, unless holding the tile already did
  void press(int id, PointerDownEvent down, {required bool opensMenu}) {
    if (isActive) return;
    _track(id, down.pointer, down.position, down.kind);
    _opensMenu = opensMenu;
    if (!opensMenu) _hold = Timer(_holdThrough, _lift);
  }

  // a tile that is already in the hand, carried over from the add sheet
  void carry(int id, PointerDownEvent down, Offset at) {
    if (isActive) return;
    _track(id, down.pointer, down.position, down.kind);
    _grid.motionOf(id).hold(at);
    _lift();
  }

  void _track(int id, int pointer, Offset position, PointerDeviceKind kind) {
    _id = id;
    _pointer = pointer;
    _start = _at = position;
    _isLifted = false;
    _velocity = VelocityTracker.withKind(kind);
    GestureBinding.instance.pointerRouter.addRoute(pointer, _route);
    swipeLock?.hold(this);
  }

  void _route(PointerEvent event) {
    switch (event) {
      case PointerMoveEvent():
        _at = event.position;
        _velocity?.addPosition(event.timeStamp, event.position);
        if (_isLifted) {
          _place();
        } else if ((_at - _start).distance > homeDragSlop) {
          _lift();
        }
      case PointerUpEvent():
        _applyCandidate();
        _finish(_velocity?.getVelocity().pixelsPerSecond ?? Offset.zero);
      case PointerCancelEvent():
        _opensMenu = false;
        _finish(Offset.zero);
      default:
    }
  }

  void _lift() {
    _hold?.cancel();
    if (_grid.tileOf(_id) == null) return abort();
    _isLifted = true;
    _origin = _grid.motionOf(_id).rect.topLeft;
    _startScroll = _grid.viewport.offset;
    _lead = _at - _start;
    _grid.lift(_id);
    _slack.value = 1;
    _slack.springTo(0, NumerSpring.follow);
    _lastTick = Duration.zero;
    // a tour keeps the page still
    if (!_scroller.isActive && _grid.guide == null) _scroller.start();
  }

  void _place() {
    if (!_isLifted) return;
    final viewport = _grid.viewport;
    final moved =
        _at -
        _start -
        _lead * _slack.value +
        Offset(0, viewport.offset - _startScroll);
    final motion = _grid.motionOf(_id);
    motion.hold(_origin + moved / viewport.scale);
    _retarget(motion.x.value, motion.y.value, motion.target.size);
  }

  void _retarget(double x, double y, Size size) {
    final order = nearestHomeOrder(
      _grid.tiles,
      _id,
      x + size.width / 2,
      y + size.height / 2,
    );
    if (listEquals(order, [for (final tile in _grid.tiles) tile.id])) {
      _dwelling?.cancel();
      _candidate = null;
      return;
    }
    if (listEquals(order, _candidate)) return;
    _dwelling?.cancel();
    _candidate = order;
    _dwelling = Timer(_dwell, () {
      _candidate = null;
      if (!_isLifted) return;
      _tick();
      _grid.reorderHeld(order);
    });
  }

  void _tick() {
    if (_sinceHaptic.isRunning && _sinceHaptic.elapsed < _tickGap) return;
    _sinceHaptic
      ..reset()
      ..start();
    HapticFeedback.selectionClick();
  }

  void _autoScroll(Duration elapsed) {
    final seconds = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    final viewport = _grid.viewport;
    final top = viewport.topEdge + _edge;
    final bottom = viewport.bottomEdge - _edge;
    var pull = 0.0;
    if (_at.dy < top) pull = -min(1.0, (top - _at.dy) / _edge);
    if (_at.dy > bottom) pull = min(1.0, (_at.dy - bottom) / _edge);
    if (pull == 0) return;
    if (viewport.scrollBy(pull * _edgeSpeed * seconds)) _place();
  }

  // a drop counts at once, only a passing tile waits for the dwell
  void _applyCandidate() {
    if (!_isLifted) return;
    _slack.value = 0;
    _place();
    if (_candidate case final candidate?) _grid.reorderHeld(candidate);
  }

  void _finish(Offset velocity) {
    final wasLifted = _isLifted;
    final opensMenu = _opensMenu;
    if (wasLifted) {
      _slack.value = 0;
      _place();
    }
    release();
    if (wasLifted) {
      final speed = velocity / _grid.viewport.scale;
      _grid.drop(
        _id,
        Offset(
          speed.dx.clamp(-_maxVelocity, _maxVelocity),
          speed.dy.clamp(-_maxVelocity, _maxVelocity),
        ),
      );
    } else if (opensMenu) {
      _grid.openMenu(_id);
    }
  }

  void abort() {
    final wasLifted = _isLifted;
    release();
    if (wasLifted) _grid.drop(_id, Offset.zero);
  }

  void release() {
    final pointer = _pointer;
    if (pointer != null) {
      GestureBinding.instance.pointerRouter.removeRoute(pointer, _route);
      _unlock();
    }
    _pointer = null;
    _isLifted = false;
    _candidate = null;
    _hold?.cancel();
    _dwelling?.cancel();
    if (_scroller.isActive) _scroller.stop();
  }

  // an account change ends the drag inside a build, where nobody may be notified
  void _unlock() {
    final scheduler = SchedulerBinding.instance;
    if (scheduler.schedulerPhase != SchedulerPhase.persistentCallbacks) {
      swipeLock?.release(this);
      return;
    }
    scheduler.addPostFrameCallback((_) {
      if (!isActive) swipeLock?.release(this);
    });
  }

  void dispose() {
    // the lock goes away together with the shell that holds home
    swipeLock = null;
    release();
    _slack.dispose();
    _scroller.dispose();
  }
}
