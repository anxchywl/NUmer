import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../habit_dates.dart';
import '../models/habit_progress.dart';
import 'habit_board_actions.dart';
import 'habit_board_controller.dart';
import 'habit_row_motion.dart';
import 'habit_row_view.dart';

const _height = 52.0;
const _minWidth = 262.0;
const _gap = 14.0;

// draws the held row and its menu above the whole shell, not as a route:
// a route would take the finger away that may still go on to drag
class HabitHoldMenu extends StatefulWidget {
  const HabitHoldMenu({
    super.key,
    required this.board,
    required this.actions,
    required this.child,
  });

  final HabitBoardController board;
  final HabitBoardActions actions;
  final Widget child;

  @override
  State<HabitHoldMenu> createState() => _HabitHoldMenuState();
}

class _HabitHoldMenuState extends State<HabitHoldMenu>
    with SingleTickerProviderStateMixin {
  final _portal = OverlayPortalController();
  late final AnimationController _shown;
  String? _id;

  @override
  void initState() {
    super.initState();
    _shown = AnimationController.unbounded(vsync: this, value: 0);
    widget.board.addListener(_follow);
  }

  @override
  void dispose() {
    widget.board.removeListener(_follow);
    _shown.dispose();
    super.dispose();
  }

  void _follow() {
    final id = widget.board.menuId;
    if (id != null) {
      if (id == _id && _portal.isShowing) return;
      _id = id;
      _portal.show();
      _shown.springTo(1, NumerSpring.pop, velocity: _shown.velocity);
      return;
    }
    if (_id == null) return;
    // the row itself follows the finger now, its copy would stay behind
    if (widget.board.isEditing) {
      _shown.value = 0;
      return _hide();
    }
    _shown.springTo(0, NumerSpring.exit).whenCompleteOrCancel(() {
      if (mounted && widget.board.menuId == null) _hide();
    });
  }

  void _hide() {
    _id = null;
    if (_portal.isShowing) _portal.hide();
  }

  void _choose(VoidCallback action) {
    widget.board.closeMenu();
    action();
  }

  @override
  Widget build(BuildContext context) => OverlayPortal(
    controller: _portal,
    overlayLocation: OverlayChildLocation.rootOverlay,
    overlayChildBuilder: _layer,
    child: widget.child,
  );

  Widget _layer(BuildContext context) {
    final id = _id;
    if (id == null) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: Listenable.merge([_shown, widget.board]),
      builder: (context, _) {
        final shown = _shown.value.clamp(0.0, 1.0);
        final isReduced = widget.board.isReduced;
        final row = widget.board.menuRect;
        return IgnorePointer(
          ignoring: !widget.board.isMenuOpen,
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.board.closeMenu,
                  child: ColoredBox(
                    color: scheme.scrim.withValues(alpha: 0.2 * shown),
                  ),
                ),
              ),
              Positioned.fromRect(
                rect: row,
                child: Transform.scale(
                  scale: isReduced
                      ? 1
                      : 1 + (habitLiftScale - 1) * _shown.value,
                  child: _copy(context, id, shown),
                ),
              ),
              _pill(context, row, shown),
            ],
          ),
        );
      },
    );
  }

  Widget _copy(BuildContext context, String id, double shown) {
    final board = widget.board;
    final habit = board.habit(id);
    final amount = habit.amountOn(board.day);
    return ExcludeSemantics(
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(NumerRadius.tile),
            boxShadow: NumerShadow.lift(
              Theme.of(context).colorScheme.shadow,
              shown,
            ),
          ),
          child: HabitRowView(
            habit: habit,
            amount: amount,
            share: habit.shareOf(amount),
            isDone: habit.isMet(amount),
            isDue: board.isDue(id),
            isFuture: isFutureDate(board.day),
          ),
        ),
      ),
    );
  }

  Widget _pill(BuildContext context, Rect row, double shown) {
    final screen = MediaQuery.sizeOf(context);
    final bottom = screen.height - NumerTabBar.topOf(context) - NumerSpace.md;
    final isBelow = row.bottom + _gap + _height <= bottom;
    return Positioned(
      left: row.left,
      top: isBelow ? row.bottom + _gap : row.top - _gap - _height,
      width: max(0, screen.width - 2 * row.left),
      height: _height,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: FadeTransition(
          opacity: AlwaysStoppedAnimation(shown),
          child: Transform.scale(
            scale: widget.board.isReduced ? 1 : 0.85 + 0.15 * _shown.value,
            alignment: isBelow ? Alignment.topLeft : Alignment.bottomLeft,
            child: _menu(context),
          ),
        ),
      ),
    );
  }

  Widget _menu(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final habit = widget.board.habit(_id!);
    final actions = widget.actions;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape):
            widget.board.closeMenu,
      },
      child: FocusScope(
        autofocus: true,
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: habit.name,
          onDismiss: widget.board.closeMenu,
          child: Container(
            constraints: const BoxConstraints(minWidth: _minWidth),
            height: _height,
            padding: const EdgeInsets.all(NumerSpace.xs),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(NumerRadius.full),
              boxShadow: NumerShadow.lift(scheme.shadow, 0.8),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _item(l10n.edit, scheme.onSurface, () => actions.edit(habit)),
                  _item(
                    l10n.habitArchive,
                    scheme.onSurface,
                    () => actions.archive(habit),
                  ),
                  _item(l10n.delete, scheme.error, () => actions.remove(habit)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(String label, Color color, VoidCallback action) =>
      NumerPressable(
        onTap: () => _choose(action),
        child: Container(
          height: 48,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: NumerSpace.lg),
          child: Text(
            label,
            maxLines: 1,
            style: context.text.itemStrong.copyWith(color: color),
          ),
        ),
      );
}
