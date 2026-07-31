import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/sync_service.dart';
import 'package:numer_app/core/day_watch.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../board/habit_feed.dart';
import '../create/habit_category_choices.dart';
import '../create/habit_form_parts.dart';
import '../create/habit_sheet_frame.dart';
import '../data/habit_service.dart';
import '../details/habit_day_card.dart';
import '../details/habit_fact_row.dart';
import '../details/habit_week_card.dart';
import '../habit_actions.dart';
import '../habit_editing.dart';
import '../models/habit.dart';
import '../models/habit_progress.dart';
import '../widgets/habit_text.dart';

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
    if (_habit.type != HabitType.yesNo) {
      toggleHabit(context, _habit, widget.day);
      return;
    }
    HapticFeedback.lightImpact();
    _log(_shown > 0 ? 0 : 1);
  }

  double get _shown => _amount ?? _habit.amountOn(widget.day);

  // the message with undo belongs to the page below, so the sheet leaves first
  void _leaveFor(void Function(BuildContext page) action) {
    final page = Navigator.of(context).context;
    Navigator.of(context).pop();
    action(page);
  }

  @override
  Widget build(BuildContext context) {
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
          const HabitSheetDone(),
          Flexible(
            child: HabitSheetScroll(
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
                    const SizedBox(height: NumerSpace.xl),
                    HabitFactRow(
                      habit: _habit,
                      today: _today,
                      mondayFirst: weekStart == WeekStart.monday,
                    ),
                    const SizedBox(height: NumerSpace.md),
                    _actions(context),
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
      day == widget.day.startOfDay && _habit.type == HabitType.yesNo
      ? _onRing()
      : toggleHabit(context, _habit, day);

  Widget _dayCard(BuildContext context, DateTime day) {
    final l10n = AppLocalizations.of(context)!;
    final amount = _shown;
    final isScheduled = _habit.isScheduledFor(day);
    return HabitDayCard(
      habit: _habit,
      amount: amount,
      dayName: day == _today ? l10n.habitStateToday : habitShortDay(l10n, day),
      isScheduled: isScheduled,
      canLog: !day.isAfter(_today) && (isScheduled || amount > 0),
      onAmount: _log,
      onRing: _onRing,
    );
  }

  Widget _title(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final about = [
      habitCategoryName(l10n, _habit.category),
      ?habitLimit(l10n, _habit),
      lowerFirst(habitRule(l10n, _habit)),
    ].where((part) => part.isNotEmpty).join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(_habit.name, style: context.text.figure),
        ),
        const SizedBox(height: 2),
        Row(
          children: [
            HabitDot(_habit.color),
            const SizedBox(width: NumerSpace.sm),
            Expanded(
              child: Text(
                about,
                style: context.text.item.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _actions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        _action(
          l10n.edit,
          scheme.primary,
          () => _leaveFor((page) => showEditHabitSheet(page, _habit)),
        ),
        _action(
          _habit.archived ? l10n.habitRestore : l10n.habitArchive,
          scheme.primary,
          () => _leaveFor((page) {
            final editing = HabitEditing.of(page);
            _habit.archived
                ? editing?.restore(_habit)
                : editing?.archive(_habit);
          }),
        ),
        _action(
          l10n.delete,
          scheme.error,
          () => _leaveFor((page) => HabitEditing.of(page)?.askToRemove(_habit)),
        ),
      ],
    );
  }

  Widget _action(String label, Color color, VoidCallback onTap) => Expanded(
    child: NumerPressable(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: context.text.itemStrong.copyWith(color: color),
            ),
          ),
        ),
      ),
    ),
  );
}
