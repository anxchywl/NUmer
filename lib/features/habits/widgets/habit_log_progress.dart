import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../models/habit.dart';
import 'habit_colors.dart';
import 'habit_text.dart';

// the day's total against its goal, studied courses first and what was added by hand after
class HabitLogProgress extends StatelessWidget {
  const HabitLogProgress({
    super.key,
    required this.habit,
    required this.date,
    required this.total,
    required this.studied,
    required this.note,
  });

  final Habit habit;
  final DateTime date;
  final double total;

  // seconds by course
  final Map<String, int> studied;
  final String note;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final target = habit.targetValue;
    final share = target <= 0 ? 0 : (total / target * 100).toInt();
    final day = DateFormat('d MMM', l10n.localeName).format(date);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: NumerSpace.md,
          children: [
            Text(l10n.habitProgressLabel(day), style: context.text.label),
            Text(
              '${l10n.habitAmountOf(_said(l10n, total), habitTarget(l10n, habit))} ($share%)',
              style: context.text.labelStrong,
            ),
          ],
        ),
        const SizedBox(height: NumerSpace.sm),
        ExcludeSemantics(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(NumerRadius.full),
            child: SizedBox(height: 8, child: _bar(context)),
          ),
        ),
        const SizedBox(height: NumerSpace.sm),
        Text(note, style: context.text.label),
      ],
    );
  }

  String _said(AppLocalizations l10n, double amount) =>
      habit.type == HabitType.time
      ? habitDuration(l10n, amount)
      : habitNumber(l10n, amount);

  Widget _bar(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final courses = context.read<AppState>().courses;
    final target = habit.targetValue;
    var left = total;
    final parts = <(Color, double)>[];
    for (final MapEntry(:key, :value) in studied.entries) {
      final part = value.toDouble().clamp(0.0, left > 0 ? left : 0.0);
      left -= part;
      final course = courses.where((course) => course.id == key).firstOrNull;
      // a deleted course keeps the time it gave
      parts.add((
        course == null ? scheme.outline : Color(course.colorValue),
        part.toDouble(),
      ));
    }
    parts
      ..add((habitInk(scheme, habit.color), left > 0 ? left : 0.0))
      ..add((
        scheme.surfaceContainerHighest,
        total < target ? target - total : 0.0,
      ));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (color, size) in parts)
          if (size > 0)
            Expanded(
              flex: (size * 100).ceil(),
              child: ColoredBox(color: color),
            ),
      ],
    );
  }
}
