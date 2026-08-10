import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../widgets/habit_text.dart';
import 'habit_month_grid.dart';

// picks one day inside the sheet that asks for it
class HabitDatePane extends StatefulWidget {
  const HabitDatePane({
    super.key,
    required this.picked,
    required this.first,
    required this.last,
    required this.weekStart,
    required this.onPick,
    this.isYearly = false,
  });

  final DateTime picked;
  final DateTime first;
  final DateTime last;
  final WeekStart weekStart;
  final ValueChanged<DateTime> onPick;
  final bool isYearly;

  @override
  State<HabitDatePane> createState() => _HabitDatePaneState();
}

class _HabitDatePaneState extends State<HabitDatePane> {
  late DateTime _month = monthOf(widget.picked);

  @override
  Widget build(BuildContext context) => HabitMonthGrid(
    month: _month,
    first: widget.first,
    last: widget.last,
    weekStart: widget.weekStart,
    onMonth: (month) => setState(() => _month = month),
    day: _day,
    isYearly: widget.isYearly,
  );

  Widget _day(BuildContext context, DateTime day) {
    final scheme = Theme.of(context).colorScheme;
    final isPicked = day == widget.picked;
    final isOpen = !day.isBefore(widget.first) && !day.isAfter(widget.last);
    return NumerPressable(
      semanticLabel: widget.isYearly
          ? DateFormat.MMMMd(
              AppLocalizations.of(context)!.localeName,
            ).format(day)
          : habitDayName(AppLocalizations.of(context)!, day),
      selected: isPicked,
      onTap: isOpen
          ? () {
              HapticFeedback.selectionClick();
              widget.onPick(day);
            }
          : null,
      child: Center(
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isPicked ? scheme.primary : null,
          ),
          child: FittedBox(
            child: Text(
              '${day.day}',
              style: context.text.item.copyWith(
                color: isPicked
                    ? scheme.onPrimary
                    : scheme.onSurface.withValues(alpha: isOpen ? 1 : 0.38),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
