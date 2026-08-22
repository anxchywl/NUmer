import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/numer_theme.dart';
import '../tokens/numer_motion.dart';
import '../tokens/numer_radius.dart';
import '../tokens/numer_space.dart';
import '../tokens/numer_text.dart';
import 'numer_sheet_morph.dart';
import 'numer_sheet_scroll.dart';

const double _handleHeight = 20;
const Curve _leaving = Interval(0, 0.5);
const Curve _entering = Interval(0.3, 1);

class NumerQuestion extends StatelessWidget {
  const NumerQuestion({
    super.key,
    required this.title,
    required this.body,
    required this.confirmLabel,
    required this.isDestructive,
    required this.onAnswer,
  });

  final String title;
  final String? body;
  final String confirmLabel;
  final bool isDestructive;
  final ValueChanged<bool> onAnswer;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final body = this.body;
    return NumerSheetScroll(
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            NumerSpace.lg,
            0,
            NumerSpace.lg,
            NumerSpace.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                namesRoute: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: context.text.sectionTitle,
                ),
              ),
              if (body != null) ...[
                const SizedBox(height: NumerSpace.sm),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: context.text.body,
                ),
              ],
              const SizedBox(height: NumerSpace.xl),
              FilledButton(
                style: isDestructive ? NumerTheme.destructive(scheme) : null,
                onPressed: () => onAnswer(true),
                child: Text(confirmLabel),
              ),
              const SizedBox(height: NumerSpace.sm),
              TextButton(
                onPressed: () => onAnswer(false),
                child: Text(
                  MaterialLocalizations.of(context).cancelButtonLabel,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// a sheet that can turn into a question and back, what it held stays as it was
class NumerSheetQuestionHost extends StatefulWidget {
  const NumerSheetQuestionHost({
    super.key,
    required this.hasHandle,
    required this.child,
  });

  // the sheet draws its handle above this
  final bool hasHandle;
  final Widget child;

  // null outside a sheet or while something lies over it
  static NumerSheetQuestionHostState? of(BuildContext context) =>
      (ModalRoute.of(context)?.isCurrent ?? false)
      ? context.findAncestorStateOfType<NumerSheetQuestionHostState>()
      : null;

  // back answers the question then, a step below it stays
  static bool isAskingOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Asking>()?.isAsking ?? false;

  @override
  State<NumerSheetQuestionHost> createState() => NumerSheetQuestionHostState();
}

class NumerSheetQuestionHostState extends State<NumerSheetQuestionHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn;
  Widget? _question;
  Completer<bool>? _waiting;
  bool _isAsking = false;
  bool _closesSheet = false;

  // the barrier asks to close the same way the back button does
  bool _isTapOutside = false;

  @override
  void initState() {
    super.initState();
    _turn = AnimationController(vsync: this, duration: NumerMotion.slow);
  }

  @override
  void dispose() {
    _waiting?.complete(false);
    _turn.dispose();
    super.dispose();
  }

  Future<bool> ask({
    required String title,
    required String? body,
    required String confirmLabel,
    required bool isDestructive,
    required bool closesSheet,
  }) {
    if (_isAsking) return Future.value(false);
    final waiting = _waiting = Completer<bool>();
    setState(() {
      _isAsking = true;
      _closesSheet = closesSheet;
      _question = NumerQuestion(
        title: title,
        body: body,
        confirmLabel: confirmLabel,
        isDestructive: isDestructive,
        onAnswer: _answer,
      );
    });
    unawaited(_play(isForward: true));
    return waiting.future;
  }

  void _answer(bool isYes) {
    final waiting = _waiting;
    // a second tap on the same yes
    if (waiting == null && isYes) return;
    _waiting = null;
    // a sheet that closes after a yes does not show its form once more
    if (!isYes || !_closesSheet) {
      setState(() => _isAsking = false);
      unawaited(_play(isForward: false));
    }
    waiting?.complete(isYes);
  }

  Future<void> _play({required bool isForward}) async {
    if (MediaQuery.disableAnimationsOf(context)) {
      _turn.value = isForward ? 1 : 0;
    } else {
      await (isForward ? _turn.forward() : _turn.reverse()).orCancel
          .onError<TickerCanceled>((_, _) {});
    }
    if (mounted && !_isAsking) setState(() => _question = null);
  }

  void _onPop(bool didPop) {
    if (didPop || !_isAsking) return;
    _isTapOutside ? Navigator.of(context).pop() : _answer(false);
  }

  @override
  Widget build(BuildContext context) => TapRegion(
    onTapOutside: (_) =>
        _isTapOutside = ModalRoute.isCurrentOf(context) ?? false,
    onTapInside: (_) => _isTapOutside = false,
    child: PopScope(
      canPop: !_isAsking,
      onPopInvokedWithResult: (didPop, _) => _onPop(didPop),
      child: NumerSheetMorph(
        turn: _turn,
        content: _content(),
        question: _question == null ? null : _above(_question!),
      ),
    ),
  );

  Widget _content() => IgnorePointer(
    ignoring: _isAsking,
    child: ExcludeSemantics(
      excluding: _isAsking,
      child: ExcludeFocus(
        excluding: _isAsking,
        child: FadeTransition(
          opacity: _turn.drive(
            Tween<double>(begin: 1, end: 0).chain(CurveTween(curve: _leaving)),
          ),
          child: _Asking(isAsking: _isAsking, child: widget.child),
        ),
      ),
    ),
  );

  Widget _above(Widget question) => IgnorePointer(
    ignoring: !_isAsking,
    child: Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      child: Padding(
        // the keyboard of the form may still be on its way out
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // lies on the handle of the content and does not fade with it
            if (!widget.hasHandle) ...[
              const _Handle(),
              const SizedBox(height: NumerSpace.sm),
            ],
            Flexible(
              child: FadeTransition(
                opacity: _turn.drive(CurveTween(curve: _entering)),
                child: question,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Asking extends InheritedWidget {
  const _Asking({required this.isAsking, required super.child});

  final bool isAsking;

  @override
  bool updateShouldNotify(_Asking old) => old.isAsking != isAsking;
}

class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _handleHeight,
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
