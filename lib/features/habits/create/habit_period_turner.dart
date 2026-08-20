import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import '../models/habit.dart';
import 'habit_form.dart';

const _periods = [HabitPeriod.week, HabitPeriod.month, HabitPeriod.year];

// one word between two arrows, the line belongs to the choice above it
class HabitPeriodTurner extends StatefulWidget {
  const HabitPeriodTurner({
    super.key,
    required this.form,
    required this.labels,
  });

  final HabitForm form;

  // of a week, a month and a year
  final List<String> labels;

  @override
  State<HabitPeriodTurner> createState() => _HabitPeriodTurnerState();
}

class _HabitPeriodTurnerState extends State<HabitPeriodTurner> {
  int _by = 1;

  int get _index => _periods.indexOf(widget.form.period);

  int _next(int by) => (_index + by) % _periods.length;

  void _turn(int by) {
    HapticFeedback.selectionClick();
    setState(() => _by = by);
    widget.form.setPeriod(_periods[_next(by)]);
  }

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      _arrow(context, Icons.chevron_left_rounded, -1),
      NumerPressable(
        selected: true,
        onTap: () => _turn(1),
        child: SizedBox(
          width: MediaQuery.textScalerOf(context).scale(96),
          height: 48,
          child: ClipRect(child: _word(context)),
        ),
      ),
      _arrow(context, Icons.chevron_right_rounded, 1),
    ],
  );

  Widget _word(BuildContext context) => AnimatedSwitcher(
    duration: NumerMotion.of(context, NumerMotion.base),
    switchInCurve: NumerMotion.enter,
    switchOutCurve: NumerMotion.enter,
    transitionBuilder: (child, animation) => SlideTransition(
      // the old word leaves on the side the new one does not come from
      position: Tween(
        begin:
            Offset(child.key == ValueKey(_index) ? 0.6 : -0.6, 0) *
            _by.toDouble(),
        end: Offset.zero,
      ).animate(animation),
      child: FadeTransition(opacity: animation, child: child),
    ),
    child: Center(
      key: ValueKey(_index),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(widget.labels[_index], style: context.text.sectionTitle),
      ),
    ),
  );

  Widget _arrow(BuildContext context, IconData icon, int by) => NumerPressable(
    semanticLabel: widget.labels[_next(by)],
    onTap: () => _turn(by),
    child: SizedBox(
      width: 56,
      height: 48,
      child: Icon(icon, size: 28, color: Theme.of(context).colorScheme.primary),
    ),
  );
}
