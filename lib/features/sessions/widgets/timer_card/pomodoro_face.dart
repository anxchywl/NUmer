import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../../models/active_session_info.dart';
import '../../models/session_clock.dart';
import '../session_tick.dart';
import 'session_clock_text.dart';

const int _rounds = 4;
const Size _mark = Size(24, 8);
const double _target = 48;

class PomodoroFace extends StatelessWidget {
  const PomodoroFace({
    super.key,
    required this.courseId,
    required this.isActive,
  });

  final String courseId;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final l10n = AppLocalizations.of(context)!;
    final isPaused = state.pomodoroPaused[courseId] ?? false;
    final total = state.pomodoroPhaseDurationFor(courseId).inSeconds;
    return Column(
      children: [
        _phase(context, state, isPaused),
        const SizedBox(height: NumerSpace.md),
        SessionTick(
          elapsed: () => state.currentPomodoroElapsed(courseId),
          runs: isActive && !isPaused,
          builder: (context, seconds) {
            final spent = seconds.clamp(0, total);
            return SessionClockText(
              seconds: total - spent,
              isPaused: isPaused,
              caption: l10n.sessionSpent(
                clockText(spent),
                lengthText(l10n, total),
              ),
            );
          },
        ),
        const SizedBox(height: NumerSpace.sm),
        _progress(context, state),
      ],
    );
  }

  Widget _phase(BuildContext context, AppState state, bool isPaused) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final phase = pomodoroPhaseLabel(
      l10n,
      state.pomodoroPhase[courseId] ?? PomodoroPhase.work,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isActive ? scheme.primaryContainer : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(NumerRadius.full),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: NumerSpace.md,
          vertical: NumerSpace.xs,
        ),
        child: Text(
          isPaused ? '$phase, ${l10n.paused}' : phase,
          style: context.text.labelStrong.copyWith(
            color: isActive ? scheme.onPrimaryContainer : scheme.onSurface,
          ),
        ),
      ),
    );
  }

  Widget _progress(BuildContext context, AppState state) {
    final scheme = Theme.of(context).colorScheme;
    // the count starts over with the long break, which is the reward for all four
    final done = state.pomodoroPhase[courseId] == PomodoroPhase.longBreak
        ? _rounds
        : state.pomodoroCompletedWorkFor(courseId);
    final rounds = AppLocalizations.of(context)!.completedPomodoros(done);
    // a break puts its button where the count was, so the height stays
    final isOnBreak = isActive && state.pomodoroIsOnBreak(courseId);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _target),
      child: Wrap(
        alignment: WrapAlignment.center,
        runAlignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: NumerSpace.md,
        runSpacing: NumerSpace.xs,
        children: [
          Semantics(
            label: isOnBreak ? rounds : null,
            child: _marks(scheme, done),
          ),
          if (isOnBreak)
            _SkipBreak(onTap: () => state.skipPomodoroBreak(courseId))
          else
            Text(
              rounds,
              style: context.text.label.copyWith(fontWeight: FontWeight.w400),
            ),
        ],
      ),
    );
  }

  Widget _marks(ColorScheme scheme, int done) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: NumerSpace.xs,
    children: [
      for (var round = 0; round < _rounds; round++)
        AnimatedContainer(
          duration: NumerMotion.slow,
          width: _mark.width,
          height: _mark.height,
          decoration: BoxDecoration(
            color: round < done ? scheme.primary : scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(NumerRadius.full),
          ),
        ),
    ],
  );
}

class _SkipBreak extends StatelessWidget {
  const _SkipBreak({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return NumerPressable(
      onTap: onTap,
      child: SizedBox(
        height: _target,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: NumerSpace.sm,
          children: [
            Icon(Icons.skip_next_rounded, color: color),
            Flexible(
              child: Text(
                AppLocalizations.of(context)!.skipBreak,
                style: context.text.itemStrong.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
