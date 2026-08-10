import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/shared/widgets/jiggle.dart';

import '../models/habit.dart';
import '../widgets/habits_due_on.dart';
import 'habit_row_motion.dart';

const habitRowGap = 12.0;
const habitArchiveLabelHeight = 58.0;

// which rows stand where, on the page and while it is edited
class HabitBoardController extends ChangeNotifier {
  HabitBoardController(this._vsync, {required this.onReorder})
    : jiggle = Jiggle(_vsync);

  final TickerProvider _vsync;
  final Future<void> Function(List<String> order) onReorder;
  final Jiggle jiggle;

  final _motions = <String, HabitRowMotion>{};
  final _known = <String, Habit>{};
  List<Habit>? _live;
  List<Habit> _archived = const [];
  List<String> _order = const [];
  DateTime _day = DateTime.now();
  WeekStart _weekStart = WeekStart.monday;
  bool isReduced = false;
  double rowHeight = 80;

  bool _isEditing = false;
  String? _heldId;
  String? _droppedId;
  String? _menuId;

  // held until the storage tells the same, so a sync in between cannot undo a move
  List<String>? _movedOrder;
  List<String>? _savingOrder;

  // where the held row is on the screen, its menu is drawn over the page
  Rect menuRect = Rect.zero;

  bool get isLoaded => _live != null;
  bool get isGone => _isDisposed;
  bool get isEditing => _isEditing;
  bool get isMenuOpen => _menuId != null;
  String? get heldId => _heldId;
  String? get droppedId => _droppedId;
  String? get menuId => _menuId;
  DateTime get day => _day;
  double get pitch => rowHeight + habitRowGap;
  List<String> get order => _order;
  List<Habit> get live => _live ?? const [];
  List<Habit> get archived => _archived;

  // archived habits stand under the others while editing, and alone when no other is left
  bool get showsArchived =>
      isLoaded && _archived.isNotEmpty && (_isEditing || live.isEmpty);

  List<String> get visible => _isEditing
      ? _order
      : [
          for (final id in _order)
            if (isDue(id)) id,
        ];

  // the rows from back to front, with those that are still fading out
  List<String> get painted {
    int rank(String id) {
      if (id == _heldId || id == _droppedId) return 2;
      return _motions[id]!.isShown ? 1 : 0;
    }

    final ids = _motions.keys.toList();
    return [
      for (var at = 0; at < 3; at++) ...ids.where((id) => rank(id) == at),
    ];
  }

  Habit habit(String id) => _known[id]!;
  HabitRowMotion motion(String id) => _motions[id]!;
  bool isDue(String id) => isHabitDueOn(habit(id), _day, _weekStart);
  bool isArchived(String id) => habit(id).archived;

  double get archiveTop => _isEditing && _order.isNotEmpty
      ? _order.length * pitch - habitRowGap + habitArchiveLabelHeight - 24
      : 0;

  double get height {
    if (showsArchived) {
      return archiveTop + 24 + _archived.length * pitch;
    }
    return max(1, visible.length) * pitch;
  }

  void setMetrics({required double rowHeight, required bool isReduced}) {
    this.isReduced = isReduced;
    if (this.rowHeight == rowHeight) return;
    this.rowHeight = rowHeight;
    _place(isFirst: true);
  }

  void setHabits(List<Habit> live, List<Habit> archived) {
    final isFirst = !isLoaded;
    _live = live;
    // for a moment a habit may be told as both
    final names = {for (final habit in live) habit.id};
    _archived = [
      for (final habit in archived)
        if (!names.contains(habit.id)) habit,
    ];
    _known.addAll({
      for (final habit in [...archived, ...live]) habit.id: habit,
    });
    final stored = [for (final habit in live) habit.id];
    _order = _merged(
      _movedOrder ?? (_heldId == null ? stored : _order),
      stored,
    );
    if (_heldId != null && !_order.contains(_heldId)) {
      _heldId = null;
      _forgetMove();
    }
    if (_menuId != null && !_order.contains(_menuId)) _menuId = null;
    if (_isEditing && live.isEmpty) _setEditing(false);
    _changed(isFirst: isFirst);
  }

  // the wanted order, without habits that left and with the new ones at the end
  static List<String> _merged(List<String> wanted, List<String> stored) => [
    ...wanted.where(stored.contains),
    ...stored.where((id) => !wanted.contains(id)),
  ];

  Future<void> _saveOrder(List<String> order) async {
    _savingOrder = order;
    try {
      await onReorder(order);
    } finally {
      if (identical(_movedOrder, order)) _movedOrder = null;
      if (identical(_savingOrder, order)) _savingOrder = null;
    }
  }

