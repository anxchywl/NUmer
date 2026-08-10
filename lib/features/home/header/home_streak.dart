import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../grid/home_grid_controller.dart';
import 'home_header_layout.dart';
import 'home_streak_days.dart';
import 'home_streak_entrance.dart';
import 'studied_days.dart';

const _numberGap = 10.0;
const _daysGap = 8.0;
const _compactNumber = 0.5;
const _compactTitle = 17 / 24;

class HomeStreakData {
  const HomeStreakData({
    required this.count,
    required this.hasToday,
    required this.studied,
    required this.today,
  });

  final int count;
  final bool hasToday;
  final int studied;
  final DateTime today;
}

// the big count, its two lines and the last seven days, shrinking into a bar
class HomeStreak extends StatelessWidget {
  const HomeStreak({
    super.key,
    required this.data,
    required this.layout,
    required this.progress,
    required this.width,
    this.shown = HomeStreakShown.all,
    this.anchor,
    this.controller,
  });

  final HomeStreakData data;
  final HomeHeaderLayout layout;
  final double progress;
  final double width;
  final HomeStreakShown shown;

  // sits on a box around the count and its words
  final Key? anchor;
  final HomeGridController? controller;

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
    final studied = List.generate(
      studiedDaysShown,
      (back) => studiedDaysAgo(data.studied, back),
    );
    return Semantics(
      container: true,
      header: true,
      excludeSemantics: true,
      label: [
        if (_has) '$headline $title' else headline,
        sub,
        l10n.homeStudiedDays(studied.where((day) => day).length),
      ].join(', '),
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
          if (homeDotPitch(width - taken - _daysGap, studiedDaysShown)
              case final pitch?)
            HomeStreakDays(
              layout: layout,
              progress: progress,
              pitch: pitch,
              today: data.today,
              studied: studied,
              shown: shown,
              controller: controller,
            ),
        ],
      ),
    );
  }

  Widget _headline(String value, TextStyle style) {
    final top = layout.y(_has ? 24 : 26);
    final lineHeight = style.fontSize! * style.height! * layout.textScale;
    final compact = _has ? _compactNumber : _compactTitle;
    final compactTop = layout.barCentre - lineHeight * compact / 2;
    return Positioned(
      left: 0,
      top: mix(top, compactTop, progress),
      child: Transform.scale(
        scale: mix(1, compact, progress),
        alignment: Alignment.topLeft,
        child: Text(value, maxLines: 1, style: style),
      ),
    );
  }

  List<Widget> _streakLines(
    BuildContext context,
    double numberWidth,
    String title,
    String sub,
    TextStyle subStyle,
  ) {
    final text = context.text;
    final scheme = Theme.of(context).colorScheme;
    final success = Theme.of(context).extension<NumerColors>()!.success;
    final left = mix(
      numberWidth + _numberGap,
      numberWidth * _compactNumber + 7,
      progress,
    );
    final compactTop = layout.barCentre - 10 * layout.textScale;
    return [
      Positioned(
        left: left,
        top: mix(layout.y(30), compactTop, progress),
        width: width - left,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, maxLines: 1, style: text.itemStrong),
            const SizedBox(height: 2),
            _Faded(
              opacity: homeHeaderFade(progress, 1.6),
              child: Text(
                sub,
                maxLines: 1,
                style: subStyle.copyWith(
                  color: data.hasToday ? success : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  Widget _startLine(String value, TextStyle style) => Positioned(
    left: 0,
    top: mix(layout.y(57), layout.y(48), progress),
    child: _Faded(
      opacity: homeHeaderFade(progress, 1.6),
      child: Text(value, maxLines: 1, style: style),
    ),
  );
}

class _Faded extends StatelessWidget {
  const _Faded({required this.opacity, required this.child});

  final double opacity;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: AlwaysStoppedAnimation(opacity), child: child);
}
