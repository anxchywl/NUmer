import 'dart:async';

import 'package:flutter/foundation.dart';

import '../grid/home_grid_controller.dart';
import '../home_anchors.dart';

const homeTourSteps = 4;
const homeTourGlide = Duration(milliseconds: 420);
const homeTourFade = Duration(milliseconds: 170);
const homeTourExit = Duration(milliseconds: 370);
const homeTourReducedExit = Duration(milliseconds: 200);
const _leaveEdit = Duration(milliseconds: 260);
const _afterMove = Duration(milliseconds: 200);
// a dropped tile has all but come to rest by then
const _landing = Duration(milliseconds: 560);
const _hintTime = Duration(milliseconds: 2400);

enum HomeTourStep {
  streak,
  widgets,
  move,
  add;

  // the user goes on by doing what the text says
  bool get isTask => this == move || this == add;
}

enum HomeTourEnd { finished, skipped, interrupted }

// what the tour points at now, the layer follows with its light and its bubble
class HomeTour extends ChangeNotifier {
  HomeTour(this.anchors, {required this.onEnd, required this.onGone});

  final HomeAnchors anchors;
  final ValueChanged<HomeTourEnd> onEnd;
  // the last of the light has faded
  final VoidCallback onGone;

  final _timers = <Timer>[];
  StreamSubscription<HomeGridEvent>? _events;
  Timer? _hintTimer;
  Timer? _landingTimer;
  List<int>? _orderBefore;
  int? _tileId;

  bool _isRunning = false;
  bool _isLeaving = false;
  bool _isHolding = false;
  bool _isMoving = false;
  bool _isMoved = false;
  bool _wasHeld = false;
  bool _hasHint = false;
  bool _isBubbleOn = false;
  HomeTourStep _step = HomeTourStep.streak;
  (HomeTourStep, bool) _told = (HomeTourStep.streak, false);

  HomeGridController get _grid => anchors.controller;
  bool get _isBusy => !_isRunning || _isLeaving;

  bool get isRunning => _isRunning;
  bool get isLeaving => _isLeaving;
  bool get isHolding => _isHolding;
  bool get hasHint => _hasHint;
  HomeTourStep get step => _step;
  int? get tileId => _tileId;

  // the tile was picked up once and now has to land in another place
  bool get isMoving => _isMoving;
  (HomeTourStep, bool) get lit => (_step, _isMoving);

  // the text in the bubble, it stays the old one until the light has arrived
  (HomeTourStep, bool) get told => _told;
  bool get isBubbleOn => _isBubbleOn && _grid.heldId == null;
  bool get reduced => _grid.reduced;

  bool get wantsTile =>
      !_isBusy && _step == HomeTourStep.move && !_isMoved && _tileId != null;
  bool get wantsPlus => !_isBusy && _step == HomeTourStep.add;

  // moving a widget needs a second place to move it to
  bool get canStart => _grid.tiles.length > 1 && anchors.streakRect != null;

  void start() {
    if (_isRunning) return;
    final scroll = _grid.viewport.scroll;
    if (scroll.hasClients) scroll.jumpTo(0);
    _grid.leaveEdit();
    _isRunning = true;
    _isLeaving = false;
    _step = HomeTourStep.streak;
    _told = lit;
    _events = _grid.events.listen(_onGrid);
    _grid.addListener(_onGridChange);
    _light();
  }

  void next() {
    if (_isBusy || _step.isTask) return;
    _go(HomeTourStep.values[_step.index + 1]);
  }

  void back() {
    if (_isBusy || _step == HomeTourStep.streak) return;
    final to = HomeTourStep.values[_step.index - 1];
    if (!_grid.isEditing) return _go(to);
    _clearTimers();
    _isMoved = true;
    _isBubbleOn = false;
    _grid.leaveEdit();
    _later(_leaveEdit, () => _go(to));
    notifyListeners();
  }

  void skip() {
    if (_isBusy) return;
    _grid.leaveEdit();
    _end(HomeTourEnd.skipped);
  }

  void finish() {
    if (!_isBusy) _end(HomeTourEnd.finished);
  }

  // something else took the screen, the tour goes without counting as seen
  void interrupt() {
    if (!_isRunning) return;
    if (_isLeaving) return _gone();
    _close();
    _grid.leaveEdit();
    _isLeaving = true;
    onEnd(HomeTourEnd.interrupted);
    _gone();
  }

