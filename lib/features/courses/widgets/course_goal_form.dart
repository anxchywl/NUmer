import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/storage.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';
import 'package:numer_app/shared/widgets/figure_text.dart';
import 'package:numer_app/shared/widgets/sheet_bar.dart';

import '../course.dart';
import '../course_format.dart';
import '../course_goal.dart';
import '../study_loader.dart';

const _semesterWeeks = 14;

// where the slider starts for a course without credits
const _usualHours = 6.0;

// the weekly goal of one course, a step of its sheet
class CourseGoalForm extends StatefulWidget {
  const CourseGoalForm({
    super.key,
    required this.course,
    required this.onBack,
    required this.onSaved,
  });

  final Course course;
  final VoidCallback onBack;
  final VoidCallback onSaved;

  @override
  State<CourseGoalForm> createState() => _CourseGoalFormState();
}

class _CourseGoalFormState extends State<CourseGoalForm>
    with StudyLoader<CourseGoalForm, int> {
  late double _hours;
  late final double _least;
  late final double _most;

  @override
  void initState() {
    super.initState();
    final own = defaultGoalHours(widget.course);
    final usual = own > 0 ? own : _usualHours;
    final saved = weeklyGoalHours(context.read<AppState>(), widget.course);
    _hours = saved > 0 ? saved : usual;
    _least = math.min(usual * 0.5, _hours);
    _most = math.max(usual * 1.5, _hours);
  }

  @override
  Future<int> loadStudy(AppState state) async {
    final (start, end) = weekBoundsAround(DateTime.now(), state.weekStart);
    final week = await Storage.secondsByCourseBetween(start, end);
    return week[widget.course.id] ?? 0;
  }

  Future<void> _save() async {
    await context.read<AppState>().setCourseGoalHours(widget.course.id, _hours);
    if (mounted) widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetBar(
          title: l10n.goalWeeklyTitle,
          onBack: widget.onBack,
          actions: [
            SheetBarAction(
              icon: Icons.check_rounded,
              tooltip: l10n.save,
              onPressed: _save,
            ),
          ],
        ),
        const SizedBox(height: NumerSpace.md),
        _name(context),
        const SizedBox(height: NumerSpace.sm),
        Center(
          child: FigureText(
            parts: durationParts(l10n, _seconds(_hours)),
            numberStyle: context.text.clock,
            unitStyle: context.text.figure,
            alignment: Alignment.center,
          ),
        ),
        const SizedBox(height: NumerSpace.sm),
        Slider(
          min: _least,
          max: _most,
          // half an hour a step
          divisions: math.max(1, ((_most - _least) * 2).round()),
          value: _hours,
          semanticFormatterCallback: (hours) =>
              formatDuration(l10n, _seconds(hours)),
          onChanged: (hours) => setState(() => _hours = hours),
        ),
        const SizedBox(height: NumerSpace.sm),
        _row(context, l10n.targetPerDay, _hours / 7),
        const Divider(height: 1),
        _row(context, l10n.semester(_semesterWeeks), _hours * _semesterWeeks),
      ],
    );
  }

  Widget _name(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final done = study;
    return Column(
      children: [
        Text(
          widget.course.name,
          textAlign: TextAlign.center,
          style: context.text.itemStrong,
        ),
        const SizedBox(height: 2),
        Text(
          done == null ? '' : l10n.goalWeekSoFar(formatDuration(l10n, done)),
          textAlign: TextAlign.center,
          style: context.text.label.copyWith(fontWeight: FontWeight.w400),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, String label, double hours) => Padding(
    padding: const EdgeInsets.symmetric(vertical: NumerSpace.lg),
    child: Row(
      children: [
        Expanded(child: Text(label, style: context.text.item)),
        const SizedBox(width: NumerSpace.md),
        Text(
          formatDuration(AppLocalizations.of(context)!, _seconds(hours)),
          style: context.text.itemStrong.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );

  static int _seconds(double hours) => (hours * 3600).round();
}
