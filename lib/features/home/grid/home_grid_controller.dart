import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/widgets/jiggle.dart';

import 'home_grid_order.dart';
import 'home_grid_packing.dart';
import 'home_grid_viewport.dart';
import 'home_layout_store.dart';
import 'home_tile_drag.dart';
import 'home_tile_motion.dart';
import 'home_widget.dart';

enum HomeGridChange { editing, lifted, dropped, moved, resized, added, removed }

class HomeGridEvent {
  const HomeGridEvent(this.change, [this.tile]);

  final HomeGridChange change;
  final HomePlacement? tile;
}

// while a tour runs only this tile may answer, a hold lifts it without its menu
class HomeGuide {
  const HomeGuide({this.tileId, this.hops = false, this.plusHops = false});

  final int? tileId;
  final bool hops;
  final bool plusHops;
}

// what is on the grid and what the user does to it, positions live in the motions
class HomeGridController extends ChangeNotifier {
  HomeGridController({
    required TickerProvider vsync,
    required this.store,
    required this.viewport,
  }) : _vsync = vsync,
       jiggle = Jiggle(vsync),
       menuShow = AnimationController.unbounded(vsync: vsync, value: 0) {
    drag = HomeTileDrag(this, vsync);
    store.addListener(_onStore);
  }

  final TickerProvider _vsync;
  final HomeLayoutStore store;
  final HomeGridViewport viewport;
  final Jiggle jiggle;
  final AnimationController menuShow;
  late final HomeTileDrag drag;

  final _events = StreamController<HomeGridEvent>.broadcast(sync: true);
  final _motions = <int, HomeTileMotion>{};
  final _leaving = <int, HomePlacement>{};
  final _unseen = <int>{};
  List<HomePlacement> _tiles = const [];
  Set<HomeWidgetKind> _hidden = const {};
  String _uid = '';
  bool _reduced = false;
  bool _isEditing = false;
  bool _isVisible = true;
  bool _isMenuOpen = false;
  int? _menuId;
  int? _heldId;
  int? _landingId;
  HomeGuide? _guide;
  bool _isDisposed = false;

  // lifted and dropped are what a tour waits for
  Stream<HomeGridEvent> get events => _events.stream;
  List<HomePlacement> get tiles => _tiles;
  Iterable<HomePlacement> get leaving => _leaving.values;
  double get height => packHomeGrid(_tiles).height;
  bool get reduced => _reduced;
  bool get isEditing => _isEditing;
  bool get isMenuOpen => _isMenuOpen;
  int? get menuId => _menuId;
  int? get heldId => _heldId;
  HomeGuide? get guide => _guide;

  // painted above the others, in the hand or on its way down
  int? get raisedId => _heldId ?? _landingId ?? (_isEditing ? null : _menuId);

  HomeTileMotion motionOf(int id) => _motions[id]!;

  HomePlacement? tileOf(int id) =>
      _tiles.where((tile) => tile.id == id).firstOrNull;

  Rect? screenRectOf(int id) {
    final motion = _motions[id];
    return motion == null ? null : viewport.toScreen(motion.rect);
  }

  // runs inside a build, so it changes state without telling anyone
  void bind({
    required String uid,
    required Set<HomeWidgetKind> hidden,
    required bool reduced,
  }) {
    if (uid != _uid) _forgetAccount();
    _uid = uid;
    _hidden = hidden;
    _reduced = reduced;
    _updateJiggle();
    _load();
  }

  void _forgetAccount() {
    drag.release();
    _heldId = _landingId = _menuId = null;
    _isEditing = _isMenuOpen = false;
    // the shell also listens and is not part of this build
    _tellAfterBuild(resetsMenu: true);
    _leaving.clear();
    for (final motion in _motions.values) {
      motion.dispose();
    }
    _motions.clear();
  }

  void _onStore() {
    _load();
    notifyListeners();
  }

