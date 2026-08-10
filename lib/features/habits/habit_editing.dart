import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';

import 'data/habit_service.dart';
import 'models/habit.dart';
import 'widgets/habit_confirm.dart';
import 'widgets/habit_text.dart';
import 'widgets/habits_due_on.dart';

// days to look ahead for the first one, 29 february may be four years away
const _searched = 1500;

enum _Removal { archive, delete }

// changes to a whole habit, each can be taken back from its message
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

  void _tell(String message, Future<void> Function() undo) {
    if (!_context.mounted) return;
    ScaffoldMessenger.of(_context).hideCurrentSnackBar();
    showAppMessage(
      _context,
      message,
      actionLabel: _l10n.habitUndo,
      onAction: undo,
    );
  }

  // a habit that starts later would seem lost without its first day
  void tellAdded(Habit habit, WeekStart weekStart) {
    if (!_context.mounted) return;
    final today = DateTime.now().startOfDay;
    final first = Iterable.generate(
      _searched,
      today.addDays,
    ).where((day) => isHabitDueOn(habit, day, weekStart)).firstOrNull;
    _tell(switch (first) {
      null => _l10n.habitAddedNoDays,
      _ when first == today => _l10n.habitAdded(habit.name),
      _ => _l10n.habitAddedFirstOn(habitShortDay(_l10n, first)),
    }, () => _service.deleteHabit(_uid, habit.id));
  }

  Future<void> archive(Habit habit) async {
    HapticFeedback.lightImpact();
    await _service.archiveHabit(_uid, habit.id);
    _tell(
      _l10n.habitWasArchived(habit.name),
      () => _service.unarchiveHabit(_uid, habit.id),
    );
  }

  Future<void> restore(Habit habit) async {
    HapticFeedback.lightImpact();
    await _service.unarchiveHabit(_uid, habit.id);
    _tell(
      _l10n.habitWasRestored(habit.name),
      () => _service.archiveHabit(_uid, habit.id),
    );
  }

  // true once the habit left the list, archived or deleted
  Future<bool> askToRemove(Habit habit) async {
    final l10n = _l10n;
    final answer = await showHabitConfirm<_Removal>(
      _context,
      title: l10n.habitDeleteNamedTitle(habit.name),
      body: habit.archived
          ? l10n.habitDeleteArchivedBody
          : l10n.habitDeleteBody,
      answers: [
        if (!habit.archived)
          (
            label: l10n.habitArchive,
            value: _Removal.archive,
            tone: HabitAnswerTone.main,
          ),
        (
          label: l10n.delete,
          value: _Removal.delete,
          tone: HabitAnswerTone.danger,
        ),
      ],
    );
    if (answer == null || !_context.mounted) return false;
    if (answer == _Removal.archive) {
      await archive(habit);
      return true;
    }
    final message = l10n.habitWasDeleted(habit.name);
    final backup = await _service.deleteHabit(_uid, habit.id);
    if (backup == null) return false;
    _tell(message, () => _service.restoreHabit(_uid, habit.id, backup));
    return true;
  }

  // true once the history is gone
  Future<bool> askToReset(Habit habit) async {
    final l10n = _l10n;
    final answer = await showHabitConfirm<bool>(
      _context,
      title: l10n.habitResetProgressConfirmTitle,
      body: l10n.habitResetProgressConfirmMessage,
      answers: [
        (
          label: l10n.habitResetProgressAction,
          value: true,
          tone: HabitAnswerTone.danger,
        ),
      ],
    );
    if (answer != true || !_context.mounted) return false;
    final backup = await _service.resetHabitProgress(_uid, habit.id);
    if (backup == null) return false;
    _tell(
      l10n.habitWasReset(habit.name),
      () => _service.restoreHabit(_uid, habit.id, backup),
    );
    return true;
  }
}
