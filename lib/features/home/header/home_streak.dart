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

// the big count and its two lines, nothing without a streak
class HomeStreak extends StatelessWidget {
  const HomeStreak({
    super.key,
    required this.data,
    required this.layout,
    required this.width,
    this.shown = HomeStreakShown.all,
  });

  final HomeStreakData data;
  final HomeHeaderLayout layout;
  final double width;
  final HomeStreakShown shown;

  @override
  Widget build(BuildContext context) {
    if (layout.streak == 0) return const SizedBox.shrink();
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
        opacity: AlwaysStoppedAnimation(layout.streak),
        child: Transform.scale(
          scale: mix(_smallest, 1, layout.streak),
          alignment: Alignment.bottomLeft,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: layout.y(24),
                child: Text(
                  '${shown.count(data.count)}',
                  maxLines: 1,
                  style: style,
                ),
              ),
              _lines(context, homeTextWidth(context, count, style), title, sub),
            ],
          ),
        ),
      ),
    );
  }

  Widget _lines(
    BuildContext context,
    double numberWidth,
    String title,
    String sub,
  ) {
    final theme = Theme.of(context);
    final left = numberWidth + _numberGap;
    return Positioned(
      left: left,
      top: layout.y(30),
      width: width - left,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, maxLines: 1, style: context.text.itemStrong),
          const SizedBox(height: 2),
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
      ),
    );
  }
}