  void _load() {
    final shown = [
      for (final tile in store.tiles(_uid))
        if (!_hidden.contains(tile.kind)) tile,
    ];
    if (_heldId != null) {
      final place = {for (final (i, tile) in _tiles.indexed) tile.id: i};
      shown.sort((a, b) => (place[a.id] ?? 0).compareTo(place[b.id] ?? 0));
    }
    _tiles = shown;
    _letGoOfMissing();
    _arrange();
  }

  // a flag can hide the module of a tile that is in the hand or has its menu open
  void _letGoOfMissing() {
    final hadMenu = _isMenuOpen;
    bool isMissing(int? id) => id != null && tileOf(id) == null;
    if (!isMissing(_heldId) && !isMissing(_landingId) && !isMissing(_menuId)) {
      return;
    }
    if (isMissing(_heldId)) {
      drag.release();
      _heldId = null;
    }
    if (isMissing(_landingId)) _landingId = null;
    if (isMissing(_menuId)) {
      _menuId = null;
      _isMenuOpen = false;
    }
    _tellAfterBuild(resetsMenu: hadMenu && !_isMenuOpen);
  }

  void _tellAfterBuild({required bool resetsMenu}) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_isDisposed) return;
        if (resetsMenu && !_isMenuOpen) menuShow.value = 0;
        notifyListeners();
      });

  void _arrange() {
    final rects = packHomeGrid(_tiles).rects;
    _motions.removeWhere((id, motion) {
      if (rects.containsKey(id) || _leaving.containsKey(id)) return false;
      motion.dispose();
      return true;
    });
    for (final MapEntry(key: id, value: rect) in rects.entries) {
      final motion = _motions[id];
      if (motion == null) {
        _motions[id] = HomeTileMotion(
          _vsync,
          rect,
          visible: !_unseen.contains(id),
        );
        continue;
      }
      motion.moveTo(rect, reduced: _reduced, held: id == _heldId);
    }
  }

  void setGuide(HomeGuide? guide) {
    _guide = guide;
    notifyListeners();
  }

  void setVisible(bool visible) {
    if (visible == _isVisible) return;
    _isVisible = visible;
    _updateJiggle();
    if (!visible) leaveEdit();
  }

  void _updateJiggle() => jiggle.set(on: _isEditing && _isVisible && !_reduced);

  void enterEdit({bool haptic = false}) {
    if (_isEditing) return;
    if (haptic) NumerFeedback.play(NumerTouch.lift);
    _isEditing = true;
    _updateJiggle();
    notifyListeners();
    _emit(HomeGridChange.editing);
  }

  void leaveEdit() {
    closeMenu();
    if (!_isEditing) return;
    drag.abort();
    _isEditing = false;
    _updateJiggle();
    notifyListeners();
    _emit(HomeGridChange.editing);
  }

  void openMenu(int id, {bool haptic = false}) {
    final tile = tileOf(id);
    if (tile == null) return;
    if (haptic) NumerFeedback.play(NumerTouch.lift);
    if (_menuId != null && _menuId != id) _motions[_menuId]?.rest();
    _menuId = id;
    _isMenuOpen = true;
    if (!_isEditing) {
      _motions[id]!.raise(homeMenuScale(tile.size), reduced: _reduced);
    }
    _showMenu(1, NumerSpring.pop);
    notifyListeners();
  }

  void closeMenu() {
    if (!_isMenuOpen) return;
    _isMenuOpen = false;
    if (_heldId != _menuId) _motions[_menuId]?.rest();
    notifyListeners();
    _showMenu(0, NumerSpring.exit).whenCompleteOrCancel(() {
      if (_isMenuOpen || _menuId == null) return;
      _menuId = null;
      notifyListeners();
    });
  }

  TickerFuture _showMenu(double to, NumerSpring spring) =>
      menuShow.springTo(to, spring, velocity: menuShow.velocity);

  // the finger already holds the tile where it is
  void lift(int id) {
    final tile = tileOf(id);
    if (tile == null) return;
    NumerFeedback.play(NumerTouch.lift);
    _heldId = id;
    _landingId = null;
    closeMenu();
    enterEdit();
    _motions[id]!.raise(homeLiftScale(tile.size), reduced: _reduced);
    notifyListeners();
    _emit(HomeGridChange.lifted, tile);
  }

  void reorderHeld(List<int> order) {
    final byId = {for (final tile in _tiles) tile.id: tile};
    if (order.length != byId.length || !order.every(byId.containsKey)) return;
    _tiles = [for (final id in order) byId[id]!];
    _arrange();
    notifyListeners();
  }

  void drop(int id, Offset velocity) {
    final motion = _motions[id];
    if (motion == null || _heldId != id) return;
    _heldId = null;
    _landingId = id;
    _saveOrder();
    motion
        .settle(velocity, reduced: _reduced)
        .whenCompleteOrCancel(() => _landed(id));
  }

  void _landed(int id) {
    if (_landingId != id) return;
    _landingId = null;
    NumerFeedback.play(NumerTouch.drop);
    notifyListeners();
    _emit(HomeGridChange.dropped, tileOf(id));
  }

  void _saveOrder() => store.reorder(
    _uid,
    homeOrderWithHidden(store.tiles(_uid), [for (final t in _tiles) t.id]),
  );

  bool canMove(int id, int by) {
    final to = _tiles.indexWhere((tile) => tile.id == id) + by;
    return to >= 0 && to < _tiles.length;
  }

  void moveBy(int id, int by) {
    if (!canMove(id, by) || _heldId != null) return;
    NumerFeedback.play(NumerTouch.pick);
    final from = _tiles.indexWhere((tile) => tile.id == id);
    final next = [..._tiles];
    next.insert(from + by, next.removeAt(from));
    _tiles = next;
    _saveOrder();
    _emit(HomeGridChange.moved, tileOf(id));
  }

  void resize(int id, HomeWidgetSize size) {
    closeMenu();
    if (tileOf(id) case final tile? when tile.size != size) {
      store.resize(_uid, id, size);
      _emit(HomeGridChange.resized, tileOf(id));
    }
  }

  void remove(int id) {
    final tile = tileOf(id);
    if (tile == null) return;
    NumerFeedback.play(NumerTouch.remove);
    closeMenu();
    _leaving[id] = tile;
    _motions[id]!.leave(reduced: _reduced).whenCompleteOrCancel(() {
      if (_leaving.remove(id) == null) return;
      _motions.remove(id)?.dispose();
      notifyListeners();
    });
    store.remove(_uid, id);
    _emit(HomeGridChange.removed, tile);
  }

  // stays unseen until a copy of it arrives, see reveal
  HomePlacement add(HomeWidgetKind kind, HomeWidgetSize size) {
    final stored = store.tiles(_uid);
    final slot = freeHomeSlot(_tiles, size);
    final at = slot < _tiles.length
        ? stored.indexWhere((tile) => tile.id == _tiles[slot].id)
        : stored.length;
    _unseen.add(stored.fold(0, (top, t) => t.id > top ? t.id : top) + 1);
    return store.add(_uid, kind, size, at: at);
  }

  void show(int id, {bool fade = false}) {
    if (!_unseen.remove(id)) return;
    final motion = _motions[id];
    if (fade) {
      motion?.fadeIn();
    } else {
      motion?.opacity.value = 1;
    }
  }

  // the copy of a new tile arrived, the real one takes its place
  void land(int id, {bool fade = false}) {
    show(id, fade: fade);
    NumerFeedback.play(NumerTouch.drop);
    _emit(HomeGridChange.added, tileOf(id));
  }

  Rect? slotOf(int id) => _motions[id]?.target;

  Rect? slotOnScreen(int id) {
    final motion = _motions[id];
    return motion == null ? null : viewport.toScreen(motion.target);
  }

  void _emit(HomeGridChange change, [HomePlacement? tile]) =>
      _events.add(HomeGridEvent(change, tile));

  @override
  void dispose() {
    _isDisposed = true;
    store.removeListener(_onStore);
    drag.dispose();
    _landingId = null;
    _leaving.clear();
    _menuId = null;
    for (final motion in _motions.values) {
      motion.dispose();
    }
    _motions.clear();
    jiggle.dispose();
    menuShow.dispose();
    _events.close();
    super.dispose();
  }
}
