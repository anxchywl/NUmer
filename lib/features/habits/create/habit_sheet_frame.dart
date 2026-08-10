import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/sheet_focus.dart';

const habitSheetSide = 18.0;
const _handle = 20.0;

Future<T?> showHabitSheet<T>(BuildContext context, Widget sheet) =>
    showNumerCappedSheet<T>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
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

class HabitSheetDone extends StatelessWidget {
  const HabitSheetDone({super.key});

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: NumerPressable(
      onTap: () => Navigator.of(context).maybePop(),
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: habitSheetSide),
        child: Align(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            AppLocalizations.of(context)!.done,
            style: context.text.itemStrong.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ),
    ),
  );
}

// a scrolling body between lines that show only when it goes on behind them
class HabitSheetScroll extends StatefulWidget {
  const HabitSheetScroll({super.key, required this.child});

  final Widget child;

  @override
  State<HabitSheetScroll> createState() => _HabitSheetScrollState();
}

class _HabitSheetScrollState extends State<HabitSheetScroll> {
  bool _hasAbove = false;
  bool _hasBelow = false;

  bool _follow(ScrollMetrics metrics) {
    if (metrics.axis != Axis.vertical) return false;
    final above = metrics.extentBefore > 0.5;
    final below = metrics.extentAfter > 0.5;
    if (above == _hasAbove && below == _hasBelow) return false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _hasAbove = above;
        _hasBelow = below;
      });
    });
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final line = Theme.of(context).colorScheme.outlineVariant;
    BorderSide side(bool isShown) =>
        isShown ? BorderSide(color: line) : BorderSide.none;
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (event) => _follow(event.metrics),
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (event) => _follow(event.metrics),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: Border(top: side(_hasAbove), bottom: side(_hasBelow)),
          ),
          child: SingleChildScrollView(primary: false, child: widget.child),
        ),
      ),
    );
  }
}

// one step of a form: a title in the middle, a body and what to do next
class HabitSheetFrame extends StatelessWidget {
  const HabitSheetFrame({
    super.key,
    required this.focus,
    required this.title,
    required this.body,
    required this.footer,
    this.step = 0,
    this.isForward = true,
  });

  final NumerSheetFocusMode focus;
  final String title;
  final WidgetBuilder body;
  final Widget footer;

  // another step slides in from the side it lies on
  final int step;
  final bool isForward;

  @override
  Widget build(BuildContext context) => SheetFocusBuilder(
    focus: focus,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const HabitGrabber(),
            Flexible(
              child: MediaQuery.disableAnimationsOf(context)
                  ? _steps(context)
                  : AnimatedSize(
                      duration: NumerFocusFold.durationOf(context),
                      curve: NumerMotion.enter,
                      alignment: Alignment.topCenter,
                      child: _steps(context),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                habitSheetSide,
                NumerSpace.sm,
                habitSheetSide,
                NumerSpace.lg,
              ),
              child: SheetDoneActions(focus: focus, actions: footer),
            ),
          ],
        ),
      ),
    ),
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
            Positioned(top: 0, left: 0, right: 0, bottom: 0, child: child),
          ?current,
        ],
      ),
    ),
    transitionBuilder: (child, animation) {
      final isEntering = child.key == ValueKey(step);
      final from = isEntering == isForward ? 1.0 : -1.0;
      return SlideTransition(
        position: Tween(
          begin: Offset(from, 0),
          end: Offset.zero,
        ).animate(animation),
        child: FadeTransition(opacity: animation, child: child),
      );
    },
    child: Column(
      key: ValueKey(step),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!focus.hidesChrome)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              habitSheetSide,
              NumerSpace.sm,
              habitSheetSide,
              NumerSpace.md,
            ),
            child: Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: context.text.figureSmall,
              ),
            ),
          ),
        Flexible(
          child: HabitSheetScroll(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: habitSheetSide,
                vertical: NumerSpace.sm,
              ),
              child: body(context),
            ),
          ),
        ),
      ],
    ),
  );
}

class HabitSheetFooter extends StatelessWidget {
  const HabitSheetFooter({
    super.key,
    required this.back,
    required this.onBack,
    required this.next,
    required this.onNext,
    this.isWide = false,
    this.isLoading = false,
  });

  final String back;
  final VoidCallback onBack;
  final String next;
  final VoidCallback? onNext;

  // the last action of a form fills the row
  final bool isWide;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final button = FilledButton(
      onPressed: isLoading ? () {} : onNext,
      child: NumerButtonChild(
        label: next,
        loading: isLoading,
        loadingHint: AppLocalizations.of(context)!.loadingHint,
      ),
    );
    return Row(
      children: [
        TextButton(onPressed: isLoading ? null : onBack, child: Text(back)),
        const SizedBox(width: NumerSpace.md),
        if (isWide)
          Expanded(child: button)
        else
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: button,
            ),
          ),
      ],
    );
  }
}
