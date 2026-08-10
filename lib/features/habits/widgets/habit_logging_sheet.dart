import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/storage.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/mode_switch.dart';

import '../create/habit_form.dart';
import '../create/habit_form_parts.dart';
import '../create/habit_sheet_frame.dart';
import '../create/habit_time_boxes.dart';
import '../data/habit_service.dart';
import '../habit_actions.dart';
import '../habit_dates.dart';
import '../models/habit.dart';
import 'habit_log_progress.dart';
import 'habit_text.dart';

enum LoggingMode { set, add }

class HabitLoggingSheet extends StatefulWidget {
  const HabitLoggingSheet({
    super.key,
    required this.habit,
    required this.date,
    this.initialValue,
    required this.userId,
  });

  final Habit habit;
  final DateTime date;
  final double? initialValue;
  final String userId;

  @override
  State<HabitLoggingSheet> createState() => _HabitLoggingSheetState();
}

class _HabitLoggingSheetState extends State<HabitLoggingSheet> {
  final _focus = NumerSheetFocusMode();
  late final TextEditingController _number;
  late final StreamSubscription<void> _updates;
  LoggingMode _mode = LoggingMode.set;
  Map<String, int> _studied = const {};

  // what the day holds and what this sheet would write or add
  late double _logged = widget.initialValue ?? 0;
  late double _value = _isLocked ? widget.habit.targetValue : _logged;
  bool _isTouched = false;
  bool _isSaving = false;

  Habit get _habit => widget.habit;
  bool get _isNumeric => _habit.type == HabitType.numeric;

  // an exact goal is met or not, there is nothing to choose
  bool get _isLocked => _habit.comparator == HabitComparator.exactly;

  double get _most {
    if (_habit.comparator == HabitComparator.lessThan) {
      // a day that passed its limit keeps what it holds
      return max(_habit.targetValue, _logged);
    }
    return _isNumeric ? maxHabitTarget : maxHabitSeconds;
  }

  double _clamp(double value) =>
      value.isFinite ? value.clamp(0.0, _most).toDouble() : 0;

  // sessions stay counted whatever is set
  double get _total => max(
    _clamp(_mode == LoggingMode.set ? _value : _logged + _value),
    _studied.values.fold(0, (sum, seconds) => sum + seconds),
  );

  @override
  void initState() {
    super.initState();
    _number = TextEditingController(text: _written);
    _number.addListener(_onTyped);
    _refresh();
    // a session may end while the sheet is open
    _updates = context.read<HabitService>().historyUpdates.listen(
      (_) => _refresh(),
    );
  }

  @override
  void dispose() {
    _updates.cancel();
    _number.dispose();
    _focus.dispose();
    super.dispose();
  }

  String get _written => _value == _value.roundToDouble()
      ? '${_value.round()}'
      : _value.toStringAsFixed(1);

  void _onTyped() {
    final value = _clamp(double.tryParse(_number.text) ?? 0);
    if (_number.text == _written && value == _value) return;
    setState(() {
      _isTouched = true;
      _value = value;
    });
  }

  void _setValue(double value) {
    setState(() {
      _isTouched = true;
      _value = _clamp(value);
    });
    if (_isNumeric) _number.text = _written;
  }

  // the stored day is newer than what the page showed when it opened the sheet
  Future<void> _refresh() async {
    try {
      await _readDay();
    } on StateError {
      // signed out while it was read, the storage of the account is closed
    }
  }

  Future<void> _readDay() async {
    final key = dateKey(widget.date);
    final entry = Storage.getHabitHistoryFromCache(
      _habit.id,
    ).where((entry) => entry.dateKey == key && !entry.deleted).firstOrNull;
    var total = entry?.value ?? widget.initialValue ?? 0;
    var studied = const <String, int>{};
    if (_habit.type == HabitType.time && _habit.connectedCourseIds.isNotEmpty) {
      final start = widget.date.startOfDay;
      final all = await Storage.secondsByCourseBetween(start, start.addDays(1));
      studied = {for (final id in _habit.connectedCourseIds) id: ?all[id]};
      final sessions = studied.values.fold(0, (sum, seconds) => sum + seconds);
      total = sessions + (entry?.manualValue ?? 0);
    }
    if (!mounted) return;
    setState(() {
      _studied = studied;
      _logged = total.toDouble();
      if (_isTouched || _isLocked || _mode == LoggingMode.add) return;
      _value = _logged;
    });
    if (_isNumeric && !_isTouched) _number.text = _written;
  }

