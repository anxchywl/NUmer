import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';

import 'data/habit_service.dart';
import 'models/habit.dart';
import 'widgets/habit_text.dart';
import 'widgets/habits_due_on.dart';

// days to look ahead for the first one, 29 february may be four years away
const _searched = 1500;

// changes to a whole habit
class HabitEditing {
  HabitEditing._(this._context, this._service, this._uid);

  // null once signed out
  static HabitEditing? of(BuildContext context) {
    final uid = context.read<AuthController>().currentUser?.uid;
    if (uid == null) return null;
    return HabitEditing._(context, context.read<HabitService>(), uid);
  }

  final BuildContext _context;
  final HabitService _service;
  final String _uid;

  AppLocalizations get _l10n => AppLocalizations.of(_context)!;

  // a habit that is not due today would seem lost without its first day
  void tellAdded(Habit habit, WeekStart weekStart) {
    if (!_context.mounted) return;
    final today = DateTime.now().startOfDay;
    final first = Iterable.generate(
      _searched,
      today.addDays,
    ).where((day) => isHabitDueOn(habit, day, weekStart)).firstOrNull;
    if (first == today) return;
    showAppMessage(
      _context,
      first == null
          ? _l10n.habitAddedNoDays
          : _l10n.habitAddedFirstOn(habitShortDay(_l10n, first)),
    );
  }

  // only habits archived by an older version can come back
  Future<void> restore(Habit habit) async {
    HapticFeedback.lightImpact();
    await _service.unarchiveHabit(_uid, habit.id);
  }

  // true after a yes, also when another device deleted it first
  Future<bool> askToRemove(Habit habit) async {
    final l10n = _l10n;
    final isConfirmed = await showNumerConfirm(
      _context,
      title: l10n.habitDeleteNamedTitle(habit.name),
      body: l10n.habitDeleteBody,
      confirmLabel: l10n.delete,
      destructive: true,
      closesSheet: true,
    );
    if (!isConfirmed || !_context.mounted) return false;
    await _service.deleteHabit(_uid, habit.id);
    return true;
  }
}
