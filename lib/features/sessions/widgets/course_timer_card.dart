import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/mode_switch.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';
import 'package:numer_app/shared/widgets/spring_size.dart';

import '../models/active_session_info.dart';
import '../models/session_clock.dart';
import '../models/session_limits.dart';
import '../models/timer_plan.dart';
import '../session_actions.dart';
import 'session_button.dart';
import 'session_tick.dart';
import 'timer_card/pomodoro_face.dart';
import 'timer_card/session_clock_text.dart';
import 'timer_card/time_fields.dart';

enum _Mode { timer, stopwatch, pomodoro }

// air above and below what changes between the switch and the buttons
const _faceInset = {
  _Mode.timer: NumerSpace.md,
  _Mode.stopwatch: 20.0,
  _Mode.pomodoro: NumerSpace.md,
};

// the timer, stopwatch and pomodoro of one course, as a block on its page
class CourseTimerCard extends StatefulWidget {
  const CourseTimerCard({super.key, required this.course});

  final Course course;

  @override
  State<CourseTimerCard> createState() => _CourseTimerCardState();
}

class _CourseTimerCardState extends State<CourseTimerCard>
    with WidgetsBindingObserver {
  final _entry = TimeEntry();
  final _focus = NumerSheetFocusMode();
  _Mode _mode = _Mode.timer;
  int? _planned;

  String get _id => widget.course.id;

  _Mode? _runningIn(AppState state) {
    final info = activeSessionInfo(state);
    return info?.id == _id ? _Mode.values.byName(info!.kind) : null;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final running = _runningIn(context.read<AppState>());
    _mode = running ?? _Mode.timer;
    if (running == _Mode.timer) unawaited(_loadPlan());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _focus.dispose();
    _entry.dispose();
    super.dispose();
  }

  // the scaffold of the page takes the insets away from MediaQuery
  @override
  void didChangeMetrics() {
    final isUp = View.of(context).viewInsets.bottom > 0;
    setState(() => _focus.setKeyboardVisible(isUp));
  }

  Future<void> _loadPlan() async {
    final planned = await TimerPlan.load(_id);
    if (!mounted || planned == null) return;
    setState(() {
      _planned = planned;
      if (_entry.isEmpty) _entry.fill(planned);
    });
  }

  Future<void> _select(int index) async {
    final next = _Mode.values[index];
    if (next == _mode) return;
    final state = context.read<AppState>();
    if (_runningIn(state) == _Mode.pomodoro) {
      final l10n = AppLocalizations.of(context)!;
      final leaves = await showNumerConfirm(
        context,
        title: l10n.leavePomodoroTitle,
        body: l10n.leavePomodoroMessage,
        confirmLabel: l10n.pomodoroReset,
        destructive: true,
      );
      if (!leaves || !mounted) return;
      await _finish(_Mode.pomodoro);
      if (!mounted) return;
    }
    _focus.release();
    setState(() => _mode = next);
  }

  Future<void> _start() async {
    _focus.release();
    if (isSavingSession) await sessionSaved();
    if (!mounted || refusesSecondSession(context)) return;
    final state = context.read<AppState>();
    switch (_mode) {
      case _Mode.timer:
        await _startTimer(state);
      case _Mode.stopwatch:
        state.startStopwatch(_id);
      case _Mode.pomodoro:
        state.startPomodoro(_id);
    }
  }

  Future<void> _startTimer(AppState state) async {
    final l10n = AppLocalizations.of(context)!;
    final asked = _entry.seconds;
    if (asked == 0) {
      showAppMessage(context, l10n.enterTimeFirst, isError: true);
      return;
    }
    final planned = asked.clamp(0, kMaxSessionSeconds);
    if (asked > planned) {
      showAppMessage(context, l10n.maxTimeCapped);
      _entry.fill(planned);
    }
    setState(() => _planned = planned);
    // the notification of the timer reads it as soon as it starts
    await TimerPlan.save(_id, planned);
    state.startTimer(_id);
  }

  Future<void> _finish(_Mode mode) =>
      finishSession(context, id: _id, kind: mode.name);

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isActive = _runningIn(state) == _mode;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(NumerRadius.tile),
      ),
      child: Padding(
        padding: const EdgeInsets.all(NumerSpace.lg),
        child: ListenableBuilder(
          listenable: _focus,
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NumerFocusFold(hidden: _focus.isTyping, child: _switch(context)),
              SpringSize(child: _faces(state, isActive)),
              _actions(state, isActive),
            ],
          ),
        ),
      ),
    );
  }

  Widget _switch(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ModeSwitch(
      labels: [l10n.timerTab, l10n.stopwatchTab, l10n.pomodoroTab],
      selected: _mode.index,
      onSelect: _select,
    );
  }

  Widget _faces(AppState state, bool isActive) => AnimatedSwitcher(
    duration: NumerMotion.base,
    // the old face stays out of the layout, so the height follows the new one
    layoutBuilder: (current, previous) => Stack(
      children: [
        for (final child in previous)
          Positioned(top: 0, left: 0, right: 0, child: child),
        ?current,
      ],
    ),
    child: Padding(
      key: ValueKey(_mode),
      padding: EdgeInsets.symmetric(
        vertical: _focus.isTyping ? 0 : _faceInset[_mode]!,
      ),
      child: SizedBox(
        width: double.infinity,
        child: switch (_mode) {
          _Mode.timer => _timer(state, isActive),
          _Mode.stopwatch => _stopwatch(state, isActive),
          _Mode.pomodoro => PomodoroFace(courseId: _id, isActive: isActive),
        },
      ),
    ),
  );

  Widget _timer(AppState state, bool isActive) {
    final l10n = AppLocalizations.of(context)!;
    final planned = _planned ?? kMaxSessionSeconds;
    return Column(
      children: [
        TimeFields(
          entry: _entry,
          focus: _focus,
          enabled: !isActive,
          onChanged: () => setState(() {}),
        ),
        NumerFocusFold(
          hidden: _focus.isTyping,
          animateSize: false,
          child: Padding(
            padding: const EdgeInsets.only(top: NumerSpace.sm),
            child: SessionTick(
              elapsed: () => state.currentElapsedTimer(_id),
              runs: isActive,
              builder: (context, seconds) => SessionClockText(
                seconds: isActive
                    ? planned - seconds.clamp(0, planned)
                    : _entry.seconds.clamp(0, kMaxSessionSeconds),
                caption: isActive
                    ? l10n.sessionLeftOf(lengthText(l10n, planned))
                    : l10n.maxTime,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _stopwatch(AppState state, bool isActive) => SessionTick(
    elapsed: () => state.currentElapsedStopwatch(_id),
    runs: isActive,
    builder: (context, seconds) => SessionClockText(
      seconds: seconds.clamp(0, kMaxSessionSeconds),
      caption: AppLocalizations.of(context)!.maxTime,
    ),
  );

  Widget _actions(AppState state, bool isActive) {
    final l10n = AppLocalizations.of(context)!;
    final Widget buttons;
    if (_focus.isTyping) {
      buttons = Padding(
        padding: const EdgeInsets.only(top: NumerSpace.md),
        child: SessionButton(label: l10n.focusDone, onTap: _focus.release),
      );
    } else {
      buttons = Row(
        spacing: NumerSpace.sm,
        children: [
          for (final button in _pair(state, isActive)) Expanded(child: button),
        ],
      );
    }
    return AnimatedSwitcher(
      duration: NumerFocusFold.durationOf(context),
      child: KeyedSubtree(key: ValueKey(_focus.isTyping), child: buttons),
    );
  }

  List<Widget> _pair(AppState state, bool isActive) {
    final l10n = AppLocalizations.of(context)!;
    final isPomodoro = _mode == _Mode.pomodoro;
    final isPaused = isPomodoro && (state.pomodoroPaused[_id] ?? false);
    final pauses = isPomodoro && isActive && !isPaused;
    final VoidCallback? first = switch (isActive) {
      false => _start,
      true when pauses => () => state.pausePomodoro(_id),
      true when isPaused => () => state.resumePomodoro(_id),
      true => null,
    };
    return [
      SessionButton(
        label: pauses
            ? l10n.pause
            : isPaused
            ? l10n.resume
            : l10n.start,
        icon: pauses ? Icons.pause_rounded : Icons.play_arrow_rounded,
        solid: !isActive || isPaused,
        onTap: first,
      ),
      SessionButton(
        label: isPomodoro ? l10n.pomodoroReset : l10n.done,
        icon: isPomodoro ? Icons.stop_rounded : Icons.check_rounded,
        solid: isActive && !isPaused,
        onTap: isActive ? () => _finish(_mode) : null,
      ),
    ];
  }
}
