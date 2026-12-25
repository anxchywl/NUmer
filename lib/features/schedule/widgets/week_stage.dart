import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'day_head.dart';
import 'schedule_line.dart';
import 'side_switcher.dart';
import 'week_block.dart';
import 'week_grid.dart';

typedef CampusNow = ({DateTime day, int minute});

// one week as the schedule or the builder wants it drawn
@immutable
class StagedWeek {
  const StagedWeek({
    required this.days,
    required this.hours,
    required this.hourHeight,
    required this.blocks,
    this.busyDays = const {},
    this.note,
  });

  final int days;
  final ({int from, int to}) hours;
  final double hourHeight;
  final List<WeekBlock> blocks;

  // weekdays with classes
  final Set<int> busyDays;

  // stands instead of the hours when there is nothing on
  final String? note;
}

// the same grid serves both, so the classes glide from one into the other
class WeekStage extends StatelessWidget {
  const WeekStage({
    super.key,
    required this.week,
    required this.monday,
    required this.now,
    required this.hasDates,
    required this.isForward,
    required this.onTurn,
    this.onAside,
  });

  final StagedWeek week;
  final DateTime monday;
  final CampusNow now;

  // the builder puts together any week, not one of the calendar
  final bool hasDates;
  final bool isForward;
  final ValueChanged<int> onTurn;

  // a tap beside the classes
  final VoidCallback? onAside;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onTap: onAside,
    child: SideSwipe(
      onTurn: onTurn,
      child: SideSwitcher(
        shown: monday,
        isForward: isForward,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NumerSpace.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [_heads(), _hours(context)],
          ),
        ),
      ),
    ),
  );

  Widget _heads() => Padding(
    padding: const EdgeInsets.only(
      left: weekGutter,
      top: NumerSpace.sm,
      bottom: NumerSpace.md,
    ),
    child: Row(
      children: [
        for (var index = 0; index < week.days; index++)
          Expanded(
            child: DayHead(
              day: monday.add(Duration(days: index)),
              isMarked: monday.add(Duration(days: index)) == now.day,
              isQuiet: !week.busyDays.contains(index + 1),
              hasDate: hasDates,
            ),
          ),
      ],
    ),
  );

  Widget _hours(BuildContext context) => AnimatedSwitcher(
    duration: NumerMotion.of(context, NumerMotion.slow),
    layoutBuilder: (current, previous) => Stack(
      alignment: Alignment.topCenter,
      fit: StackFit.passthrough,
      children: [...previous, ?current],
    ),
    child: switch (week.note) {
      final note? => ScheduleNote(note, key: const ValueKey('note')),
      _ => WeekGrid(
        key: const ValueKey('grid'),
        days: week.days,
        hours: week.hours,
        hourHeight: week.hourHeight,
        now: monday.isAfter(now.day) || now.day.difference(monday).inDays > 6
            ? null
            : (weekday: now.day.weekday, minute: now.minute),
        isNowShown: hasDates,
        blocks: week.blocks,
      ),
    },
  );
}
