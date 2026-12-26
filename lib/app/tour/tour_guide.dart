import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';

class TourGuide extends StatelessWidget {
  const TourGuide({
    super.key,
    required this.title,
    required this.body,
    required this.step,
    required this.count,
    required this.isAbove,
    required this.isSpeaking,
    required this.onBack,
    required this.onFinish,
    required this.onNext,
  });

  final String title;
  final String body;
  final int step;
  final int count;

  // the words stand at the upper end while they would hide what is shown
  final bool isAbove;
  final bool isSpeaking;
  final VoidCallback? onBack;
  final VoidCallback onFinish;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    final color = dark ? scheme.onSurface : scheme.onInverseSurface;
    // a small phone has no height to spare for the tab bar below the words
    final showsBar =
        !isAbove &&
        MediaQuery.sizeOf(context).height >= 700 &&
        MediaQuery.textScalerOf(context).scale(1) <= 1.3;
    return DecoratedBox(
      decoration: BoxDecoration(gradient: _shade(scheme, showsBar)),
      child: SafeArea(
        top: isAbove,
        bottom: !isAbove,
        minimum: EdgeInsets.only(
          top: isAbove ? NumerSpace.sm : 0,
          bottom: isAbove
              ? 0
              : showsBar
              ? NumerTabBar.topOf(context)
              : NumerSpace.sm,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            NumerSpace.sm,
            isAbove ? 0 : tourFade,
            NumerSpace.sm,
            isAbove ? tourFade : 0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: NumerSpace.sm,
            children: [
              _dots(context, color),
              AnimatedOpacity(
                opacity: isSpeaking ? 1 : 0,
                duration: NumerMotion.of(context, NumerMotion.slow),
                curve: Curves.easeInOut,
                child: _text(context, words, color),
              ),
              _controls(words, color),
            ],
          ),
        ),
      ),
    );
  }

  // the screen sinks into the dark, so the words need no panel
  Gradient _shade(ColorScheme scheme, bool showsBar) {
    final shade = tourShade(scheme);
    return LinearGradient(
      begin: isAbove ? Alignment.bottomCenter : Alignment.topCenter,
      end: isAbove ? Alignment.topCenter : Alignment.bottomCenter,
      stops: const [0, 0.18, 0.66, 0.78, 1],
      colors: [
        shade.withValues(alpha: 0),
        shade.withValues(alpha: 0.98),
        shade.withValues(alpha: 0.98),
        shade.withValues(alpha: showsBar ? 0.78 : 0.98),
        shade.withValues(alpha: showsBar ? 0.78 : 0.98),
      ],
    );
  }

  Widget _dots(BuildContext context, Color color) => ExcludeSemantics(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 6,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: NumerMotion.of(context, NumerMotion.slow),
            curve: NumerMotion.enter,
            width: i == step ? 18 : 6,
            height: 6,
            decoration: ShapeDecoration(
              color: color.withValues(alpha: i == step ? 1 : 0.35),
              shape: const StadiumBorder(),
            ),
          ),
      ],
    ),
  );

  Widget _text(BuildContext context, AppLocalizations words, Color color) =>
      Semantics(
        key: ValueKey((step, isAbove)),
        container: true,
        liveRegion: true,
        label: '${words.tourStep(step + 1, count)}. $title. $body',
        excludeSemantics: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NumerSpace.md),
          child: Column(
            spacing: NumerSpace.xs,
            children: [
              _TourLine(
                title,
                style: context.text.pageTitle.copyWith(color: color),
              ),
              _TourLine(
                body,
                style: context.text.body.copyWith(
                  color: color.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _controls(AppLocalizations words, Color color) => Row(
    children: [
      IconButton(
        key: const ValueKey('tour-back'),
        color: color,
        disabledColor: color.withValues(alpha: 0),
        onPressed: onBack,
        tooltip: words.tourPrevious,
        icon: const Icon(Icons.arrow_back_rounded),
      ),
      Expanded(
        child: Center(
          child: TextButton(
            key: const ValueKey('tour-finish'),
            style: TextButton.styleFrom(
              foregroundColor: color.withValues(alpha: 0.7),
            ),
            onPressed: onFinish,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(words.tourFinish),
            ),
          ),
        ),
      ),
      IconButton(
        key: const ValueKey('tour-next'),
        color: color,
        onPressed: onNext,
        tooltip: words.tourNext,
        icon: const Icon(Icons.arrow_forward_rounded),
      ),
    ],
  );
}

// the old words are gone before the new ones come
class _TourLine extends StatelessWidget {
  const _TourLine(this.words, {required this.style});

  final String words;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: NumerMotion.of(context, NumerMotion.slow * 2),
    switchInCurve: const Interval(0.5, 1, curve: Curves.easeOut),
    switchOutCurve: const Interval(0.5, 1, curve: Curves.easeIn),
    child: SizedBox(
      key: ValueKey(words),
      width: double.infinity,
      child: Text(words, textAlign: TextAlign.center, style: style),
    ),
  );
}

const tourFade = 40.0;

Color tourShade(ColorScheme scheme) => scheme.brightness == Brightness.dark
    ? scheme.surface
    : scheme.inverseSurface;

// keeps the side it has while that hides nothing, else takes the freer one
bool wordsStandAbove(
  Rect? target,
  Size screen,
  double height, {
  required bool isAbove,
}) {
  if (target == null) return isAbove;
  final solid = height - tourFade / 2;
  final above = math.max(0.0, solid - target.top);
  final below = math.max(0.0, target.bottom - (screen.height - solid));
  if ((isAbove ? above : below) == 0) return isAbove;
  return above < below;
}

enum TourLayoutPart { stage, liquid, guide }

class TourLayout extends MultiChildLayoutDelegate {
  TourLayout({required this.hasStage, required this.isAbove});

  final bool hasStage;
  final bool isAbove;

  @override
  void performLayout(Size size) {
    final guide = layoutChild(
      TourLayoutPart.guide,
      BoxConstraints(
        minWidth: size.width,
        maxWidth: size.width,
        maxHeight: size.height,
      ),
    );
    positionChild(
      TourLayoutPart.guide,
      Offset(0, isAbove ? 0 : size.height - guide.height),
    );
    if (hasStage) {
      layoutChild(TourLayoutPart.stage, BoxConstraints.tight(size));
    }
    layoutChild(TourLayoutPart.liquid, BoxConstraints.tight(size));
  }

  @override
  bool shouldRelayout(TourLayout oldDelegate) =>
      hasStage != oldDelegate.hasStage || isAbove != oldDelegate.isAbove;
}
