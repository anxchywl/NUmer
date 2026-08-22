import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'rolling_time.dart';
import 'spot_layout.dart';

const _ownRow = 0.4;

extension on BuildContext {
  NumerColors get medals => Theme.of(this).extension<NumerColors>()!;
}

Color medalOf(BuildContext context, int place) => switch (place) {
  1 => context.medals.gold,
  2 => context.medals.silver,
  _ => context.medals.bronze,
};

// your own row is tinted, over the page and not over its circle
Color _rowColor(ColorScheme scheme, {required bool isYou}) => isYou
    ? Color.alphaBlend(
        scheme.primaryContainer.withValues(alpha: _ownRow),
        scheme.surface,
      )
    : scheme.surfaceContainerLow;

class PlaceRow extends StatelessWidget {
  const PlaceRow({
    super.key,
    required this.place,
    required this.name,
    required this.seconds,
    required this.isYou,
    required this.isStacked,
  });

  final int place;
  final String name;
  final int seconds;
  final bool isYou;
  final bool isStacked;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final quiet = context.text.item.copyWith(fontWeight: FontWeight.w400);
    final title = Text(
      name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.text.itemStrong,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _rowColor(scheme, isYou: isYou),
        borderRadius: BorderRadius.circular(NumerRadius.tile),
      ),
      child: Row(
        children: [
          const SizedBox(width: NumerSpace.lg),
          SizedBox(
            width: 26,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                '$place',
                style: context.text.itemStrong.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          const SizedBox(width: rowAvatarX - 42 + 36),
          Expanded(
            child: isStacked
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      title,
                      RollingTime(seconds: seconds, style: context.text.label),
                    ],
                  )
                : title,
          ),
          if (!isStacked) ...[
            const SizedBox(width: NumerSpace.sm),
            RollingTime(seconds: seconds, style: quiet),
          ],
          // the finger of the others stands here
          SizedBox(width: isYou ? NumerSpace.lg : 52),
        ],
      ),
    );
  }
}

class PlaceCaption extends StatelessWidget {
  const PlaceCaption({super.key, required this.name, required this.seconds});

  final String name;
  final int seconds;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        name,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: context.text.itemStrong,
      ),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: RollingTime(
          seconds: seconds,
          style: context.text.labelStrong.copyWith(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    ],
  );
}

class MedalRing extends StatelessWidget {
  const MedalRing({super.key, required this.place});

  final int place;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: medalOf(context, place),
    ),
  );
}

class PodiumGap extends StatelessWidget {
  const PodiumGap({super.key});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Theme.of(context).colorScheme.surface,
    ),
  );
}

class PlaceBadge extends StatelessWidget {
  const PlaceBadge({super.key, required this.place});

  static const double width = 26;

  final int place;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: 20,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: medalOf(context, place),
      borderRadius: BorderRadius.circular(NumerRadius.full),
    ),
    child: Text(
      '$place',
      textScaler: TextScaler.noScaling,
      style: context.text.labelStrong.copyWith(
        fontWeight: FontWeight.w700,
        color: context.medals.onMedal,
      ),
    ),
  );
}

class StudyingDot extends StatelessWidget {
  const StudyingDot({super.key, required this.isYou});

  // with the outline that cuts it out of the picture
  static const double size = 20;

  final bool isYou;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: context.medals.live,
      border: Border.all(
        width: 3,
        color: _rowColor(Theme.of(context).colorScheme, isYou: isYou),
      ),
    ),
  );
}

class FingerDisc extends StatelessWidget {
  const FingerDisc({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: scheme.surfaceContainerHigh,
        border: Border.all(width: 3, color: scheme.surface),
      ),
    );
  }
}
