import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../create/habit_month_grid.dart';
import '../habit_dates.dart';

const _row = 48.0;

// every month has room for six weeks, so the sheet keeps its height
const _weeks = 6;

// months to swipe or step through, the newest first
class HabitMonths extends StatefulWidget {
  const HabitMonths({
    super.key,
    required this.first,
    required this.last,
    required this.weekStart,
    required this.summary,
    required this.day,
  });

  final DateTime first;
  final DateTime last;
  final WeekStart weekStart;

  // a line about the month under its name
  final String Function(DateTime month) summary;
  final Widget Function(BuildContext context, DateTime day) day;

  @override
  State<HabitMonths> createState() => _HabitMonthsState();
}

class _HabitMonthsState extends State<HabitMonths> {
  final _pages = PageController();
  int _page = 0;

  int get _count =>
      (widget.last.year - widget.first.year) * 12 +
      widget.last.month -
      widget.first.month +
      1;

  DateTime _monthAt(int page) =>
      DateTime(widget.last.year, widget.last.month - page);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int page) {
    if (MediaQuery.disableAnimationsOf(context)) return _pages.jumpToPage(page);
    _pages.animateToPage(
      page,
      duration: NumerMotion.slow,
      curve: NumerMotion.enter,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final month = _monthAt(_page);
    final hasYear = month.year != widget.last.year;
    final name = DateFormat(
      hasYear ? 'LLLL y' : 'LLLL',
      l10n.localeName,
    ).format(month);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            HabitArrow(
              icon: Icons.chevron_left_rounded,
              label: l10n.habitPreviousMonth,
              onTap: _page < _count - 1 ? () => _go(_page + 1) : null,
            ),
            Expanded(
              child: Semantics(
                header: true,
                liveRegion: true,
                child: Text(
                  toBeginningOfSentenceCase(name, l10n.localeName),
                  textAlign: TextAlign.center,
                  style: context.text.figure,
                ),
              ),
            ),
            HabitArrow(
              icon: Icons.chevron_right_rounded,
              label: l10n.habitNextMonth,
              onTap: _page > 0 ? () => _go(_page - 1) : null,
            ),
          ],
        ),
        Text(
          widget.summary(month),
          textAlign: TextAlign.center,
          style: context.text.labelStrong,
        ),
        const SizedBox(height: NumerSpace.md),
        HabitWeekdays(weekStart: widget.weekStart),
        SizedBox(
          height: _row * _weeks,
          child: PageView.builder(
            controller: _pages,
            // an earlier month lies to the left
            reverse: true,
            itemCount: _count,
            onPageChanged: (page) => setState(() => _page = page),
            itemBuilder: (context, page) => _grid(context, _monthAt(page)),
          ),
        ),
      ],
    );
  }

  Widget _grid(BuildContext context, DateTime month) {
    final lead = weekStartOffset(month, widget.weekStart);
    final length = DateTime(month.year, month.month + 1, 0).day;
    return Column(
      children: [
        for (var from = 1 - lead; from <= length; from += 7)
          Row(
            children: [
              for (var date = from; date < from + 7; date++)
                Expanded(
                  child: SizedBox(
                    height: _row,
                    child: date < 1 || date > length
                        ? null
                        : widget.day(context, month.addDays(date - 1)),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
