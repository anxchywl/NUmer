import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/features/sessions/sessions.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';
import 'package:numer_app/shared/widgets/time_wheel.dart';
import 'package:numer_app/shared/widgets/value_row.dart';
import 'package:numer_app/shared/widgets/word_choice.dart';

import '../session_dates.dart';

const _usualMinutes = 60;
const _noon = 12 * 60;

// far enough back for any forgotten session
const _daysBack = 366;

enum _Open { date, start, end }

Future<void> showAddTimeSheet(
  BuildContext context, {
  DateTime? day,
  bool Function(String courseId)? includes,
}) => showNumerFormSheet<void>(
  context,
  builder: (_) => AddTimeSheet(day: day, includes: includes),
);

// a session that was not timed: the course, the day and from when to when
class AddTimeSheet extends StatefulWidget {
  const AddTimeSheet({
    super.key,
    this.day,
    this.includes,
    this.clock = DateTime.now,
  });

  // today without one
  final DateTime? day;

  // the courses to choose from, all without it
  final bool Function(String courseId)? includes;
  final DateTime Function() clock;

  @override
  State<AddTimeSheet> createState() => _AddTimeSheetState();
}

class _AddTimeSheetState extends State<AddTimeSheet> {
  late DateTime _day = (widget.day ?? widget.clock()).startOfDay;
  late int _end;
  late int _start;
  String? _courseId;
  _Open? _open;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final now = _latestEnd(widget.clock());
    _end = _day == now.startOfDay ? now.hour * 60 + now.minute : _noon;
    _start = math.max(0, _end - _usualMinutes);
  }

  // the time since a running session started is saved by that session
  DateTime _latestEnd(DateTime now) {
    final running = runningSince(context.read<AppState>());
    return running != null && running.isBefore(now) ? running : now;
  }

  // counted by the calendar, a day with a clock change has no fixed length
  DateTime _at(int minutes) =>
      DateTime(_day.year, _day.month, _day.day, 0, minutes);

  bool get _isValid => _end > _start && !_at(_end).isAfter(widget.clock());

  void _toggle(_Open part) {
    HapticFeedback.selectionClick();
    setState(() => _open = _open == part ? null : part);
  }

  void _refuse(String message) {
    if (!mounted) return;
    setState(() => _isSaving = false);
    showAppMessage(context, message, isError: true);
  }

  Future<void> _save(Course course) async {
    if (_isSaving) return;
    final l10n = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);
    final state = context.read<AppState>();
    final running = runningSince(state);
    if (running != null && _at(_end).isAfter(running)) {
      _refuse(l10n.alreadyStudiedThisPeriod);
      return;
    }
    setState(() => _isSaving = true);
    try {
      await state.addManualSession(
        courseId: course.id,
        start: _at(_start),
        end: _at(_end),
      );
    } on SessionOverlapException {
      _refuse(l10n.alreadyStudiedThisPeriod);
      return;
    } on FileSystemException {
      _refuse(l10n.addTimeFailed);
      return;
    }
    if (!mounted) return;
    navigator.pop();
    showAppMessage(navigator.context, l10n.timeAddedToCourse(course.name));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final completed = watchCompletedCourses(context);
    final courses = [
      for (final course in context.watch<AppState>().courses)
        if (!completed.contains(course.id) &&
            (widget.includes?.call(course.id) ?? true))
          course,
    ];
    final course =
        courses.where((course) => course.id == _courseId).firstOrNull ??
        courses.firstOrNull;
    final isPickingDate = _open == _Open.date;
    return NumerSheetBody(
      title: l10n.addTime,
      primaryAction: FilledButton(
        onPressed: course == null || !_isValid || _isSaving
            ? null
            : () => _save(course),
        child: Text(l10n.save),
      ),
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NumerFocusFold(
            hidden: isPickingDate,
            child: _courses(l10n, courses, course),
          ),
          ValueRow(
            title: l10n.addTimeDate,
            value: dayName(l10n, _day, now: widget.clock()),
            onTap: () => _toggle(_Open.date),
          ),
          NumerFocusFold(hidden: !isPickingDate, child: _calendar(context)),
          NumerFocusFold(
            hidden: isPickingDate,
            child: Column(
              children: [
                _time(l10n, _Open.start, l10n.startTime, _start),
                _time(l10n, _Open.end, l10n.endTime, _end),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _courses(AppLocalizations l10n, List<Course> courses, Course? chosen) {
    if (courses.isEmpty) {
      return SizedBox(
        height: 48,
        child: Center(
          child: Text(l10n.addCourseFirst, style: context.text.item),
        ),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Transform.translate(
        // the first word starts where the title does
        offset: const Offset(-NumerSpace.sm, 0),
        child: Row(
          spacing: NumerSpace.sm,
          children: [
            for (final course in courses)
              WordChoice(
                label: course.name,
                isSelected: course.id == chosen?.id,
                color: course.color,
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _courseId = course.id);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _calendar(BuildContext context) {
    final today = widget.clock().startOfDay;
    final first = today.addDays(-_daysBack);
    return HabitDatePane(
      picked: _day,
      first: _day.isBefore(first) ? _day : first,
      last: today,
      weekStart: context.read<AppState>().weekStart,
      onPick: (day) => setState(() {
        _day = day;
        _open = null;
      }),
    );
  }

  Widget _time(AppLocalizations l10n, _Open part, String title, int minutes) {
    final isStart = part == _Open.start;
    return Column(
      children: [
        ValueRow(
          title: title,
          value: clockTime(l10n, _at(minutes)),
          isMissing: !isStart && !_isValid,
          onTap: () => _toggle(part),
        ),
        NumerFocusFold(
          hidden: _open != part,
          child: TimeWheel(
            minutes: minutes,
            hoursLabel: l10n.sessionHours,
            minutesLabel: l10n.sessionMinutes,
            onChanged: (next) =>
                setState(() => isStart ? _start = next : _end = next),
          ),
        ),
      ],
    );
  }
}
