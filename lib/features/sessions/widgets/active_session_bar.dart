import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/spring_value.dart';

import '../models/active_session_info.dart';
import '../models/session_clock.dart';
import '../models/session_limits.dart';
import '../models/timer_plan.dart';
import '../session_actions.dart';
import 'session_tick.dart';

const double _sideInset = 18;
const double _below = 18;
const double _height = 68;
const double _dot = 24;
const double _dotFromWidth = 280;
const double _button = 44;
// the button takes taps a little around what it draws
const double _buttonTarget = 48;
const double _inset = (_height - _buttonTarget) / 2;

typedef _Session = ({String kind, String id});

// the running session on a tab, no height at all without one
class ActiveSessionBar extends StatefulWidget {
  const ActiveSessionBar({super.key, this.onOpen, this.sideInset = _sideInset});

  final void Function(BuildContext context, Course course)? onOpen;
  final double sideInset;

  @override
  State<ActiveSessionBar> createState() => _ActiveSessionBarState();
}

class _ActiveSessionBarState extends State<ActiveSessionBar> {
  // stays while the bar folds away
  _Session? _shown;
  Course? _course;
  bool _isRunning = false;
  int? _planned;
  bool _knowsPlan = false;
  String _line = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = context.watch<AppState>();
    final session = activeSessionInfo(state);
    final isNew = session != null && (!_isRunning || session != _shown);
    _isRunning = session != null;
    if (session == null) return;
    _shown = session;
    _course = courseOfSession(state, session.id);
    if (isNew) _loadPlan(session);
  }

  Future<void> _loadPlan(_Session session) async {
    _planned = null;
    _knowsPlan = session.kind != 'timer';
    if (_knowsPlan) return;
    final planned = await TimerPlan.load(session.id);
    if (!mounted || _shown != session) return;
    setState(() {
      _planned = planned;
      _knowsPlan = true;
    });
  }

  @override
  Widget build(BuildContext context) => SpringValue(
    value: _isRunning ? 1 : 0,
    spring: NumerSpring.reflow,
    builder: (context, shown) {
      final session = _shown;
      if (session == null || (shown <= 0 && !_isRunning)) {
        return const SizedBox.shrink();
      }
      return ClipRect(
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: shown.clamp(0, 1),
          child: FadeTransition(
            opacity: AlwaysStoppedAnimation(shown.clamp(0, 1)),
            child: IgnorePointer(
              ignoring: !_isRunning,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  widget.sideInset,
                  0,
                  widget.sideInset,
                  _below,
                ),
                child: _block(context, session),
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _block(BuildContext context, _Session session) {
    final scheme = Theme.of(context).colorScheme;
    final course = _course;
    final open = widget.onOpen;
    final block = Container(
      constraints: const BoxConstraints(minHeight: _height),
      padding: const EdgeInsets.fromLTRB(
        NumerSpace.lg,
        _inset,
        NumerSpace.md,
        _inset,
      ),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(NumerRadius.tile),
      ),
      child: Row(
        spacing: NumerSpace.md,
        children: [
          if (_hasRoomForDot(context))
            Container(
              width: _dot,
              height: _dot,
              decoration: BoxDecoration(
                color: course?.color ?? scheme.onSurfaceVariant,
                shape: BoxShape.circle,
              ),
            ),
          Expanded(child: _texts(context, session)),
          _StopButton(session: session),
        ],
      ),
    );
    if (open == null || course == null) return block;
    return NumerPressable(
      style: NumerPressStyle.tile,
      onTap: () => open(context, course),
      child: block,
    );
  }

  // large text on a small phone needs the width for whole words
  bool _hasRoomForDot(BuildContext context) =>
      MediaQuery.sizeOf(context).width >=
      MediaQuery.textScalerOf(context).scale(_dotFromWidth);

  Widget _texts(BuildContext context, _Session session) {
    final color = Theme.of(context).colorScheme.onPrimaryContainer;
    final state = context.read<AppState>();
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _course?.name ?? l10n.unknownCourse,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.itemStrong.copyWith(color: color),
        ),
        SessionTick(
          elapsed: _isRunning ? () => _elapsed(state, session) : null,
          runs: state.pomodoroPaused[session.id] != true,
          builder: (context, seconds) {
            // a stopped session has nothing left to read
            if (_isRunning) _line = _lineOf(l10n, state, session, seconds);
            return Text(
              _line,
              style: context.text.label.copyWith(color: color),
            );
          },
        ),
      ],
    );
  }

  Duration _elapsed(AppState state, _Session session) => switch (session.kind) {
    'timer' => state.currentElapsedTimer(session.id),
    'stopwatch' => state.currentElapsedStopwatch(session.id),
    _ => state.currentPomodoroElapsed(session.id),
  };

  String _lineOf(
    AppLocalizations l10n,
    AppState state,
    _Session session,
    int seconds,
  ) {
    String left(String name, int total) =>
        l10n.sessionClockLeft(name, clockText(total - seconds.clamp(0, total)));

    switch (session.kind) {
      case 'timer':
        final planned = _planned;
        if (planned != null) return left(l10n.timerTab, planned);
        if (!_knowsPlan) return l10n.timerTab;
        return l10n.sessionClock(l10n.timerTab, clockText(seconds));
      case 'stopwatch':
        final spent = seconds.clamp(0, kMaxSessionSeconds);
        return l10n.sessionClock(l10n.stopwatchTab, clockText(spent));
      default:
        final phase = state.pomodoroPhase[session.id] ?? PomodoroPhase.work;
        final line = left(
          pomodoroPhaseLabel(l10n, phase),
          state.pomodoroPhaseDurationFor(session.id).inSeconds,
        );
        final isPaused = state.pomodoroPaused[session.id] ?? false;
        return isPaused ? '$line, ${l10n.paused}' : line;
    }
  }
}

class _StopButton extends StatelessWidget {
  const _StopButton({required this.session});

  final _Session session;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return NumerPressable(
      onTap: () => finishSession(context, id: session.id, kind: session.kind),
      child: Container(
        height: _button,
        margin: const EdgeInsets.symmetric(
          vertical: (_buttonTarget - _button) / 2,
        ),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: scheme.primary,
          borderRadius: BorderRadius.circular(NumerRadius.full),
        ),
        child: Text(switch (session.kind) {
          'timer' => l10n.done,
          'stopwatch' => l10n.stop,
          _ => l10n.pomodoroReset,
        }, style: context.text.itemStrong.copyWith(color: scheme.onPrimary)),
      ),
    );
  }
}
