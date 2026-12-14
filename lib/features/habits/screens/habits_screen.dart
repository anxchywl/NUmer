import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';
import 'package:numer_app/core/day_watch.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/tab_bar_clearance.dart';

import '../board/habit_board_actions.dart';
import '../board/habit_board_controller.dart';
import '../board/habit_board_view.dart';
import '../board/habit_day_strip.dart';
import '../board/habit_feed.dart';
import '../board/habit_header.dart';
import '../board/habit_hold_menu.dart';
import '../board/habit_row_drag.dart';
import '../board/habit_row_view.dart';
import '../data/habit_service.dart';
import '../habit_actions.dart';
import '../habit_dates.dart';
import '../habit_editing.dart';
import '../models/habit.dart';
import '../models/habit_progress.dart';

const _collapsedHeader = 56.0;

class HabitsScreen extends StatefulWidget {
  const HabitsScreen({super.key, this.now = DateTime.now});

  // stands still in tests
  final DateTime Function() now;

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen>
    with TickerProviderStateMixin, DayWatch {
  final _scroll = ScrollController();
  final _keys = FocusNode(debugLabel: 'habits');
  late final HabitBoardController _board;
  late final HabitRowDrag _drag;
  late final HabitFeed _feed;
  late final HabitBoardActions _actions;
  late DateTime _today = clock().startOfDay;
  late DateTime _selected = _today;
  String _uid = '';
  ScrollPosition? _tabs;

  // what a day held before it was finished, a step back returns there
  final _before = <String, double>{};

  @override
  DateTime Function() get clock => widget.now;

  @override
  void initState() {
    super.initState();
    _board = HabitBoardController(this, onReorder: _saveOrder);
    _drag = HabitRowDrag(_board, _scroll, this);
    _feed = HabitFeed(
      context.read<HabitService>(),
      context.read<SyncService>(),
      _board.setHabits,
    );
    _actions = HabitBoardActions(
      open: _open,
      edit: _edit,
      toggle: _toggle,
      finish: _finish,
      takeBack: _takeBack,
      takenBack: _takenBack,
      restore: (habit) => HabitEditing.of(context)?.restore(habit),
      remove: (habit) => HabitEditing.of(context)?.askToRemove(habit),
    );
    _board.addListener(_focusEditing);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _follow(context.watch<AuthController>().currentUser?.uid ?? '');
    final tabs = Scrollable.maybeOf(context, axis: Axis.horizontal)?.position;
    if (tabs == _tabs) return;
    _tabs?.removeListener(_onTabsMoved);
    _tabs = tabs?..addListener(_onTabsMoved);
  }

  void _follow(String uid) {
    if (uid == _uid) return;
    _uid = uid;
    _before.clear();
    _drag.cancel();
    // the rows of the account before may still be listening in this build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _board.clear();
    });
    _feed.follow(uid);
  }

  @override
  void dispose() {
    _tabs?.removeListener(_onTabsMoved);
    _feed.dispose();
    _drag.dispose();
    _board.dispose();
    _scroll.dispose();
    _keys.dispose();
    super.dispose();
  }

  // an edited list does not wait behind another tab
  void _onTabsMoved() {
    final tabs = _tabs;
    if (tabs == null || !tabs.hasPixels || !tabs.hasViewportDimension) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final left = box.localToGlobal(Offset.zero).dx;
    if (left.abs() < tabs.viewportDimension / 2) return;
    _board
      ..closeMenu()
      ..leaveEdit();
  }

  void _focusEditing() {
    if (_board.isEditing && !_keys.hasFocus) _keys.requestFocus();
  }

  // whoever looked at today keeps looking at today
  @override
  void onNewDay() => setState(() {
    final wasToday = _selected == _today;
    _today = clock().startOfDay;
    if (wasToday || !datePickerDates(_today).contains(_selected)) {
      _selected = _today;
    }
  });

  Future<void> _saveOrder(List<String> order) async {
    if (_uid.isEmpty) return;
    await context.read<HabitService>().setHabitOrder(_uid, order);
  }

  void _open(Habit habit) => showHabitDetails(context, habit, _selected);

  void _edit(Habit habit) => showEditHabitSheet(context, habit);

  void _toggle(Habit habit) => toggleHabit(context, habit, _selected);

  String _slot(Habit habit) => '${habit.id} ${dateKey(_selected)}';

  void _finish(Habit habit) {
    final amount = habit.amountOn(_selected);
    final then = habit.asOf(_selected);
    if (then.rule.isLimit) {
      return _addOne(habit, min(then.most, amount + then.step));
    }
    if (then.isMet(amount) || amount > then.targetValue) return;
    NumerFeedback.play(NumerTouch.done);
    _before[_slot(habit)] = amount;
    logHabit(context, habit, _selected, then.targetValue);
  }

  // a limit has nothing to finish, a swipe says that it happened once more
  void _addOne(Habit habit, double amount) {
    NumerFeedback.play(NumerTouch.pick);
    logHabit(context, habit, _selected, amount);
  }

  void _takeBack(Habit habit) {
    if (habit.amountOn(_selected) <= 0) return;
    NumerFeedback.play(NumerTouch.off);
    logHabit(context, habit, _selected, _takenBack(habit));
  }

  double _takenBack(Habit habit) {
    final amount = habit.amountOn(_selected);
    final then = habit.asOf(_selected);
    final isExact = then.comparator == HabitComparator.exactly;
    if (then.type == HabitType.numeric && !isExact || then.rule.isLimit) {
      return max(0, amount - then.step);
    }
    final before = _before[_slot(habit)] ?? 0;
    return then.isMet(amount) && !then.isMet(before) ? before : 0;
  }

  void _stepBack() =>
      _board.isMenuOpen ? _board.closeMenu() : _board.leaveEdit();

  @override
  Widget build(BuildContext context) {
    _board
      ..setMetrics(
        rowHeight: habitRowHeight(context),
        isReduced: MediaQuery.disableAnimationsOf(context),
      )
      ..setDay(
        _selected,
        context.select<AppState, WeekStart>((state) => state.weekStart),
      );
    return Scaffold(
      body: ListenableBuilder(
        listenable: _board,
        builder: (context, child) => PopScope(
          canPop: !_board.isEditing && !_board.isMenuOpen,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _stepBack();
          },
          child: child!,
        ),
        child: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): _stepBack,
          },
          child: Focus(
            focusNode: _keys,
            skipTraversal: true,
            child: HabitHoldMenu(
              board: _board,
              actions: _actions,
              child: LayoutBuilder(builder: _page),
            ),
          ),
        ),
      ),
    );
  }

  Widget _page(BuildContext context, BoxConstraints box) {
    final clearance = tabBarClearance(context);
    _drag
      ..topEdge = MediaQuery.paddingOf(context).top + _collapsedHeader
      ..bottomEdge = box.maxHeight - clearance;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      excludeFromSemantics: true,
      onTap: _board.leaveEdit,
      child: CustomScrollView(
        controller: _scroll,
        slivers: [
          ListenableBuilder(
            listenable: _board,
            builder: (context, _) => HabitHeader(
              isEditing: _board.isEditing,
              onAdd: () => showAddHabitSheet(context),
              onCalendar: () => showHabitCalendar(context),
              onDone: _board.leaveEdit,
            ),
          ),
          SliverToBoxAdapter(
            child: HabitDayStrip(
              today: _today,
              selected: _selected,
              onSelect: (day) => setState(() => _selected = day),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 20),
              child: HabitBoardView(
                board: _board,
                drag: _drag,
                actions: _actions,
              ),
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              excludeFromSemantics: true,
              onLongPress: _board.enterEdit,
              child: Padding(
                padding: EdgeInsets.only(bottom: clearance),
                child: _empty(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _empty() => ListenableBuilder(
    listenable: _board,
    builder: (context, _) {
      final l10n = AppLocalizations.of(context)!;
      final text = !_board.isLoaded || _board.visible.isNotEmpty
          ? null
          : _board.live.isNotEmpty
          ? l10n.habitNothingDue
          : _board.archived.isEmpty
          ? l10n.homeHabitsNone
          : null;
      return AnimatedSwitcher(
        duration: NumerMotion.of(context, NumerMotion.base),
        child: text == null
            ? const SizedBox.expand()
            : Center(
                key: ValueKey(text),
                child: Text(
                  text,
                  style: context.text.heading.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
      );
    },
  );
}
