import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/sheet_focus.dart';

const habitSheetSide = 18.0;
const _handle = 20.0;
const _arrow = 28.0;

// about where the last colour of the row is
const _unfoldFrom = Alignment(0.8, -0.2);

Future<T?> showHabitSheet<T>(BuildContext context, Widget sheet) =>
    showNumerCappedSheet<T>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isPageColoured: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(NumerRadius.tile),
        ),
      ),
      builder: (_) => sheet,
    );

// after a save, unless the sheet was already closed and a pop would take its page
void closeHabitSheet<T>(BuildContext context, [T? result]) {
  if (ModalRoute.of(context)?.isCurrent != true) return;
  Navigator.of(context).pop(result);
}

class HabitGrabber extends StatelessWidget {
  const HabitGrabber({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _handle,
    child: Center(
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.outlineVariant,
          borderRadius: BorderRadius.circular(NumerRadius.full),
        ),
      ),
    ),
  );
}

// one step of a form: a title in the middle, a body and what to do next
class HabitSheetFrame extends StatefulWidget {
  const HabitSheetFrame({
    super.key,
    required this.focus,
    required this.title,
    required this.body,
    required this.footer,
    this.step = 0,
    this.isForward = true,
    this.isUnfolding = false,
    this.isEdgeToEdge = false,
  });

  final NumerSheetFocusMode focus;
  final String title;
  final WidgetBuilder body;
  final Widget footer;

  // another step slides in from the side it lies on
  final int step;
  final bool isForward;

  // the inner step grows out of the outer one instead
  final bool isUnfolding;

  // the body holds rows that need the sides and pads the rest itself
  final bool isEdgeToEdge;

  @override
  State<HabitSheetFrame> createState() => _HabitSheetFrameState();
}

class _HabitSheetFrameState extends State<HabitSheetFrame> {
  final _scroll = ScrollController();

  @override
  void didUpdateWidget(HabitSheetFrame old) {
    super.didUpdateWidget(old);
    // another step starts at its top
    if (old.step != widget.step && _scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SheetFocusBuilder(
    focus: widget.focus,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const HabitGrabber(),
          Flexible(
            child: NumerSheetScroll(
              controller: _scroll,
              child: SafeArea(top: false, child: _content(context)),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _content(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (MediaQuery.disableAnimationsOf(context))
        _steps(context)
      else
        AnimatedSize(
          duration: NumerFocusFold.durationOf(context),
          curve: NumerMotion.enter,
          alignment: Alignment.topCenter,
          child: _steps(context),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(
          habitSheetSide,
          NumerSpace.sm,
          habitSheetSide,
          NumerSpace.lg,
        ),
        child: SheetDoneActions(focus: widget.focus, actions: widget.footer),
      ),
    ],
  );

  Widget _steps(BuildContext context) => AnimatedSwitcher(
    duration: NumerMotion.of(context, NumerMotion.slow),
    switchInCurve: NumerMotion.enter,
    switchOutCurve: NumerMotion.enter.flipped,
    layoutBuilder: (current, previous) => ClipRect(
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          for (final child in previous)
            Positioned(top: 0, left: 0, right: 0, child: child),
          ?current,
        ],
      ),
    ),
    transitionBuilder: _transition,
    child: Column(
      key: ValueKey(widget.step),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.focus.hidesChrome) _title(context),
        Padding(
          // keeps the fields when the title folds away
          key: const ValueKey('body'),
          padding: EdgeInsets.symmetric(
            horizontal: widget.isEdgeToEdge ? 0 : habitSheetSide,
            vertical: NumerSpace.sm,
          ),
          child: widget.body(context),
        ),
      ],
    ),
  );

  Widget _transition(Widget child, Animation<double> animation) {
    final isEntering = child.key == ValueKey(widget.step);
    final isInner = isEntering == widget.isForward;
    if (widget.isUnfolding) {
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween(begin: isInner ? 0.6 : 1.0, end: 1.0).animate(animation),
          alignment: _unfoldFrom,
          child: child,
        ),
      );
    }
    return SlideTransition(
      position: Tween(
        begin: Offset(isInner ? 1 : -1, 0),
        end: Offset.zero,
      ).animate(animation),
      child: FadeTransition(opacity: animation, child: child),
    );
  }

  Widget _title(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      habitSheetSide,
      NumerSpace.sm,
      habitSheetSide,
      NumerSpace.md,
    ),
    child: Semantics(
      header: true,
      child: Text(
        widget.title,
        textAlign: TextAlign.center,
        style: context.text.figureSmall,
      ),
    ),
  );
}

class HabitSides extends StatelessWidget {
  const HabitSides({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: habitSheetSide),
    child: child,
  );
}

// brings the drawn icon, not its touch target, in line with the edge
class HabitEdgeIcon extends StatelessWidget {
  const HabitEdgeIcon({
    super.key,
    required this.isEnd,
    required this.inset,
    required this.child,
  });

  final bool isEnd;
  final double inset;
  final Widget child;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: Offset(isEnd ? inset : -inset, 0),
    child: child,
  );
}

class HabitSheetFooter extends StatelessWidget {
  const HabitSheetFooter({
    super.key,
    required this.back,
    required this.onBack,
    required this.next,
    required this.onNext,
    this.isBackArrow = false,
    this.isNextArrow = false,
    this.isWide = false,
    this.isLoading = false,
    this.onDelete,
  });

  final String back;
  final VoidCallback onBack;
  final String next;
  final VoidCallback? onNext;

  // between the steps, the words are left for what closes or saves
  final bool isBackArrow;
  final bool isNextArrow;

  // the last action of a form fills the row
  final bool isWide;
  final bool isLoading;

  // a bin after the last action, none without it
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final forward = isNextArrow
        ? _arrowButton(context, Icons.arrow_forward_rounded, next, onNext)
        : FilledButton(
            onPressed: isLoading ? () {} : onNext,
            child: NumerButtonChild(
              label: next,
              loading: isLoading,
              loadingHint: AppLocalizations.of(context)!.loadingHint,
            ),
          );
    return Row(
      children: [
        if (isBackArrow)
          _arrowButton(
            context,
            Icons.arrow_back_rounded,
            back,
            isLoading ? null : onBack,
          )
        else
          TextButton(onPressed: isLoading ? null : onBack, child: Text(back)),
        const SizedBox(width: NumerSpace.md),
        if (isWide)
          Expanded(child: forward)
        else
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: forward,
            ),
          ),
        if (onDelete != null) ...[
          const SizedBox(width: NumerSpace.sm),
          _bin(context),
        ],
      ],
    );
  }

  Widget _bin(BuildContext context) => HabitEdgeIcon(
    isEnd: true,
    inset: (48 - _arrow) / 2,
    child: NumerIconAction(
      tooltip: AppLocalizations.of(context)!.delete,
      onPressed: isLoading ? null : onDelete,
      icon: Icon(
        Icons.delete_outline_rounded,
        size: _arrow,
        color: Theme.of(
          context,
        ).colorScheme.error.withValues(alpha: isLoading ? 0.38 : 1),
      ),
    ),
  );

  Widget _arrowButton(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback? onTap,
  ) => HabitEdgeIcon(
    isEnd: icon == Icons.arrow_forward_rounded,
    inset: (48 - _arrow) / 2,
    child: NumerIconAction(
      tooltip: label,
      onPressed: onTap,
      icon: Icon(
        icon,
        size: _arrow,
        color: Theme.of(
          context,
        ).colorScheme.primary.withValues(alpha: onTap == null ? 0.38 : 1),
      ),
    ),
  );
}
