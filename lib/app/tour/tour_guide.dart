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
    final color = scheme.brightness == Brightness.dark
        ? scheme.onSurface
        : scheme.onInverseSurface;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(
        NumerSpace.lg,
        NumerSpace.md,
        NumerSpace.lg,
        NumerSpace.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: NumerSpace.xs,
              children: [
                for (var i = 0; i < count; i++)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: i == step ? 1 : 0.38),
                      shape: BoxShape.circle,
                    ),
                    child: const SizedBox.square(dimension: NumerSpace.xs),
                  ),
              ],
            ),
          ),
          const SizedBox(height: NumerSpace.sm),
          Semantics(
            key: ValueKey(step),
            container: true,
            liveRegion: true,
            label: '${words.tourStep(step + 1, count)}. $title. $body',
            excludeSemantics: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: NumerSpace.xs,
              children: [
                Text(title, style: context.text.heading.copyWith(color: color)),
                Text(
                  body,
                  style: context.text.body.copyWith(
                    color: color.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                key: const ValueKey('tour-back'),
                color: color,
                disabledColor: color.withValues(alpha: 0.4),
                onPressed: onBack,
                tooltip: words.tourPrevious,
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              Expanded(
                child: Center(
                  child: TextButton(
                    key: const ValueKey('tour-finish'),
                    style: TextButton.styleFrom(foregroundColor: color),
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
          ),
        ],
      ),
    );
  }
}

enum TourLayoutPart { stage, liquid, guide }

class TourLayout extends MultiChildLayoutDelegate {
  TourLayout({required this.hasGuide, required this.hasStage});

  final bool hasGuide;
  final bool hasStage;

  @override
  void performLayout(Size size) {
    var stageHeight = size.height;
    if (hasGuide) {
      final guide = layoutChild(
        TourLayoutPart.guide,
        BoxConstraints(
          minWidth: size.width,
          maxWidth: size.width,
          maxHeight: size.height,
        ),
      );
      stageHeight -= guide.height;
      positionChild(TourLayoutPart.guide, Offset(0, stageHeight));
    }
    if (hasStage) {
      layoutChild(
        TourLayoutPart.stage,
        BoxConstraints.tight(Size(size.width, stageHeight)),
      );
    }
    layoutChild(TourLayoutPart.liquid, BoxConstraints.tight(size));
  }

  @override
  bool shouldRelayout(TourLayout oldDelegate) =>
      hasGuide != oldDelegate.hasGuide || hasStage != oldDelegate.hasStage;
}
