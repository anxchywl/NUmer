import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'home_header_layout.dart';
import 'home_streak_entrance.dart';

const _numberGap = 10.0;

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

// the big count and its two lines
class HomeStreak extends StatelessWidget {
  const HomeStreak({
    super.key,
    required this.data,
    required this.layout,
    required this.width,
    this.shown = HomeStreakShown.all,
    this.anchor,
  });

  final HomeStreakData data;
  final HomeHeaderLayout layout;
  final double width;
  final HomeStreakShown shown;

  // sits on a box around the count and its words
  final Key? anchor;

  bool get _has => data.count > 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = context.text;
    final headline = _has ? '${data.count}' : l10n.noStreakYet;
    final headlineStyle = _has
        ? text.figureLarge.copyWith(
            color: Theme.of(context).colorScheme.primary,
          )
        : text.pageTitle;
    final headlineWidth = homeTextWidth(context, headline, headlineStyle);
    final title = l10n.homeDayStreak(data.count);
    final sub = _has
        ? (data.hasToday ? l10n.homeStudiedToday : l10n.homeNotStudiedToday)
        : l10n.homeStartStreak;
    final subStyle = _has ? text.labelStrong : text.label;
    final subWidth = homeTextWidth(context, sub, subStyle);
    final titleWidth = homeTextWidth(context, title, text.itemStrong);
    final taken = _has
        ? headlineWidth +
              _numberGap +
              (subWidth > titleWidth ? subWidth : titleWidth)
        : (subWidth > headlineWidth ? subWidth : headlineWidth);
    return Semantics(
      container: true,
      header: true,
      excludeSemantics: true,
      label: [if (_has) '$headline $title' else headline, sub].join(', '),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: layout.y(26),
            width: taken,
            height: 48 * layout.textScale,
            child: SizedBox(key: anchor),
          ),
          _headline(
            _has ? '${shown.count(data.count)}' : headline,
            headlineStyle,
          ),
          if (_has)
            ..._streakLines(context, headlineWidth, title, sub, subStyle)
          else
            _startLine(sub, subStyle),
        ],
      ),
    );
  }

  Widget _headline(String value, TextStyle style) => Positioned(
    left: 0,
    top: layout.y(_has ? 24 : 26),
    child: Text(value, maxLines: 1, style: style),
  );

  List<Widget> _streakLines(
    BuildContext context,
    double numberWidth,
    String title,
    String sub,
    TextStyle subStyle,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final success = Theme.of(context).extension<NumerColors>()!.success;
    final left = numberWidth + _numberGap;
    return [
      Positioned(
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
              style: subStyle.copyWith(
                color: data.hasToday ? success : scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    ];
  }

  Widget _startLine(String value, TextStyle style) => Positioned(
    left: 0,
    top: layout.y(57),
    child: Text(value, maxLines: 1, style: style),
  );
}
