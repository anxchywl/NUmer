import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'home_header_layout.dart';
import 'home_streak_entrance.dart';

const _numberGap = 10.0;
const _smallest = 0.8;

class HomeStreakData {
  const HomeStreakData({
    required this.count,
    required this.hasToday,
    required this.today,
  });

  final int count;
  final bool hasToday;
  final DateTime today;
}

// the big count and its two lines beside the avatar, nothing without a streak
class HomeStreak extends StatelessWidget {
  const HomeStreak({
    super.key,
    required this.data,
    required this.presence,
    this.shown = HomeStreakShown.all,
  });

  final HomeStreakData data;

  // how much of it is there, from 0 to 1
  final double presence;
  final HomeStreakShown shown;

  @override
  Widget build(BuildContext context) {
    if (presence == 0) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final count = '${data.count}';
    final style = context.text.figureLarge.copyWith(
      color: Theme.of(context).colorScheme.primary,
    );
    final title = l10n.homeDayStreak(data.count);
    final sub = data.hasToday
        ? l10n.homeStudiedToday
        : l10n.homeNotStudiedToday;
    return Semantics(
      container: true,
      header: true,
      excludeSemantics: true,
      label: '$count $title, $sub',
      child: FadeTransition(
        opacity: AlwaysStoppedAnimation(presence),
        child: Transform.scale(
          scale: mix(_smallest, 1, presence),
          alignment: Alignment.centerRight,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: homeTextWidth(context, count, style),
                  child: Text(
                    '${shown.count(data.count)}',
                    maxLines: 1,
                    textAlign: TextAlign.end,
                    style: style,
                  ),
                ),
                const SizedBox(width: _numberGap),
                _lines(context, title, sub),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _lines(BuildContext context, String title, String sub) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, maxLines: 1, style: context.text.itemStrong),
        Text(
          sub,
          maxLines: 1,
          style: context.text.labelStrong.copyWith(
            color: data.hasToday
                ? theme.extension<NumerColors>()!.success
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
