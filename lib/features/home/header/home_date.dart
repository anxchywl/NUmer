import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/l10n/app_localizations.dart';

// the day in large, below it the weekday and the streak in words
class HomeDate extends StatefulWidget {
  const HomeDate({super.key, required this.today});

  final DateTime today;

  @override
  State<HomeDate> createState() => _HomeDateState();
}

class _HomeDateState extends State<HomeDate> {
  // a streak that ended leaves with its last number
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final (count, hasToday) = context.select<AppState, (int, bool)>(
      (state) => (state.streakCount, state.hasStudyToday),
    );
    if (count > 0) _count = count;
    final date = DateFormat.MMMMd(locale).format(widget.today);
    final weekday = toBeginningOfSentenceCase(
      DateFormat.EEEE(locale).format(widget.today),
      locale,
    );
    final streak = '$_count ${l10n.homeDayStreak(_count)}';
    final studied = hasToday ? l10n.homeStudiedToday : l10n.homeNotStudiedToday;
    return Semantics(
      container: true,
      header: true,
      excludeSemantics: true,
      label: [
        weekday,
        date,
        if (count > 0) ...[streak, studied],
      ].join(', '),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(date, maxLines: 1, style: context.text.pageTitle),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(weekday, maxLines: 1, style: context.text.label),
              TweenAnimationBuilder<double>(
                tween: Tween(end: count > 0 ? 1 : 0),
                duration: NumerMotion.of(context, NumerMotion.slow),
                curve: NumerMotion.enter,
                builder: (context, shown, child) => shown == 0
                    ? const SizedBox.shrink()
                    : FadeTransition(
                        opacity: AlwaysStoppedAnimation(shown),
                        child: child,
                      ),
                child: _streak(context, streak),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _streak(BuildContext context, String streak) => Text.rich(
    TextSpan(
      text: ', ',
      children: [
        TextSpan(
          text: streak,
          style: context.text.labelStrong.copyWith(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ],
    ),
    maxLines: 1,
    style: context.text.label,
  );
}
