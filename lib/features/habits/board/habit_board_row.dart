import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/tab_swipe_lock.dart';

import '../habit_dates.dart';
import '../models/habit.dart';
import '../models/habit_progress.dart';
import 'habit_board_actions.dart';
import 'habit_board_controller.dart';
import 'habit_remove_badge.dart';
import 'habit_row_drag.dart';
import 'habit_row_gesture.dart';
import 'habit_row_motion.dart';
import 'habit_row_view.dart';

const habitBoardSide = 18.0;

// room around a row for its badge, inside the box that takes touches
const _around = 20.0;
const _swipeFar = 80.0;
const _slideRoom = 30.0;
const _dragSlop = 10.0;

// a finger that stays on the menu goes on to edit
const _holdOn = Duration(milliseconds: 1500);

class HabitBoardRow extends StatefulWidget {
  const HabitBoardRow({
    super.key,
    required this.board,
    required this.drag,
    required this.id,
    required this.actions,
  });

  final HabitBoardController board;
  final HabitRowDrag drag;
  final String id;
  final HabitBoardActions actions;

  @override
  State<HabitBoardRow> createState() => _HabitBoardRowState();
}

class _HabitBoardRowState extends State<HabitBoardRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _slide;
  final _box = GlobalKey();
  double _dx = 0;
  bool _isSliding = false;
  bool _isAway = false;
  TabSwipeLock? _lock;
  Offset _heldAt = Offset.zero;
  Timer? _holding;

  HabitBoardController get _board => widget.board;
  Habit get _habit => _board.habit(widget.id);
  bool get _isLive => !_habit.archived;
  bool get _swipes => _isLive && !_board.isEditing && !isFutureDate(_board.day);

  @override
  void initState() {
    super.initState();
    // an archived row may never read it before it goes
    _slide = AnimationController.unbounded(vsync: this, value: 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _lock = TabSwipeLock.maybeOf(context);
  }

  @override
  void deactivate() {
    _isAway = true;
    super.deactivate();
  }

  @override
  void activate() {
    super.activate();
    _isAway = false;
  }

  @override
  void dispose() {
    _holding?.cancel();
    final lock = _lock;
    WidgetsBinding.instance.addPostFrameCallback((_) => lock?.release(this));
    _slide.dispose();
    super.dispose();
  }

  void _onHeld(Offset at) {
    if (_board.isEditing) return widget.drag.begin(widget.id, at);
    final box = _box.currentContext!.findRenderObject()! as RenderBox;
    HapticFeedback.mediumImpact();
    _board.openMenu(widget.id, box.localToGlobal(Offset.zero) & box.size);
    _heldAt = at;
    _holding = Timer(_holdOn, () => _takeOver(_heldAt));
  }

  void _onMove(Offset at) {
    if (widget.drag.isActive) return widget.drag.move(at);
    if (_board.menuId != widget.id) return;
    if ((at - _heldAt).distance > _dragSlop) _takeOver(at);
  }

  // the menu lets go of its row, which follows the finger from here
  void _takeOver(Offset at) {
    _holding?.cancel();
    if (_board.menuId != widget.id) return;
    _board.motion(widget.id)
      ..scale.value = habitLiftScale
      ..lift.value = 1;
    widget.drag.begin(widget.id, at);
  }

  void _onEnd(double velocity) {
    _holding?.cancel();
    if (widget.drag.isActive) widget.drag.end(velocity);
  }

  void _onCancel() {
    _holding?.cancel();
    // a row that leaves in the middle of a build may not tell anyone yet
    if (_isAway) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_board.isGone) widget.drag.cancel();
      });
      return;
    }
    if (widget.drag.isActive) widget.drag.cancel();
  }

  void _slideStart(DragStartDetails _) {
    _lock?.hold(this);
    setState(() {
      _dx = 0;
      _isSliding = true;
    });
  }

  void _slideBy(DragUpdateDetails details) {
    final was = _dx.abs() > _swipeFar;
    setState(() => _dx += details.delta.dx);
    if (was != _dx.abs() > _swipeFar) HapticFeedback.selectionClick();
    _slide.value = _dx.sign * _slideRoom * (1 - exp(-_dx.abs() / 60));
  }

  void _slideEnd() {
    _lock?.release(this);
    final dx = _dx;
    setState(() {
      _dx = 0;
      _isSliding = false;
    });
    if (MediaQuery.disableAnimationsOf(context)) {
      _slide.value = 0;
    } else {
      _slide.springTo(0, NumerSpring.release);
    }
    if (!_swipes) return;
    if (dx > _swipeFar) widget.actions.finish(_habit);
    if (dx < -_swipeFar) widget.actions.takeBack(_habit);
  }

  Map<Type, GestureRecognizerFactory> get _gestures => {
    HabitRowRecognizer:
        GestureRecognizerFactoryWithHandlers<HabitRowRecognizer>(
          () => HabitRowRecognizer(debugOwner: this),
          (recognizer) => recognizer
            ..isEditing = _board.isEditing
            ..onHeld = _onHeld
            ..onMove = _onMove
            ..onEnd = _onEnd
            ..onCancel = _onCancel,
        ),
    if (_swipes)
      HorizontalDragGestureRecognizer:
          GestureRecognizerFactoryWithHandlers<HorizontalDragGestureRecognizer>(
            () => HorizontalDragGestureRecognizer(debugOwner: this),
            (recognizer) => recognizer
              ..onStart = _slideStart
              ..onUpdate = _slideBy
              ..onEnd = ((_) => _slideEnd()),
          ),
  };

  @override
  Widget build(BuildContext context) {
    final motion = _board.motion(widget.id);
    return Positioned(
      left: habitBoardSide - _around,
      right: habitBoardSide - _around,
      top: 0,
      height: _board.rowHeight + 2 * _around,
      child: AnimatedBuilder(
        animation: Listenable.merge([motion.all, _board.jiggle, _slide]),
        builder: (context, child) => _place(motion, child!),
        child: IgnorePointer(
          ignoring: !motion.isShown,
          child: ExcludeSemantics(
            excluding: !motion.isShown,
            child: RepaintBoundary(child: _content(context)),
          ),
        ),
      ),
    );
  }

  Widget _place(HabitRowMotion motion, Widget child) {
    final jiggle = _board.jiggle;
    final isHeld = _board.heldId == widget.id;
    final sway = isHeld || !_isLive ? 0.0 : jiggle.amount;
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..translateByDouble(
          _slide.value,
          motion.y.value -
              _around +
              (sway == 0 ? 0 : motion.sway.bobAt(jiggle.seconds) * sway),
          0,
          1,
        )
        ..rotateZ(sway == 0 ? 0 : motion.sway.angleAt(jiggle.seconds) * sway)
        ..scaleByDouble(motion.scale.value, motion.scale.value, 1, 1),
      child: FadeTransition(
        opacity: AlwaysStoppedAnimation(motion.opacity.value.clamp(0.0, 1.0)),
        child: child,
      ),
    );
  }

  Widget _content(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        left: _around,
        top: _around,
        right: _around,
        bottom: _around,
        child: _lifted(
          RawGestureDetector(
            key: _box,
            gestures: _isLive ? _gestures : const {},
            child: _touchable(context),
          ),
        ),
      ),
      Positioned(
        left: 0,
        top: 0,
        width: habitBadgeTarget,
        height: habitBadgeTarget,
        child: HabitRemoveBadge(
          name: _habit.name,
          isShown: (_board.isEditing || !_isLive) && _board.heldId != widget.id,
          onTap: () => widget.actions.remove(_habit),
        ),
      ),
    ],
  );

  Widget _lifted(Widget child) {
    final scheme = Theme.of(context).colorScheme;
    final lift = _board.motion(widget.id).lift;
    // without the sway a line says that the rows can be moved
    final isOutlined = _board.isEditing && _board.isReduced;
    return AnimatedBuilder(
      animation: lift,
      builder: (context, child) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(NumerRadius.tile),
          boxShadow: lift.value > 0.01
              ? NumerShadow.lift(scheme.shadow, lift.value)
              : null,
        ),
        child: child,
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(NumerRadius.tile),
          border: isOutlined ? Border.all(color: scheme.outlineVariant) : null,
        ),
        child: child,
      ),
    );
  }

  Widget _touchable(BuildContext context) {
    final isEditing = _board.isEditing;
    final habit = _habit;
    final row = _view(habit);
    if (!_isLive) return row;
    return Semantics(
      container: true,
      customSemanticsActions: _spoken(context),
      child: CallbackShortcuts(
        bindings: isEditing
            ? {
                const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
                    _move(-1),
                const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
                    _move(1),
              }
            : const {},
        child: NumerPressable(
          style: NumerPressStyle.tile,
          onTap: () => isEditing
              ? widget.actions.edit(habit)
              : widget.actions.open(habit),
          child: row,
        ),
      ),
    );
  }

  Widget _view(Habit habit) {
    final isEditing = _board.isEditing;
    final isFuture = isFutureDate(_board.day);
    final then = habit.asOf(_board.day);
    final amount = habit.amountOn(_board.day);
    var share = then.isMet(amount) ? 1.0 : then.shareOf(amount);
    if (_isSliding) {
      final to = _dx > 0 ? 1.0 : then.shareOf(widget.actions.takenBack(habit));
      share = lerpDouble(share, to, min(1, _dx.abs() / _swipeFar))!;
    }
    return HabitRowView(
      // the list being edited shows what the habit asks for from now on
      habit: isEditing ? habit : then,
      amount: amount,
      share: share,
      isDone: then.isMet(amount) && !(_isSliding && _dx < 0),
      isDue: _board.isDue(widget.id),
      isEditing: isEditing,
      isFuture: isFuture && !isEditing,
      isSliding: _isSliding,
      onRing: () => widget.actions.toggle(habit),
      onRestore: () => widget.actions.restore(habit),
    );
  }

  Map<CustomSemanticsAction, VoidCallback> _spoken(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final id = widget.id;
    CustomSemanticsAction named(String label) =>
        CustomSemanticsAction(label: label);
    if (_board.isEditing) {
      return {
        if (_board.canMove(id, -1))
          named(l10n.homeMoveEarlier): () => _move(-1),
        if (_board.canMove(id, 1)) named(l10n.homeMoveLater): () => _move(1),
      };
    }
    return {
      named(l10n.edit): () => widget.actions.edit(_habit),
      named(l10n.delete): () => widget.actions.remove(_habit),
      named(l10n.habitReorder): _board.enterEdit,
    };
  }

  void _move(int by) {
    if (!_board.canMove(widget.id, by)) return;
    _board.moveBy(widget.id, by);
    SemanticsService.sendAnnouncement(
      View.of(context),
      AppLocalizations.of(context)!.homeWidgetPosition(
        _habit.name,
        _board.order.indexOf(widget.id) + 1,
        _board.order.length,
      ),
      Directionality.of(context),
    );
  }
}
