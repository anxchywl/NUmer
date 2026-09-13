import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/widgets/pop_in.dart';

// how long a finished join shows its check before the sheet leaves
const joinedHold = Duration(milliseconds: 650);

const _step = Duration(milliseconds: 70);

// a join that ended before the tab was ever opened
class LatestJoin {
  static final instance = LatestJoin();

  bool _isWaiting = false;

  void add() => _isWaiting = true;

  bool take() {
    final isWaiting = _isWaiting;
    _isWaiting = false;
    return isWaiting;
  }
}

// a group you have just come to is built up piece by piece
class GroupArrival extends InheritedWidget {
  const GroupArrival({super.key, required this.isNew, required super.child});

  final bool isNew;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GroupArrival>()?.isNew ??
      false;

  @override
  bool updateShouldNotify(GroupArrival oldWidget) => isNew != oldWidget.isNew;
}

// one piece of it, the sheet you joined from has to leave first
class ArrivalPiece extends StatefulWidget {
  const ArrivalPiece({super.key, required this.order, required this.child});

  final int order;
  final Widget child;

  @override
  State<ArrivalPiece> createState() => _ArrivalPieceState();
}

class _ArrivalPieceState extends State<ArrivalPiece> {
  // kept, so the piece never changes its place in the tree
  bool? _isNew;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isNew ??= GroupArrival.of(context);
  }

  @override
  Widget build(BuildContext context) => _isNew!
      ? PopIn(
          delay: _step * widget.order,
          isReady: ModalRoute.of(context)?.isCurrent ?? true,
          child: widget.child,
        )
      : widget.child;
}

// the page before fades away over the next one, whose header is already there
class GroupsPageSwitch extends StatelessWidget {
  const GroupsPageSwitch({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: NumerMotion.of(context, NumerMotion.slow),
    layoutBuilder: (current, previous) => Stack(
      fit: StackFit.expand,
      children: [
        ?current,
        for (final old in previous)
          IgnorePointer(
            key: old.key,
            child: ExcludeSemantics(child: old),
          ),
      ],
    ),
    transitionBuilder: (child, animation) => FadeTransition(
      opacity: animation.drive(
        Animatable.fromCallback(
          (shown) => animation.status == AnimationStatus.reverse ? shown : 1,
        ),
      ),
      child: child,
    ),
    child: child,
  );
}
