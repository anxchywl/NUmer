import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';

import 'habits_face_data.dart';

// 5/8, or minutes for a timed habit, a limit is no goal and shows the amount alone
String shortProgress(HabitFaceItem item) {
  final unit = item.type == HabitType.time ? 60 : 1;
  final amount = _number(item.amount / unit);
  if (item.isLimit) return amount;
  return '$amount/${_number(item.target / unit)}';
}

String longProgress(AppLocalizations l10n, HabitFaceItem item) {
  if (item.isLimit) {
    return habitAmountFor(
      l10n,
      type: item.type,
      comparator: item.comparator,
      amount: item.amount,
      target: item.target,
      unit: item.unit,
    );
  }
  if (item.type != HabitType.time) {
    return l10n.homeCountOf(_number(item.amount), _number(item.target));
  }
  return l10n.homeCountOf(
    formatDuration(l10n, item.amount.round()),
    formatDuration(l10n, item.target.round()),
  );
}

// one digit is enough, and never rounds an open habit up to its target
String _number(double value) {
  final tenths = (value * 10).floor();
  return tenths % 10 == 0 ? '${tenths ~/ 10}' : '${tenths / 10}';
}

String streakText(AppLocalizations l10n, HabitFaceItem item) =>
    switch (item.streakPeriod) {
      null => l10n.homeHabitDays(item.streak),
      HabitPeriod.week => l10n.homeHabitWeeks(item.streak),
      HabitPeriod.month => l10n.homeHabitMonths(item.streak),
      HabitPeriod.year => l10n.homeHabitYears(item.streak),
    };

String habitsSemantics(AppLocalizations l10n, HabitsFaceData data) => [
  l10n.habitsNavLabel,
  if (!data.hasHabits)
    l10n.homeHabitsNone
  else if (data.total == 0)
    l10n.homeHabitsNothingDue
  else
    l10n.homeHabitsToday(data.done, data.total),
  if (data.hasHabits) l10n.homeHabitsWeekDone(data.fullDays),
].join(', ');
