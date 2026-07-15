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
const int _step = 5;
const double _target = 44;
const double _stepper = 32;
const double _stepperIcon = 18;
const double _disabled = 0.4;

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
        const SizedBox(height: NumerSpace.xs),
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
        const SizedBox(height: NumerSpace.md),
        _progress(context, state),
        const SizedBox(height: NumerSpace.xs),
        if (isActive)
          _SkipBreak(
            onTap: state.pomodoroIsOnBreak(courseId)
                ? () => state.skipPomodoroBreak(courseId)
                : null,
          )
        else
          _LongBreak(courseId: courseId),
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
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: NumerSpace.md,
      runSpacing: NumerSpace.xs,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: NumerSpace.xs,
          children: [
            for (var round = 0; round < _rounds; round++)
              AnimatedContainer(
                duration: NumerMotion.slow,
                width: _mark.width,
                height: _mark.height,
                decoration: BoxDecoration(
                  color: round < done
                      ? scheme.primary
                      : scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(NumerRadius.full),
                ),
              ),
          ],
        ),
        Text(
          AppLocalizations.of(context)!.completedPomodoros(done),
          style: context.text.label.copyWith(fontWeight: FontWeight.w400),
        ),
      ],
    );
  }
}

class _SkipBreak extends StatelessWidget {
  const _SkipBreak({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return NumerPressable(
      onTap: onTap,
      child: AnimatedOpacity(
        duration: NumerMotion.fast,
        opacity: onTap == null ? _disabled : 1,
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
      ),
    );
  }
}

class _LongBreak extends StatelessWidget {
  const _LongBreak({required this.courseId});

  final String courseId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final l10n = AppLocalizations.of(context)!;
    final minutes = state.pomodoroLongBreakMinutesFor(courseId);
    VoidCallback? change(int by) {
      final next = (minutes + by).clamp(
        AppState.pomodoroLongBreakMinMinutes,
        AppState.pomodoroLongBreakMaxMinutes,
      );
      if (next == minutes) return null;
      return () => state.setPomodoroLongBreakMinutes(courseId, next);
    }

    return Row(
      children: [
        Expanded(child: Text(l10n.longBreak, style: context.text.itemStrong)),
        _StepButton(
          icon: Icons.remove_rounded,
          label: l10n.longBreakShorter,
          onTap: change(-_step),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 64),
          child: Text(
            l10n.durationMinutes(minutes),
            textAlign: TextAlign.center,
            style: context.text.itemStrong,
          ),
        ),
        _StepButton(
          icon: Icons.add_rounded,
          label: l10n.longBreakLonger,
          onTap: change(_step),
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return NumerPressable(
      onTap: onTap,
      semanticLabel: label,
      child: SizedBox.square(
        dimension: _target,
        child: Center(
          child: AnimatedOpacity(
            duration: NumerMotion.fast,
            opacity: onTap == null ? _disabled : 1,
            child: Container(
              width: _stepper,
              height: _stepper,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: _stepperIcon, color: scheme.onSurface),
            ),
          ),
        ),
      ),
    );
  }
}
