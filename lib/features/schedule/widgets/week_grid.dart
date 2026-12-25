import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import '../data/class_timetable.dart';
import 'week_block.dart';

const weekGutter = 30.0;
const _gap = 2.0;
const _firstHour = 9;
const _lastHour = 19;
const _dot = 8.0;
const _maxLanes = 3;

// one hour of a class, the same in the schedule and in the builder
Object blockKey(String code, String kind, int index) => (code, kind, index);

// the hours a week needs, the usual ones at least
({int from, int to}) hoursOf(Iterable<ClassMeet> meets, {int to = _lastHour}) {
  var (first, last) = (_firstHour, to);
  for (final meet in meets) {
    if (meet.from ~/ 60 < first) first = meet.from ~/ 60;
    if ((meet.to + 59) ~/ 60 > last) last = (meet.to + 59) ~/ 60;
  }
  return (from: first, to: last);
}

// saturday and sunday only when something is on them
int daysOf(Iterable<ClassMeet> meets) =>
    meets.fold(5, (days, meet) => meet.weekday > days ? meet.weekday : days);

// the week as columns of days with a line at every hour
class WeekGrid extends StatelessWidget {
  const WeekGrid({
    super.key,
    required this.days,
    required this.hours,
    required this.hourHeight,
    required this.blocks,
    this.now,
    this.isNowShown = true,
  });

  final int days;
  final ({int from, int to}) hours;
  final double hourHeight;
  final List<WeekBlock> blocks;
  final ({int weekday, int minute})? now;
  final bool isNowShown;

  double _top(int minute) => (minute - hours.from * 60) / 60 * hourHeight;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.15,
    child: AnimatedContainer(
      duration: NumerMotion.of(context, NumerMotion.slow),
      curve: NumerMotion.enter,
      height: (hours.to - hours.from) * hourHeight + NumerSpace.sm,
      child: LayoutBuilder(
        builder: (context, box) {
          final width = (box.maxWidth - weekGutter) / days;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (var hour = hours.from; hour <= hours.to; hour++)
                ..._hour(context, hour),
              for (final (:block, :lane, :of) in _laned())
                _place(context, block, width, lane, of),
              if (now case final now? when _isShown(now))
                _nowLine(context, now, width),
            ],
          );
        },
      ),
    ),
  );

  bool _isShown(({int weekday, int minute}) now) =>
      now.weekday <= days &&
      now.minute >= hours.from * 60 &&
      now.minute <= hours.to * 60;

  List<Widget> _hour(BuildContext context, int hour) => [
    AnimatedPositioned(
      key: ValueKey(('line', hour)),
      duration: NumerMotion.of(context, NumerMotion.slow),
      curve: NumerMotion.enter,
      left: weekGutter,
      right: 0,
      top: _top(hour * 60),
      height: 1,
      child: ColoredBox(
        color: Theme.of(
          context,
        ).colorScheme.outlineVariant.withValues(alpha: 0.5),
      ),
    ),
    AnimatedPositioned(
      key: ValueKey(('hour', hour)),
      duration: NumerMotion.of(context, NumerMotion.slow),
      curve: NumerMotion.enter,
      left: 0,
      width: weekGutter - NumerSpace.sm,
      top: _top(hour * 60) - 7,
      child: ExcludeSemantics(
        child: Text(
          '$hour',
          textAlign: TextAlign.end,
          style: context.text.micro,
        ),
      ),
    ),
  ];

  // what stands at one time shares the column, classes and free places apart
  List<({WeekBlock block, int lane, int of})> _laned() {
    final placed = <({WeekBlock block, int lane, int of})>[];
    final sorted = [...blocks]
      ..sort((a, b) {
        if (a.isPlace != b.isPlace) return a.isPlace ? 1 : -1;
        return a.meet.from.compareTo(b.meet.from);
      });
    bool meets(WeekBlock a, WeekBlock b) =>
        a.isPlace == b.isPlace &&
        a.meet.weekday == b.meet.weekday &&
        a.meet.from < b.meet.to &&
        b.meet.from < a.meet.to;
    for (final block in sorted) {
      final beside = sorted.where((other) => meets(block, other)).length;
      final taken = {
        for (final other in placed)
          if (meets(block, other.block)) other.lane,
      };
      var lane = 0;
      while (taken.contains(lane)) {
        lane++;
      }
      placed.add((
        block: block,
        lane: lane % _maxLanes,
        of: beside.clamp(1, _maxLanes),
      ));
    }
    return placed;
  }

  Widget _place(
    BuildContext context,
    WeekBlock block,
    double column,
    int lane,
    int of,
  ) {
    final meet = block.meet;
    final width = (column - _gap) / of;
    return AnimatedPositioned(
      key: ValueKey(block.key),
      duration: block.isPlace
          ? Duration.zero
          : NumerMotion.of(context, NumerMotion.slow),
      curve: NumerMotion.enter,
      left: weekGutter + (meet.weekday - 1) * column + _gap + lane * width,
      width: width - (of > 1 ? 1 : 0),
      top: _top(meet.from) + 1,
      height: (meet.to - meet.from) / 60 * hourHeight - 1,
      child: _Arrival(block.isPlace ? FreePlace(block) : ClassBlock(block)),
    );
  }

  Widget _nowLine(
    BuildContext context,
    ({int weekday, int minute}) now,
    double column,
  ) {
    final color = Theme.of(context).colorScheme.primary;
    final duration = NumerMotion.of(context, NumerMotion.slow);
    return AnimatedPositioned(
      key: const ValueKey('now'),
      duration: duration,
      curve: NumerMotion.enter,
      left: weekGutter + (now.weekday - 1) * column + _gap - _dot / 2,
      width: column + _dot / 2,
      top: _top(now.minute) - _dot / 2,
      height: _dot,
      child: IgnorePointer(
        child: AnimatedOpacity(
          duration: duration,
          opacity: isNowShown ? 1 : 0,
          child: Row(
            children: [
              Container(
                width: _dot,
                height: _dot,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              Expanded(child: Container(height: 2, color: color)),
            ],
          ),
        ),
      ),
    );
  }
}

// what was not there yet fades in
class _Arrival extends StatelessWidget {
  const _Arrival(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: NumerMotion.of(context, NumerMotion.slow),
    curve: NumerMotion.enter,
    builder: (_, shown, child) =>
        FadeTransition(opacity: AlwaysStoppedAnimation(shown), child: child),
    child: child,
  );
}
