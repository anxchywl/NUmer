import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../data/class_plan.dart';
import 'class_colors.dart';
import 'class_texts.dart';

const scheduleSide = 18.0;
const _timeWidth = 52.0;
const _lineWidth = 4.0;
const _pastAlpha = 0.58;

// the classes of one day, the one that is on fills its line
class DayClasses extends StatelessWidget {
  const DayClasses({
    super.key,
    required this.hours,
    required this.minute,
    required this.onOpen,
  });

  final List<ClassHour> hours;

  // now, below zero on a day still to come and beyond midnight on a past one
  final int minute;
  final ValueChanged<ClassHour> onOpen;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final hour in hours)
        _ClassRow(hour: hour, minute: minute, onTap: () => onOpen(hour)),
    ],
  );
}

class _ClassRow extends StatelessWidget {
  const _ClassRow({
    required this.hour,
    required this.minute,
    required this.onTap,
  });

  final ClassHour hour;
  final int minute;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (:planned, :meet) = hour;
    final kind = kindText(l10n, planned.part.kind);
    final room = roomText(l10n, meet.room);
    final isOn = meet.from <= minute && minute < meet.to;
    final left = isOn ? l10n.scheduleMinutesLeft(meet.to - minute) : '';
    return AnimatedOpacity(
      duration: NumerMotion.of(context, NumerMotion.slow),
      opacity: meet.to <= minute ? _pastAlpha : 1,
      child: NumerPressable(
        onTap: onTap,
        semanticLabel: [
          planned.course.code,
          kind,
          spanText(l10n, meet),
          room,
          left,
        ].where((text) => text.isNotEmpty).join(', '),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: scheduleSide,
            vertical: NumerSpace.md,
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: _timeWidth),
                  child: _Pair(clockText(meet.from), clockText(meet.to)),
                ),
                const SizedBox(width: NumerSpace.md),
                _line(context, isOn),
                const SizedBox(width: NumerSpace.md),
                Expanded(flex: 3, child: _Pair(planned.course.code, kind)),
                const SizedBox(width: NumerSpace.sm),
                Expanded(flex: 2, child: _Pair(room, left, isAtEnd: true)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _line(BuildContext context, bool isOn) {
    final color = ClassColor(context, hour.planned.color);
    final meet = hour.meet;
    return ClipRRect(
      borderRadius: BorderRadius.circular(NumerRadius.full),
      child: SizedBox(
        width: _lineWidth,
        child: ColoredBox(
          color: color.tint,
          child: FractionallySizedBox(
            alignment: Alignment.topCenter,
            heightFactor: isOn
                ? (minute - meet.from) / (meet.to - meet.from)
                : 1,
            child: ColoredBox(color: color.full),
          ),
        ),
      ),
    );
  }
}

class _Pair extends StatelessWidget {
  const _Pair(this.over, this.under, {this.isAtEnd = false});

  final String over;
  final String under;
  final bool isAtEnd;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    crossAxisAlignment: isAtEnd
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start,
    children: [
      Text(
        // joined codes and rooms break after the slash
        over.replaceAll('/', '/\u200b'),
        textAlign: isAtEnd ? TextAlign.end : TextAlign.start,
        style: context.text.heading,
      ),
      Text(under, style: context.text.label),
    ],
  );
}
