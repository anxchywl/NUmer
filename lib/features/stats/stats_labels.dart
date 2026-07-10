import 'package:intl/intl.dart';

import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/features/history/history.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';

import 'models/stats_models.dart';

String periodTitle(AppLocalizations l10n, StatsPeriod period) {
  final locale = l10n.localeName;
  final start = period.start;
  if (period.shift == 0) {
    return switch (period.range) {
      Range.week => l10n.thisWeekShort,
      Range.month => l10n.thisMonthShort,
      Range.year => l10n.thisYearShort,
    };
  }
  return switch (period.range) {
    Range.week => _weekTitle(locale, start, period.end.addDays(-1)),
    Range.month => _capital(DateFormat('LLLL y', locale).format(start)),
    Range.year => '${start.year}',
  };
}

String _weekTitle(String locale, DateTime first, DateTime last) {
  final end = DateFormat('d MMM', locale).format(last);
  final start = first.month == last.month
      ? '${first.day}'
      : DateFormat('d MMM', locale).format(first);
  return '$start - $end'.replaceAll('.', '');
}

// how it stands against the period before, null when both are empty
String? comparison(AppLocalizations l10n, StatsPeriod period) {
  final range = period.range.name;
  final total = period.total;
  if (period.isFirst) return total > 0 ? l10n.statsFirst(range) : null;
  final change = total - period.previous;
  if (total == 0 && change == 0) return null;
  // less than a minute would read as up 0 min
  if (change.abs() < 60) return l10n.statsSame(range);
  final time = formatDuration(l10n, change.abs()).replaceAll(' ', '\u00a0');
  return switch ((change > 0, period.shift == 0)) {
    (true, true) => l10n.statsUpNow(range, time),
    (false, true) => l10n.statsDownNow(range, time),
    (true, false) => l10n.statsUpPast(range, time),
    (false, false) => l10n.statsDownPast(range, time),
  };
}

String barLabel(AppLocalizations l10n, Range range, DateTime date) {
  final symbols = DateFormat(null, l10n.localeName).dateSymbols;
  return switch (range) {
    Range.week => symbols.STANDALONENARROWWEEKDAYS[date.weekday % 7],
    Range.month => date.day % 5 == 0 ? '${date.day}' : '',
    Range.year => symbols.STANDALONENARROWMONTHS[date.month - 1],
  };
}

String barName(AppLocalizations l10n, Range range, StatsBar bar) {
  final name = range == Range.year
      ? _capital(DateFormat('LLLL', l10n.localeName).format(bar.date))
      : dayName(l10n, bar.date);
  return '$name, ${formatDuration(l10n, bar.seconds)}';
}

String bestDayName(AppLocalizations l10n, StatsPeriod period) {
  final best = period.bestDay;
  if (best == null) return l10n.statsBestNone;
  final name = period.range == Range.week
      ? _capital(DateFormat('EEEE', l10n.localeName).format(best.date))
      : _capital(
          DateFormat(
            'd MMM',
            l10n.localeName,
          ).format(best.date).replaceAll('.', ''),
        );
  return '$name, ${formatDuration(l10n, best.seconds)}';
}

String monthName(AppLocalizations l10n, int month) =>
    _capital(DateFormat('LLLL', l10n.localeName).format(DateTime(2025, month)));

String _capital(String text) => toBeginningOfSentenceCase(text);

String previousLabel(AppLocalizations l10n, Range range) => switch (range) {
  Range.week => l10n.previousWeek,
  Range.month => l10n.previousMonth,
  Range.year => l10n.previousYear,
};

String nextLabel(AppLocalizations l10n, Range range) => switch (range) {
  Range.week => l10n.nextWeek,
  Range.month => l10n.nextMonth,
  Range.year => l10n.nextYear,
};
