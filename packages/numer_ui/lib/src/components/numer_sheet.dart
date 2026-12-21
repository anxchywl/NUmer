import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../feedback/numer_feedback.dart';
import '../tokens/numer_radius.dart';
import '../tokens/numer_space.dart';
import '../tokens/numer_text.dart';
import 'numer_focus_actions.dart';
import 'numer_focus_fold.dart';
import 'numer_sheet_focus_mode.dart';
import 'numer_sheet_question.dart';
import 'numer_sheet_scroll.dart';

const double _maxHeightFraction = 0.8;
const double _minHeightOverKeyboard = 280;

class NumerLocalSheets extends InheritedWidget {
  const NumerLocalSheets({super.key, required super.child});

  static bool contains(BuildContext context) =>
      context.getInheritedWidgetOfExactType<NumerLocalSheets>() != null;

  @override
  bool updateShouldNotify(NumerLocalSheets oldWidget) => false;
}

Future<T?> showNumerSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  Widget? primaryAction,
}) {
  return showNumerFormSheet<T>(
    context,
    builder: (_) => NumerSheetBody(
      title: title,
      builder: builder,
      primaryAction: primaryAction,
    ),
  );
}

// for a form whose State owns a focus mode, so its nodes live as long as its fields
Future<T?> showNumerFormSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showNumerCappedSheet<T>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(NumerRadius.xl)),
    ),
    builder: builder,
  );
}

// a modal sheet with its own layout, for a new sheet use showNumerSheet
Future<T?> showNumerCappedSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool useRootNavigator = false,
  bool useSafeArea = false,
  bool showDragHandle = false,
  bool scrolls = false,
  // the page colour, for tiles that lie on the sheet as on a page
  bool isPageColoured = false,
  Color? backgroundColor,
  ShapeBorder? shape,
}) {
  assert(!isPageColoured || (backgroundColor == null && !showDragHandle));
  NumerFeedback.play(NumerTouch.open);
  final sheet = showModalBottomSheet<T>(
    context: context,
    useRootNavigator: useRootNavigator && !NumerLocalSheets.contains(context),
    isScrollControlled: true,
    useSafeArea: useSafeArea,
    showDragHandle: showDragHandle,
    backgroundColor: isPageColoured ? Colors.transparent : backgroundColor,
    shape: shape,
    clipBehavior: isPageColoured ? Clip.antiAlias : null,
    builder: (context) {
      final sheet = _SheetCap(
        handleHeight: showDragHandle ? kMinInteractiveDimension : 0,
        scrolls: scrolls,
        child: Builder(builder: builder),
      );
      if (!isPageColoured) return sheet;
      // read here, a colour given to the route stays when the theme changes
      return Material(
        color: Theme.of(context).colorScheme.surface,
        child: sheet,
      );
    },
  );
  unawaited(sheet.whenComplete(NumerFeedback.playClose));
  return sheet;
}

class _SheetCap extends StatelessWidget {
  const _SheetCap({
    required this.handleHeight,
    required this.scrolls,
    required this.child,
  });

  final double handleHeight;

  // for content that is a plain column and would overflow under the cap
  final bool scrolls;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context).height;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    // on a short screen the keyboard would leave no room for the active field
    final height = math.max(
      screen * _maxHeightFraction,
      keyboard > 0 ? keyboard + _minHeightOverKeyboard : 0,
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: height - handleHeight),
      child: NumerSheetQuestionHost(
        hasHandle: handleHeight > 0,
        child: scrolls ? NumerSheetScroll(child: child) : child,
      ),
    );
  }
}

class NumerSheetBody extends StatelessWidget {
  const NumerSheetBody({
    super.key,
    required this.title,
    required this.builder,
    this.primaryAction,
    this.focusMode,
    this.doneLabel,
  });

  final String title;

  // build the fields here, it re-runs when focus or the keyboard changes
  final WidgetBuilder builder;
  final Widget? primaryAction;
  final NumerSheetFocusMode? focusMode;

  // null keeps the primary action while typing, for a form whose one field it submits
  final String? doneLabel;

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final focus = focusMode;
    focus?.setKeyboardVisible(keyboard > 0);

    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: NumerSheetScroll(
        child: SafeArea(
          top: false,
          child: focus == null
              ? _content(context)
              : ListenableBuilder(
                  listenable: focus,
                  builder: (context, _) => _content(context),
                ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _title(context),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: NumerSpace.lg),
          child: builder(context),
        ),
        ?_footer(),
      ],
    );
  }

  Widget _title(BuildContext context) {
    final heading = Padding(
      padding: const EdgeInsets.only(
        left: NumerSpace.lg,
        right: NumerSpace.lg,
        bottom: NumerSpace.lg,
      ),
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: context.text.sectionTitle,
      ),
    );
    final focus = focusMode;
    if (focus == null) return heading;
    return NumerFocusFold(hidden: focus.hidesChrome, child: heading);
  }

  Widget? _footer() {
    final focus = focusMode;
    final label = doneLabel;
    final action = primaryAction;
    if (focus == null || label == null) {
      if (action == null) return null;
      return Padding(
        padding: const EdgeInsets.all(NumerSpace.lg),
        child: action,
      );
    }
    final shows = action != null || focus.isTyping;
    // stays mounted so done arrives and leaves with the same animation as the folds
    return NumerFocusFold(
      hidden: false,
      child: Padding(
        padding: shows ? const EdgeInsets.all(NumerSpace.lg) : EdgeInsets.zero,
        child: NumerFocusActions(
          isTyping: focus.isTyping,
          doneLabel: label,
          onDone: focus.release,
          actions: action ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}
