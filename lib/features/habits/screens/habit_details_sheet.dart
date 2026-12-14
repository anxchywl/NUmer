import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';
import 'package:numer_app/core/day_watch.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../board/habit_feed.dart';
import '../create/habit_sheet_frame.dart';
import '../data/habit_service.dart';
import '../details/habit_day_card.dart';
import '../details/habit_week_card.dart';
import '../habit_actions.dart';
import '../habit_dates.dart';
import '../models/habit.dart';
import '../models/habit_progress.dart';
import '../widgets/habit_text.dart';
import 'edit_habit_sheet.dart';

class HabitDetailsSheet extends StatefulWidget {
  const HabitDetailsSheet({
    super.key,
    required this.habit,
    required this.day,
    this.now = DateTime.now,
  });

  final Habit habit;
  final DateTime day;
  final DateTime Function() now;

  @override
  State<HabitDetailsSheet> createState() => _HabitDetailsSheetState();
}

class _HabitDetailsSheetState extends State<HabitDetailsSheet> with DayWatch {
  late final HabitFeed _feed;
  late Habit _habit = widget.habit;
  late DateTime _today = clock().startOfDay;

  // shown at once while quick taps are still being written
  double? _amount;
  int _writes = 0;
  bool _isEditing = false;

  @override
  DateTime Function() get clock => widget.now;

  @override
  void initState() {
    super.initState();
    _feed = HabitFeed(
      context.read<HabitService>(),
      context.read<SyncService>(),
      _onHabits,
    )..follow(context.read<AuthController>().currentUser?.uid ?? '');
  }

  @override
  void dispose() {
    _feed.dispose();
    super.dispose();
  }

  @override
  void onNewDay() => setState(() => _today = clock().startOfDay);

  void _onHabits(List<Habit> live, List<Habit> archived) {
    if (!mounted) return;
    final found = [
      ...live,
      ...archived,
    ].where((habit) => habit.id == _habit.id).firstOrNull;
    // deleted here or on another device
    if (found == null) return _close();
    setState(() {
      _habit = found;
      if (_writes == 0) _amount = null;
    });
  }

  void _close() {
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return;
    Navigator.of(context).removeRoute(route);
  }

  Future<void> _log(double amount) async {
    setState(() {
      _amount = amount;
      _writes++;
    });
    await logHabit(context, _habit, widget.day, amount);
    _writes--;
  }

  void _onRing() {
    if (_habit.asOf(widget.day).type != HabitType.yesNo) {
      toggleHabit(context, _habit, widget.day);
      return;
    }
    NumerFeedback.play(_shown > 0 ? NumerTouch.off : NumerTouch.done);
    _log(_shown > 0 ? 0 : 1);
  }

  void _edit(bool isEditing) => setState(() => _isEditing = isEditing);

  double get _shown => _amount ?? _habit.amountOn(widget.day);

  @override
  Widget build(BuildContext context) => NumerSheetStepsScope(
    onBack: null,
    child: NumerStepMorph(
      child: _isEditing
          ? EditHabitSheet(
              key: const ValueKey('edit'),
              habit: _habit,
              onBack: () => _edit(false),
            )
          : KeyedSubtree(
              key: const ValueKey('details'),
              child: _details(context),
            ),
    ),
  );

  Widget _details(BuildContext context) {
    final weekStart = context.select<AppState, WeekStart>(
      (state) => state.weekStart,
    );
    final day = widget.day.startOfDay;
    const gap = SizedBox(height: 14);
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const HabitGrabber(),
          const SizedBox(height: NumerSpace.sm),
          Flexible(
            child: NumerSheetScroll(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  habitSheetSide,
                  0,
                  habitSheetSide,
                  NumerSpace.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _title(context),
                    gap,
                    _dayCard(context, day),
                    gap,
                    HabitWeekCard(
                      habit: _habit,
                      today: _today,
                      shown: day,
                      weekStart: weekStart,
                      onDay: _onWeekDay,
                    ),
                    const SizedBox(height: NumerSpace.md),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onWeekDay(DateTime day) =>
      day == widget.day.startOfDay && _habit.asOf(day).type == HabitType.yesNo
      ? _onRing()
      : toggleHabit(context, _habit, day);

  Widget _dayCard(BuildContext context, DateTime day) {
    final l10n = AppLocalizations.of(context)!;
    final amount = _shown;
    final isScheduled = _habit.isScheduledFor(day);
    return HabitDayCard(
      habit: _habit.asOf(day),
      amount: amount,
      // the shown amount may be ahead of the stored one
      isDone: _habit
          .copyWith(last7: {dateKey(day): amount})
          .isDoneOn(day, today: _today),
      dayName: day == _today ? l10n.habitStateToday : habitShortDay(l10n, day),
      isScheduled: isScheduled,
      canLog: !day.isAfter(_today) && (isScheduled || amount > 0),
      onAmount: _log,
      onRing: _onRing,
    );
  }

  Widget _title(BuildContext context) => Row(
    children: [
      // as wide as the icon, so the name is centred on the sheet
      const SizedBox(width: 48),
      Expanded(
        child: Semantics(
          header: true,
          child: Text(
            _habit.name,
            textAlign: TextAlign.center,
            style: context.text.figure,
          ),
        ),
      ),
      HabitEdgeIcon(
        isEnd: true,
        inset: NumerSpace.md,
        child: NumerIconAction(
          tooltip: AppLocalizations.of(context)!.edit,
          onPressed: () => _edit(true),
          icon: Icon(
            Icons.edit_outlined,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    ],
  );
}
