import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../../monster/data/monster_rewards.dart';
import '../../monster/monster_avatar.dart';
import '../../monster/monster_index.dart';
import '../../monster/monster_reward_row.dart';
import '../streak/streak_badge.dart';
import '../streak/streak_figure.dart';
import '../streak/streak_level.dart';
import '../universal_avatar.dart';
import 'settings_step.dart';

const _avatarSize = 120.0;
const _stageHeight = 268.0;
const _share = 0.66;

// a moment in which the still stars stand well
const _still = 0.6;

List<String> _pieces(AppLocalizations l10n) => [
  l10n.streakPieceStar,
  l10n.streakPieceSecondStar,
  l10n.streakPieceShootingStar,
  l10n.streakPieceOrbit,
  l10n.streakPieceSecondOrbit,
  l10n.streakPieceStardust,
  l10n.streakPieceGalaxy,
  l10n.streakPieceGoldStar,
  l10n.streakPieceAllGold,
];

int _rewardAt(int from) =>
    monsterRewards.indexWhere((reward) => reward.from == from);

// every level on the user's own avatar, one to a page
class StreakLevelsStep extends StatefulWidget {
  const StreakLevelsStep({super.key});

  @override
  State<StreakLevelsStep> createState() => _StreakLevelsStepState();
}

class _StreakLevelsStepState extends State<StreakLevelsStep>
    with SingleTickerProviderStateMixin {
  final _seconds = ValueNotifier<double>(_still);
  late final Ticker _ticker = createTicker(
    (elapsed) => _seconds.value =
        _still + elapsed.inMicroseconds / Duration.microsecondsPerSecond,
  );
  late int _index = max(
    0,
    streakLevelOf(context.read<AppState>().streakCount) - 1,
  );
  late final _pages = PageController(
    initialPage: _index,
    viewportFraction: _share,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final moves = avatarsMove(context);
    if (moves == _ticker.isActive) return;
    moves ? _ticker.start() : _ticker.stop();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _pages.dispose();
    _seconds.dispose();
    super.dispose();
  }

  double get _page => _pages.hasClients && _pages.position.hasContentDimensions
      ? _pages.page ?? _index.toDouble()
      : _index.toDouble();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final streak = context.watch<AppState>().streakCount;
    return SettingsStepBody(
      title: l10n.streakLevels,
      children: [
        SizedBox(
          height: _stageHeight,
          child: PageView.builder(
            controller: _pages,
            // the stars fly past the edge of their page
            clipBehavior: Clip.none,
            itemCount: streakLevels.length,
            onPageChanged: (index) {
              NumerFeedback.play(NumerTouch.pick);
              setState(() => _index = index);
            },
            itemBuilder: (context, index) => _figure(l10n, index, streak),
          ),
        ),
        ExcludeSemantics(
          child: AnimatedSwitcher(
            duration: NumerMotion.of(context, NumerMotion.base),
            child: _words(l10n, streak),
          ),
        ),
        const SizedBox(height: NumerSpace.lg),
        _dots(context, streak),
        const SizedBox(height: NumerSpace.lg),
      ],
    );
  }

  Widget _figure(AppLocalizations l10n, int index, int streak) {
    final state = context.watch<AppState>();
    final from = streakLevels[index];
    final reward = _rewardAt(from);
    return Semantics(
      container: true,
      image: true,
      excludeSemantics: true,
      label: [
        l10n.homeHabitDays(from),
        _title(l10n, index),
        _status(l10n, from, streak),
      ].join(', '),
      child: AnimatedBuilder(
        animation: _pages,
        builder: (context, child) {
          final near = (1 - (_page - index).abs()).clamp(0.0, 1.0);
          return FadeTransition(
            opacity: AlwaysStoppedAnimation(0.35 + 0.65 * near),
            child: Transform.scale(scale: 0.62 + 0.38 * near, child: child),
          );
        },
        child: Center(
          child: StreakFigure(
            size: _avatarSize,
            seconds: _seconds,
            level: index + 1,
            filled: min(1, streak / from),
            badge: StreakBadge(count: from, level: index + 1, filled: 1),
            child: UniversalAvatar(
              name:
                  state.profileName ??
                  context.read<AuthController>().currentUser?.displayName ??
                  '',
              avatarIndex: reward < 0
                  ? state.profileAvatarIndex
                  : rewardAvatarIndex(reward),
              avatarColorValue: state.profileAvatarColorValue,
              avatarImageBytes: reward < 0 ? state.profileAvatarImage : null,
              size: _avatarSize,
              isLive: index == _index,
            ),
          ),
        ),
      ),
    );
  }

  // the new piece and the character that comes with it
  String _title(AppLocalizations l10n, int index) {
    final piece = _pieces(l10n)[index];
    final reward = _rewardAt(streakLevels[index]);
    if (reward < 0) return piece;
    return l10n.streakPieceAndCharacter(
      piece,
      rewardName(l10n, monsterRewards[reward]),
    );
  }

  String _status(AppLocalizations l10n, int from, int streak) =>
      streak >= from ? l10n.streakReached : l10n.streakDaysLeft(from - streak);

  Widget _words(AppLocalizations l10n, int streak) {
    final from = streakLevels[_index];
    final isReached = streak >= from;
    return Column(
      key: ValueKey(_index),
      spacing: NumerSpace.xs,
      children: [
        Text(
          _title(l10n, _index),
          textAlign: TextAlign.center,
          style: context.text.figureSmall,
        ),
        Text(
          _status(l10n, from, streak),
          textAlign: TextAlign.center,
          style: isReached
              ? context.text.item.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                )
              : context.text.item.copyWith(color: context.text.meta.color),
        ),
      ],
    );
  }

  // the reached ones are coloured, the wide one is on show
  Widget _dots(BuildContext context, int streak) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 6,
        children: [
          for (final (index, from) in streakLevels.indexed)
            AnimatedContainer(
              duration: NumerMotion.of(context, NumerMotion.slow),
              curve: NumerMotion.enter,
              width: index == _index ? 18 : 6,
              height: 6,
              decoration: ShapeDecoration(
                color: streak >= from
                    ? scheme.primary
                    : scheme.surfaceContainerHighest,
                shape: const StadiumBorder(),
              ),
            ),
        ],
      ),
    );
  }
}