  // back to the stored order, or to the one that is on its way there
  void _forgetMove() {
    _movedOrder = _savingOrder;
    final stored = [for (final habit in live) habit.id];
    _order = _merged(_movedOrder ?? stored, stored);
  }

  void clear() {
    _live = null;
    _archived = const [];
    _order = const [];
    _movedOrder = _savingOrder = null;
    _heldId = _droppedId = _menuId = null;
    _setEditing(false);
    for (final motion in _motions.values) {
      motion.dispose();
    }
    _motions.clear();
    _known.clear();
    notifyListeners();
  }

  void setDay(DateTime day, WeekStart weekStart) {
    if (day == _day && weekStart == _weekStart) return;
    _day = day;
    _weekStart = weekStart;
    _changed();
  }

  void openMenu(String id, Rect rect) {
    if (_menuId != null || _isEditing) return;
    _menuId = id;
    menuRect = rect;
    notifyListeners();
  }

  void closeMenu() {
    if (_menuId == null) return;
    _menuId = null;
    notifyListeners();
  }

  void enterEdit() {
    if (_isEditing || live.isEmpty) return;
    _menuId = null;
    _setEditing(true);
    _changed();
  }

  void leaveEdit() {
    if (!_isEditing) return;
    _setEditing(false);
    _changed();
  }

  void _setEditing(bool isEditing) {
    _isEditing = isEditing;
    jiggle.set(on: isEditing && !isReduced);
  }

  void lift(String id) {
    enterEdit();
    _droppedId = null;
    _heldId = id;
    motion(id).raise(isReduced: isReduced);
    notifyListeners();
  }

  void hold(double top) => motion(_heldId!).y.value = top;

  // the order with the held row at this height
  List<String> orderAt(double top) {
    final id = _heldId!;
    final rest = _order.where((other) => other != id).toList();
    return rest..insert((top / pitch).round().clamp(0, rest.length), id);
  }

  void reorderHeld(List<String> order) {
    if (listEquals(order, _order)) return;
    _order = _movedOrder = order;
    _changed();
  }

  void drop(double velocity, {required bool hasMoved}) {
    final id = _heldId;
    if (id == null) return;
    _heldId = null;
    _droppedId = id;
    if (hasMoved) {
      unawaited(_saveOrder(_movedOrder = _order));
    } else {
      _forgetMove();
      _place();
    }
    motion(id)
        .settle(_order.indexOf(id) * pitch, velocity, isReduced: isReduced)
        .whenCompleteOrCancel(() {
          if (_droppedId != id) return;
          _droppedId = null;
          _notifyLater();
        });
    notifyListeners();
  }

  bool canMove(String id, int by) {
    final to = _order.indexOf(id) + by;
    return _isEditing && _order.contains(id) && to >= 0 && to < _order.length;
  }

  void moveBy(String id, int by) {
    if (!canMove(id, by)) return;
    final order = [..._order];
    final from = order.indexOf(id);
    order
      ..removeAt(from)
      ..insert(from + by, id);
    _order = _movedOrder = order;
    unawaited(_saveOrder(order));
    _changed();
  }

  void _changed({bool isFirst = false}) {
    _place(isFirst: isFirst);
    notifyListeners();
  }

  void _place({bool isFirst = false}) {
    if (!isLoaded) return;
    final tops = <String, double>{
      for (final (index, id) in visible.indexed) id: index * pitch,
      if (showsArchived)
        for (final (index, habit) in _archived.indexed)
          habit.id: archiveTop + 24 + index * pitch,
    };
    for (final MapEntry(key: id, value: top) in tops.entries) {
      final isNew = !_motions.containsKey(id);
      final motion = _motions.putIfAbsent(
        id,
        () => HabitRowMotion(_vsync, top),
      );
      if (id == _heldId) {
        motion.target = top;
        continue;
      }
      motion.show(top, isReduced: isReduced, isFirst: isFirst && isNew);
      if (isFirst && !isNew) motion.y.value = motion.target = top;
    }
    for (final id in _motions.keys.toList()) {
      if (!tops.containsKey(id)) _hide(id);
    }
  }

  void _hide(String id) {
    final motion = _motions[id]!;
    if (!motion.isShown) return;
    motion.hide(isReduced: isReduced).whenCompleteOrCancel(() {
      if (motion.isShown || _motions[id] != motion || _isDisposed) return;
      _motions.remove(id);
      motion.dispose();
      _notifyLater();
    });
  }

  bool _isDisposed = false;

  // springs may end inside a frame, where nobody may be told
  void _notifyLater() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!_isDisposed) notifyListeners();
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  @override
  void dispose() {
    _isDisposed = true;
    for (final motion in _motions.values) {
      motion.dispose();
    }
    jiggle.dispose();
    super.dispose();
  }
}
