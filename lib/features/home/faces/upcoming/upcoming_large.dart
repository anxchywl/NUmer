import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/upcoming/upcoming_item.dart';
import 'package:numer_app/shared/widgets/figure_text.dart';

import '../home_face_frame.dart';
import 'upcoming_parts.dart';
import 'upcoming_texts.dart';
import 'upcoming_week.dart';

const _rows = 2;

class UpcomingLarge extends StatelessWidget {
  const UpcomingLarge({super.key, required this.texts, required this.onOpen});

  final UpcomingTexts texts;
  final ValueChanged<UpcomingItem>? onOpen;

  @override
  Widget build(BuildContext context) {
    final next = texts.data.next;
    return Padding(
      padding: const EdgeInsets.all(NumerSpace.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UpcomingDays(texts: texts),
          const SizedBox(width: NumerSpace.lg),
          Container(
            width: 1,
            margin: const EdgeInsets.symmetric(vertical: NumerSpace.md),
            color: Theme.of(
              context,
            ).colorScheme.outlineVariant.withValues(alpha: 0.7),
          ),
          const SizedBox(width: NumerSpace.lg),
          Expanded(
            child: next == null ? _empty(context) : _plan(context, next),
          ),
        ],
      ),
    );
  }

  Widget _empty(BuildContext context) => Center(
    child: Text(
      texts.l10n.homeUpcomingNoneWeek,
      textAlign: TextAlign.center,
      style: context.text.heading,
    ),
  );

  Widget _plan(BuildContext context, UpcomingItem next) {
    final later = texts.data.items.skip(1);
    final hidden = later.length - _rows;
    final open = onOpen;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: Semantics(
            label: texts.semantics(next),
            child: HomeFaceBounce(
              onTap: open != null && texts.data.canOpen(next)
                  ? () => open(next)
                  : null,
              child: _hero(context, next),
            ),
          ),
        ),
        const SizedBox(height: NumerSpace.lg),
        if (later.isEmpty)
          Expanded(
            child: Center(
              child: Text(
                texts.l10n.homeUpcomingNoneElse,
                textAlign: TextAlign.center,
                style: context.text.label.copyWith(fontWeight: FontWeight.w400),
              ),
            ),
          )
        else
          ..._later(context, next, later.take(_rows)),
        if (hidden > 0) ...[
          const SizedBox(height: NumerSpace.lg),
          Align(
            alignment: Alignment.centerLeft,
            child: UpcomingMore(count: hidden, texts: texts),
          ),
        ],
      ],
    );
  }

  // a day is named once, above its first item
  Iterable<Widget> _later(
    BuildContext context,
    UpcomingItem next,
    Iterable<UpcomingItem> items,
  ) sync* {
    var day = texts.data.daysUntil(next);
    for (final (index, item) in items.indexed) {
      final itemDay = texts.data.daysUntil(item);
      final isNewDay = itemDay != day;
      if (index > 0) {
        yield SizedBox(height: isNewDay ? NumerSpace.lg : NumerSpace.md);
      }
      if (isNewDay) {
        yield Text(texts.day(item), maxLines: 1, style: context.text.label);
        yield const SizedBox(height: NumerSpace.xs);
      }
      day = itemDay;
      yield UpcomingRow(
        item: item,
        texts: texts,
        gap: NumerSpace.md,
        onOpen: onOpen,
      );
    }
  }

  Widget _hero(BuildContext context, UpcomingItem next) {
    final text = context.text;
    final minutes = texts.data.minutesLeft;
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          minutes == null ? texts.day(next) : texts.l10n.homeUpcomingSoon,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.label,
        ),
        const SizedBox(height: NumerSpace.xs),
        if (minutes == null)
          Text(texts.time(next), maxLines: 1, style: text.figure)
        else
          FigureText(
            parts: durationParts(texts.l10n, minutes * 60),
            numberStyle: text.figure,
            unitStyle: text.itemStrong,
          ),
        const SizedBox(height: NumerSpace.xs),
        Flexible(
          child: UpcomingName(item: next, texts: texts, lines: 2),
        ),
      ],
    );
    if (minutes == null) return words;
    return Row(
      children: [
        UpcomingCountdown(minutes: minutes, size: 72),
        const SizedBox(width: NumerSpace.lg),
        Expanded(child: words),
      ],
    );
  }
}