  // a finger came down on the lit tile
  void touchDown() {
    if (!wantsTile || _isMoving) return;
    _isHolding = true;
    _setHint(false);
    _guide();
  }

  // it left again, or slid away, before the tile was picked up
  void touchLost() {
    if (!_isHolding) return;
    _isHolding = false;
    _setHint(true);
    _guide();
  }

  // the same move without a drag
  void moveForMe() {
    final id = _tileId;
    if (!wantsTile || id == null || _grid.heldId != null) return;
    _grid.enterEdit();
    _grid.moveBy(id, _grid.canMove(id, -1) ? -1 : 1);
    _moved();
  }

  void _onGrid(HomeGridEvent event) {
    if (_isBusy || _step != HomeTourStep.move) return;
    if (event.change != HomeGridChange.lifted) return;
    _landingTimer?.cancel();
    _orderBefore ??= _order();
    _isHolding = false;
    _setHint(false);
    if (_isMoving) return _guide();
    _isMoving = true;
    _light();
  }

  // the dropped event comes only when the last tremble is over, too late to go on
  void _onGridChange() {
    final isHeld = _grid.heldId != null;
    if (_wasHeld && !isHeld && _isMoving && !_isMoved) {
      _landingTimer?.cancel();
      _landingTimer = Timer(_landing, _landed);
    }
    _wasHeld = isHeld;
    notifyListeners();
  }

  void _landed() {
    if (_isBusy || _isMoved || !_isMoving) return;
    if (listEquals(_order(), _orderBefore)) return _setHint(true);
    _moved();
  }

  List<int> _order() => [for (final tile in _grid.tiles) tile.id];

  void _moved() {
    _isMoved = true;
    _guide();
    _later(_afterMove, () => _go(HomeTourStep.add));
  }

  void _go(HomeTourStep step) {
    if (_isBusy) return;
    _step = step;
    _landingTimer?.cancel();
    _isMoving = _isMoved = _isHolding = false;
    _orderBefore = null;
    if (step == HomeTourStep.add) _grid.enterEdit();
    _light();
    _showTarget();
  }

  // the light sets off, the bubble comes back once it is there
  void _light() {
    _clearTimers();
    _hasHint = _isBubbleOn = false;
    _pickTile();
    _guide();
    _later(reduced ? homeTourFade : homeTourGlide, () {
      _told = lit;
      _isBubbleOn = true;
      notifyListeners();
    });
  }

  // the page stands still for the user, so it comes to the step by itself
  void _showTarget() {
    final slot = _step == HomeTourStep.move
        ? _grid.slotOf(_tileId ?? -1)
        : null;
    if (slot != null) return _grid.viewport.reveal(slot, reduced: reduced);
    if (!_step.isTask) _grid.viewport.toTop(reduced: reduced);
  }

  void _pickTile() {
    final tiles = _grid.tiles;
    if (_grid.tileOf(_tileId ?? -1) != null) return;
    _tileId = tiles.length > 1 ? tiles[1].id : null;
  }

  // the grid tells its own listeners, this tour among them
  void _guide() => _grid.setGuide(
    HomeGuide(
      tileId: wantsTile ? _tileId : null,
      hops: wantsTile && !_isMoving && !_isHolding,
      plusHops: wantsPlus,
    ),
  );

  void _setHint(bool on) {
    _hintTimer?.cancel();
    _hasHint = on;
    if (on) _hintTimer = Timer(_hintTime, () => _setHint(false));
    notifyListeners();
  }

  void _end(HomeTourEnd how) {
    _close();
    _isLeaving = true;
    onEnd(how);
    notifyListeners();
    _later(reduced ? homeTourReducedExit : homeTourExit, _gone);
  }

  void _close() {
    _clearTimers();
    _events?.cancel();
    _grid.removeListener(_onGridChange);
    _grid.setGuide(null);
    _isBubbleOn = _isHolding = _hasHint = false;
  }

  void _gone() {
    _clearTimers();
    _isRunning = _isLeaving = _isMoving = _isMoved = false;
    _tileId = null;
    onGone();
  }

  void _later(Duration delay, VoidCallback run) =>
      _timers.add(Timer(delay, run));

  void _clearTimers() {
    _hintTimer?.cancel();
    _landingTimer?.cancel();
    for (final timer in _timers) {
      timer.cancel();
    }
    _timers.clear();
  }

  @override
  void dispose() {
    _isRunning = false;
    _clearTimers();
    _events?.cancel();
    _grid.removeListener(_onGridChange);
    super.dispose();
  }
}
