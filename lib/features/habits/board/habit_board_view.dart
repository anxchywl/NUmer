import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'habit_board_actions.dart';
import 'habit_board_controller.dart';
import 'habit_board_row.dart';
import 'habit_row_drag.dart';

// every row in one stack, so a row can pass over the others
class HabitBoardView extends StatelessWidget {
  const HabitBoardView({
    super.key,
    required this.board,
    required this.drag,
    required this.actions,
  });

  final HabitBoardController board;
  final HabitRowDrag drag;
  final HabitBoardActions actions;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: board,
    builder: (context, _) => board.isReduced
        ? _rows(context)
        : AnimatedSize(
            duration: NumerMotion.slow,
            curve: NumerMotion.enter,
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            child: _rows(context),
          ),
  );

  Widget _rows(BuildContext context) => SizedBox(
    height: board.height,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        _nothingDue(context),
        _archivedLabel(context),
        for (final id in board.painted)
          HabitBoardRow(
            key: ValueKey(id),
            board: board,
            drag: drag,
            id: id,
            actions: actions,
          ),
      ],
    ),
  );

  Widget _nothingDue(BuildContext context) {
    final isShown =
        board.isLoaded && board.live.isNotEmpty && board.visible.isEmpty;
    return Positioned(
      top: 0,
      left: habitBoardSide,
      right: habitBoardSide,
      child: AnimatedOpacity(
        duration: NumerMotion.of(context, NumerMotion.base),
        opacity: isShown ? 1 : 0,
        child: isShown
            // without a row to hold, the list is still edited from here
            ? GestureDetector(
                behavior: HitTestBehavior.opaque,
                onLongPress: board.enterEdit,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  child: Text(
                    AppLocalizations.of(context)!.habitNothingDue,
                    textAlign: TextAlign.center,
                    style: context.text.item.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }

  Widget _archivedLabel(BuildContext context) => Positioned(
    top: board.archiveTop - (board.archiveTop > 0 ? 12 : 6),
    left: habitBoardSide + NumerSpace.xs,
    child: AnimatedOpacity(
      duration: NumerMotion.of(context, NumerMotion.base),
      opacity: board.showsArchived ? 1 : 0,
      child: board.showsArchived
          ? Semantics(
              header: true,
              child: Text(
                AppLocalizations.of(context)!.habitArchivedLabel,
                style: context.text.labelStrong.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            )
          : const SizedBox.shrink(),
    ),
  );
}
