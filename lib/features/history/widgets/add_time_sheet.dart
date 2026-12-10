import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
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

import '../session_dates.dart';
import 'course_cards.dart';
import 'focus_row.dart';

const _usualMinutes = 60;
const _noon = 12 * 60;
const _minutesOfDay = 24 * 60;

// more over midnight is a mistake
const _longestNight = 12 * 60;

// far enough back for any forgotten session
const _daysBack = 366;

enum _Open { date, start, end }

Future<void> showAddTimeSheet(
  BuildContext context, {
  bool Function(String courseId)? includes,
}) => showNumerFormSheet<void>(
  context,
  builder: (_) => AddTimeSheet(includes: includes),
);

// without any course the sheet says to add one first
bool watchCanAddTime(
  BuildContext context, {
  required bool Function(String courseId) includes,
}) {
  final completed = watchCompletedCourses(context);
  final shown = context.watch<AppState>().courses.where(
    (course) => includes(course.id),
  );
  return shown.isEmpty || shown.any((course) => !completed.contains(course.id));
}

// a session that was not timed: the course, the day and from when to when
class AddTimeSheet extends StatefulWidget {
  const AddTimeSheet({
    super.key,
    this.includes,
    @visibleForTesting this.day,
    @visibleForTesting this.clock = DateTime.now,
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

  // an end before the start is one of the next day
  DateTime get _endAt => _at(_end < _start ? _end + _minutesOfDay : _end);

  bool get _isValid {
    final minutes = (_end - _start) % _minutesOfDay;
    final isNightTooLong = _end < _start && minutes > _longestNight;
    return minutes > 0 && !isNightTooLong && !_endAt.isAfter(widget.clock());
  }

  void _toggle(_Open part) {
    NumerFeedback.play(NumerTouch.pick);
    setState(() => _open = _open == part ? null : part);
  }

  void _close() => setState(() => _open = null);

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
    if (running != null && _endAt.isAfter(running)) {
      _refuse(l10n.alreadyStudiedThisPeriod);
      return;
    }
    setState(() => _isSaving = true);
    try {
      await state.addManualSession(
        courseId: course.id,
        start: _at(_start),
        end: _endAt,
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
    final isFocused = _open != null;
    return NumerSheetStepsScope(
      onBack: isFocused ? _close : null,
      isBusy: _isSaving,
      child: NumerSheetFrame(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FadeFold(
              hidden: isFocused,
              child: Padding(
                padding: const EdgeInsets.only(bottom: NumerSpace.sm),
                child: NumerSheetBar(title: l10n.addTime, hasBack: false),
              ),
            ),
            for (final part in _Open.values) _part(l10n, part),
            FadeFold(
              hidden: isFocused,
              child: Padding(
                padding: const EdgeInsets.only(top: NumerSpace.md),
                child: _courses(l10n, courses, course),
              ),
            ),
            const SizedBox(height: NumerSpace.lg),
            NumerFocusActions(
              isTyping: isFocused,
              doneLabel: l10n.focusDone,
              onDone: _close,
              actions: FilledButton(
                onPressed: course == null || !_isValid || _isSaving
                    ? null
                    : () => _save(course),
                child: Text(l10n.save),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _courses(AppLocalizations l10n, List<Course> courses, Course? chosen) {
    if (chosen == null) {
      return SizedBox(
        height: 48,
        child: Center(
          child: Text(l10n.addCourseFirst, style: context.text.item),
        ),
      );
    }
    return CourseCards(
      courses: courses,
      chosen: chosen,
      onChoose: (course) => setState(() => _courseId = course.id),
    );
  }

  // a row with what changes its value under it, the others make room for it
  Widget _part(AppLocalizations l10n, _Open part) {
    final (title, value) = switch (part) {
      _Open.date => (
        l10n.addTimeDate,
        dayName(l10n, _day, now: widget.clock()),
      ),
      _Open.start => (l10n.startTime, clockTime(l10n, _at(_start))),
      _Open.end => (l10n.endTime, clockTime(l10n, _at(_end))),
    };
    final isOpen = _open == part;
    return FadeFold(
      hidden: _open != null && !isOpen,
      child: Column(
        children: [
          FocusRow(
            title: title,
            value: value,
            isOpen: isOpen,
            isMissing: part == _Open.end && !_isValid,
            onTap: () => _toggle(part),
          ),
          FadeFold(
            hidden: !isOpen,
            child: Padding(
              padding: const EdgeInsets.only(top: NumerSpace.sm),
              child: part == _Open.date
                  ? _calendar(context)
                  : _wheel(l10n, isStart: part == _Open.start),
            ),
          ),
        ],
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

  Widget _wheel(AppLocalizations l10n, {required bool isStart}) =>
      NumerTimeWheel(
        minutes: isStart ? _start : _end,
        hoursLabel: l10n.sessionHours,
        minutesLabel: l10n.sessionMinutes,
        onChanged: (next) =>
            setState(() => isStart ? _start = next : _end = next),
      );
}
