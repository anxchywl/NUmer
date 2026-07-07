import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/upcoming/upcoming_item.dart';
import 'package:numer_app/shared/widgets/figure_text.dart';
import 'package:numer_app/shared/widgets/spring_in.dart';

import '../home_face_frame.dart';
import '../parts/face_ring.dart';
import 'upcoming_texts.dart';

// the last hour before the start, it fills up as the time runs out
class UpcomingCountdown extends StatelessWidget {
  const UpcomingCountdown({
    super.key,
    required this.minutes,
    required this.size,
    this.child,
  });

  final int minutes;
  final double size;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return SpringIn(
      value: 1 - minutes / 60,
      builder: (context, value) => FaceRing(
        size: size,
        stroke: 10,
        track: primary.withValues(alpha: 0.15),
        arcs: [if (value > 0.001) RingArc(0, value.clamp(0, 1), primary)],
        child: child,
      ),
    );
  }
}

// the next item, the small tile and the left of the medium one
class UpcomingHero extends StatelessWidget {
  const UpcomingHero({super.key, required this.item, required this.texts});

  final UpcomingItem item;
  final UpcomingTexts texts;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final minutes = texts.data.minutesLeft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (minutes != null)
          UpcomingCountdown(
            minutes: minutes,
            size: 74,
            child: _minutes(context, minutes),
          )
        else ...[
          Text(
            texts.day(item),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.label,
          ),
          const SizedBox(height: NumerSpace.xs),
          Text(texts.time(item), maxLines: 1, style: text.figure),
        ],
        const Spacer(),
        UpcomingName(item: item, texts: texts, lines: _lines(context, minutes)),
      ],
    );
  }

  // the ring leaves no room for a second line of larger text
  int _lines(BuildContext context, int? minutes) =>
      minutes != null && MediaQuery.textScalerOf(context).scale(58) > 62
      ? 1
      : 2;

  Widget _minutes(BuildContext context, int minutes) {
    final text = context.text;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final parts = durationParts(texts.l10n, minutes * 60);
    return SizedBox.square(
      dimension: 48,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          children: [
            Text(parts.first.text, style: text.figure.copyWith(height: 1)),
            Text(
              parts.last.text,
              style: text.labelStrong.copyWith(color: muted, height: 1.1),
            ),
          ],
        ),
      ),
    );
  }
}

class UpcomingName extends StatelessWidget {
  const UpcomingName({
    super.key,
    required this.item,
    required this.texts,
    this.lines = 1,
  });

  final UpcomingItem item;
  final UpcomingTexts texts;
  final int lines;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        item.title,
        maxLines: lines,
        overflow: TextOverflow.ellipsis,
        style: context.text.item,
      ),
      Text(
        texts.kind(item),
        maxLines: 1,
        style: context.text.label.copyWith(fontWeight: FontWeight.w400),
      ),
    ],
  );
}

// one of the later items, a tap opens its module when there is one
class UpcomingRow extends StatelessWidget {
  const UpcomingRow({
    super.key,
    required this.item,
    required this.texts,
    required this.gap,
    required this.onOpen,
    this.lines = 1,
  });

  final UpcomingItem item;
  final UpcomingTexts texts;

  // between the time and the title
  final double gap;
  final ValueChanged<UpcomingItem>? onOpen;
  final int lines;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 48,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(texts.time(item), style: context.text.item),
          ),
        ),
        SizedBox(width: gap),
        Expanded(
          child: UpcomingName(item: item, texts: texts, lines: lines),
        ),
      ],
    );
    final label = texts.semantics(item);
    final open = onOpen;
    if (open != null && texts.data.canOpen(item)) {
      return NumerPressable(
        onTap: () => open(item),
        semanticLabel: label,
        child: row,
      );
    }
    return Semantics(
      container: true,
      label: label,
      child: HomeFaceBounce(child: row),
    );
  }
}

class UpcomingMore extends StatelessWidget {
  const UpcomingMore({super.key, required this.count, required this.texts});

  final int count;
  final UpcomingTexts texts;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final label = texts.l10n.homeUpcomingMore(count);
    return Semantics(
      label: label,
      child: HomeFaceBounce(
        child: Text(
          label,
          maxLines: 1,
          style: context.text.labelStrong.copyWith(color: muted),
        ),
      ),
    );
  }
}
