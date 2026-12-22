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
    required this.onBack,
    required this.onFinish,
    required this.onNext,
  });

  final String title;
  final String body;
  final int step;
  final int count;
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
        MediaQuery.sizeOf(context).height >= 700 &&
        MediaQuery.textScalerOf(context).scale(1) <= 1.3;
    return DecoratedBox(
      decoration: BoxDecoration(gradient: _shade(scheme, showsBar)),
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.only(
          bottom: showsBar ? NumerTabBar.topOf(context) : NumerSpace.sm,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            NumerSpace.sm,
            _fade,
            NumerSpace.sm,
            0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: NumerSpace.sm,
            children: [
              _dots(context, color),
              _text(context, words, color),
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
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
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
        key: ValueKey(step),
        container: true,
        liveRegion: true,
        label: '${words.tourStep(step + 1, count)}. $title. $body',
        excludeSemantics: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NumerSpace.md),
          child: Column(
            spacing: NumerSpace.xs,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: context.text.pageTitle.copyWith(color: color),
              ),
              Text(
                body,
                textAlign: TextAlign.center,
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

const _fade = 40.0;

Color tourShade(ColorScheme scheme) => scheme.brightness == Brightness.dark
    ? scheme.surface
    : scheme.inverseSurface;

// the screen fills the phone but keeps what it shows above the words
class TourStageConstraints extends BoxConstraints {
  TourStageConstraints(super.size, this.covered) : super.tight();

  final double covered;

  @override
  bool operator ==(Object other) =>
      super == other &&
      other is TourStageConstraints &&
      other.covered == covered;

  @override
  int get hashCode => Object.hash(super.hashCode, covered);
}

enum TourLayoutPart { stage, liquid, guide }

class TourLayout extends MultiChildLayoutDelegate {
  TourLayout({required this.hasStage});

  final bool hasStage;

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
    positionChild(TourLayoutPart.guide, Offset(0, size.height - guide.height));
    if (hasStage) {
      layoutChild(
        TourLayoutPart.stage,
        TourStageConstraints(size, guide.height - NumerSpace.sm),
      );
    }
    layoutChild(TourLayoutPart.liquid, BoxConstraints.tight(size));
  }

  @override
  bool shouldRelayout(TourLayout oldDelegate) =>
      hasStage != oldDelegate.hasStage;
}