  void _setMode(int index) {
    final mode = LoggingMode.values[index];
    if (mode == _mode) return;
    HapticFeedback.selectionClick();
    setState(() {
      _mode = mode;
      _isTouched = false;
      // set shows the current total, add starts from nothing
      _value = _isLocked
          ? _habit.targetValue
          : mode == LoggingMode.set
          ? _logged
          : 0;
    });
    if (_isNumeric) _number.text = _written;
    _isTouched = false;
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await logHabit(context, _habit, widget.date, _total);
      if (mounted) closeHabitSheet(context);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return HabitSheetFrame(
      focus: _focus,
      title: _habit.name,
      body: _body,
      footer: HabitSheetFooter(
        back: l10n.cancel,
        onBack: () => Navigator.of(context).pop(),
        next: l10n.habitUpdateProgress,
        onNext: _isNumeric && _number.text.isEmpty ? null : _save,
        isWide: true,
        isLoading: _isSaving,
      ),
    );
  }

  Widget _body(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isTyping = _focus.hidesChrome;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isTyping && !_isLocked) ...[
          ModeSwitch(
            labels: [l10n.habitLogSetTotal, l10n.habitLogAddMore],
            selected: _mode.index,
            onSelect: _setMode,
          ),
          const SizedBox(height: NumerSpace.xl),
        ],
        if (_isNumeric)
          _numberRow(context, l10n)
        else
          HabitTimeBoxes(
            seconds: _value,
            most: _most,
            onChanged: _isLocked ? null : _setValue,
          ),
        if (!isTyping) ...[
          const SizedBox(height: NumerSpace.xl),
          HabitLogProgress(
            habit: _habit,
            date: widget.date,
            total: _total,
            studied: _studied,
            note: _mode == LoggingMode.set
                ? l10n.habitLogSettingTotal(_said(l10n, _total))
                : l10n.habitLogAdding(
                    _said(l10n, _value),
                    _said(l10n, _logged),
                  ),
          ),
        ],
      ],
    );
  }

  String _said(AppLocalizations l10n, double amount) =>
      _isNumeric ? habitNumber(l10n, amount) : habitDuration(l10n, amount);

  Widget _numberRow(BuildContext context, AppLocalizations l10n) {
    final unit = _habit.unit ?? '';
    final isTyping = _focus.hidesChrome;
    // keyed, what folds away around the field may not rebuild it
    return Column(
      key: const ValueKey('number'),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!isTyping && !_isLocked)
              _step(context, Icons.remove, l10n.habitLessNamed('1'), -1),
            Flexible(
              key: const ValueKey('field'),
              child: Container(
                width: 140,
                margin: const EdgeInsets.symmetric(horizontal: NumerSpace.lg),
                child: _isLocked
                    ? Text(
                        habitNumber(l10n, _value),
                        textAlign: TextAlign.center,
                        style: context.text.figure,
                      )
                    : HabitField(
                        controller: _number,
                        focusNode: _focus.nodeFor('value'),
                        hint: '0',
                        label: unit.isEmpty ? l10n.habitValueLabel : unit,
                        isNumber: true,
                        textAlign: TextAlign.center,
                      ),
              ),
            ),
            if (!isTyping && !_isLocked)
              _step(context, Icons.add, l10n.habitMoreNamed('1'), 1),
          ],
        ),
        if (unit.isNotEmpty) ...[
          const SizedBox(height: NumerSpace.sm),
          Text(unit, style: context.text.label),
        ],
      ],
    );
  }

  Widget _step(BuildContext context, IconData icon, String label, double by) {
    final scheme = Theme.of(context).colorScheme;
    final canMove = _clamp(_value + by) != _value;
    return HabitHoldButton(
      label: label,
      onStep: canMove ? () => _setValue(_value + by) : null,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: scheme.onSurface.withValues(alpha: canMove ? 1 : 0.38),
        ),
      ),
    );
  }
}
