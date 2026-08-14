import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';
import 'package:numer_app/shared/widgets/custom_color_picker.dart';
import 'package:numer_app/shared/widgets/sheet_steps_scope.dart';

import '../create/habit_category_choices.dart';
import '../create/habit_category_step.dart';
import '../create/habit_date_pane.dart';
import '../create/habit_form.dart';
import '../create/habit_frequency_step.dart';
import '../create/habit_name_step.dart';
import '../create/habit_schedule_step.dart';
import '../create/habit_sheet_frame.dart';
import '../create/habit_tracking_step.dart';
import '../data/habit_service.dart';
import '../models/habit_category.dart';
import '../widgets/habit_confirm.dart';

enum _Step {
  name,
  category,
  color,
  tracking,
  frequency,
  yearDate,
  schedule,
  start,
  end,
}

// creates a habit step by step and closes with it
// a yearly date has no year of its own, this one also holds 29 february
const _leapYear = 2028;

class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({super.key, this.initialCategory});

  final HabitCategory? initialCategory;

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  final _focus = NumerSheetFocusMode();
  final _categoryName = TextEditingController();
  late final _form = HabitForm(category: widget.initialCategory);
  late final StreamSubscription<List<HabitCategory>>? _categories;
  List<HabitCategory> _custom = const [];
  Color _color = habitCategoryChoices.first.color;
  IconData _icon = habitCategoryIcons.first;
  _Step _step = _Step.name;
  bool _isForward = true;
  bool _isUnfolding = false;
  late Color _mixed = _color;
  bool _isSaving = false;
  late DateTime _picked = _form.startDate;

  String? get _uid => context.read<AuthController>().currentUser?.uid;

  @override
  void initState() {
    super.initState();
    _form.addListener(_rebuild);
    _categoryName.addListener(_rebuild);
    final uid = _uid;
    _categories = uid == null
        ? null
        : context.read<HabitService>().getCategories(uid).listen((custom) {
            if (mounted) setState(() => _custom = custom);
          });
  }

  @override
  void dispose() {
    _categories?.cancel();
    _categoryName.dispose();
    _form.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  void _go(_Step step) {
    _focus.release();
    setState(() {
      _isForward = step.index > _step.index;
      _isUnfolding = step == _Step.color || _step == _Step.color;
      _step = step;
    });
  }

  void _pick(_Step step, DateTime from) {
    _picked = from;
    _go(step);
  }

  bool get _isTaken {
    final name = _categoryName.text.trim().toLowerCase();
    final l10n = AppLocalizations.of(context)!;
    return [..._custom, ...habitCategoryChoices].any(
      (category) =>
          category.name.toLowerCase() == name ||
          habitCategoryName(l10n, category.name).toLowerCase() == name,
    );
  }

  Future<void> _saveCategory() async {
    final uid = _uid;
    if (uid == null || _isSaving) return;
    final category = HabitCategory(
      id: '${DateTime.now().millisecondsSinceEpoch}',
      name: _categoryName.text.trim(),
      color: _color,
      iconCodePoint: _icon.codePoint,
    );
    setState(() => _isSaving = true);
    try {
      await context.read<HabitService>().createCategory(uid, category);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
    if (!mounted) return;
    _form.change(() => _form.category = category);
    _categoryName.clear();
    _go(_Step.name);
  }

  Future<void> _deleteCategory(HabitCategory category) async {
    final l10n = AppLocalizations.of(context)!;
    final service = context.read<HabitService>();
    final answer = await showHabitConfirm<bool>(
      context,
      title: l10n.habitCategoryDeleteTitle,
      body: l10n.habitCategoryDeleteMessage(category.name),
      answers: [
        (label: l10n.delete, value: true, tone: HabitAnswerTone.danger),
      ],
    );
    final uid = mounted ? _uid : null;
    if (answer != true || uid == null) return;
    await service.deleteCategory(uid, category.id);
    if (!mounted) return;
    _form.change(() => _form.category = habitCategoryChoices.first);
  }

  Future<void> _create() async {
    final uid = _uid;
    if (uid == null || _isSaving) return;
    final navigator = Navigator.of(context);
    setState(() => _isSaving = true);
    try {
      final habit = await context.read<HabitService>().createHabit(
        uid,
        _form.create(),
      );
      if (mounted) closeHabitSheet(context, habit);
    } on HabitLimitReached {
      if (!mounted) return;
      // the sheet would cover the message
      closeHabitSheet(context);
      showAppMessage(
        navigator.context,
        AppLocalizations.of(navigator.context)!.habitLimit(maxHabits),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SheetStepsScope(
      onBack: _step == _Step.name ? null : () => _go(_before),
      isBusy: _isSaving,
      child: HabitSheetFrame(
        focus: _focus,
        step: _step.index,
        isForward: _isForward,
        isUnfolding: _isUnfolding,
        isEdgeToEdge: _step == _Step.name || _step == _Step.category,
        title: _title(l10n),
        body: _body,
        footer: _footer(l10n),
      ),
    );
  }

  _Step get _before => switch (_step) {
    _Step.name || _Step.category || _Step.tracking => _Step.name,
    _Step.color => _Step.category,
    _Step.frequency => _Step.tracking,
    _Step.yearDate || _Step.schedule => _Step.frequency,
    _Step.start || _Step.end => _Step.schedule,
  };

  String _title(AppLocalizations l10n) => switch (_step) {
    _Step.name => l10n.habitCreateTitle,
    _Step.category => l10n.habitCategoryNew,
    _Step.color => l10n.customColor,
    _Step.tracking => l10n.habitTrackingTitle,
    _Step.frequency => l10n.habitFrequencySectionTitle,
    _Step.yearDate => l10n.habitAddDateAction,
    _Step.schedule => l10n.habitSchedulingTitle,
    _Step.start => l10n.habitStartDateLabel,
    _Step.end => l10n.habitEndDateLabel,
  };

  Widget _body(BuildContext context) => switch (_step) {
    _Step.name => HabitNameStep(
      form: _form,
      focus: _focus,
      custom: _custom,
      onCreate: () => _go(_Step.category),
      onDelete: _deleteCategory,
    ),
    _Step.category => HabitCategoryStep(
      focus: _focus,
      name: _categoryName,
      color: _color,
      icon: _icon,
      isTaken: _isTaken,
      onColor: (color) => setState(() => _color = color),
      onOwnColor: () {
        _mixed = _color;
        _go(_Step.color);
      },
      onIcon: (icon) => setState(() => _icon = icon),
    ),
    _Step.color => CustomColorPicker(
      initial: _mixed,
      onChanged: (color) => _mixed = color,
    ),
    _Step.tracking => HabitTrackingStep(
      form: _form,
      focus: _focus,
      courses: context.watch<AppState>().courses,
    ),
    _Step.frequency => HabitFrequencyStep(
      form: _form,
      focus: _focus,
      weekStart: context.read<AppState>().weekStart,
      onAddDate: () {
        final now = DateTime.now();
        _pick(_Step.yearDate, DateTime(_leapYear, now.month, now.day));
      },
    ),
    _Step.schedule => HabitScheduleStep(
      form: _form,
      onStart: () => _pick(_Step.start, _form.startDate),
      onEnd: () =>
          _pick(_Step.end, _form.endDate ?? _form.startDate.addDays(30)),
    ),
    _Step.yearDate || _Step.start || _Step.end => _pane(context),
  };

  Widget _pane(BuildContext context) {
    final year = DateTime.now().year;
    final isYearly = _step == _Step.yearDate;
    final (first, last) = switch (_step) {
      _Step.yearDate => (DateTime(_leapYear), DateTime(_leapYear, 12, 31)),
      _Step.end => (_form.startDate, DateTime(year + 6, 12, 31)),
      _ => (DateTime(2025), DateTime(year + 5, 12, 31)),
    };
    return HabitDatePane(
      picked: _picked,
      isYearly: isYearly,
      first: first,
      last: last,
      weekStart: context.read<AppState>().weekStart,
      onPick: (day) => setState(() => _picked = day),
    );
  }

  void _select() {
    final day = _picked;
    final to = _before;
    switch (_step) {
      case _Step.yearDate:
        _form.change(() => _form.days.add(day.month * 100 + day.day));
      case _Step.end:
        _form.change(() => _form.endDate = day);
      default:
        _form.setStart(day);
    }
    _go(to);
  }

  Widget _footer(AppLocalizations l10n) {
    final (next, onNext) = switch (_step) {
      _Step.name => (
        l10n.habitNext,
        _form.hasName ? () => _go(_Step.tracking) : null,
      ),
      _Step.category => (
        l10n.save,
        _categoryName.text.trim().isEmpty || _isTaken ? null : _saveCategory,
      ),
      _Step.color => (
        l10n.done,
        () {
          _color = _mixed;
          _go(_Step.category);
        },
      ),
      _Step.tracking => (
        l10n.habitNext,
        _form.hasGoal ? () => _go(_Step.frequency) : null,
      ),
      _Step.frequency => (
        l10n.habitNext,
        _form.hasSchedule ? () => _go(_Step.schedule) : null,
      ),
      _Step.schedule => (l10n.habitCreateAction, _create),
      _ => (l10n.habitSelectDatePlaceholder, _select),
    };
    final isFirst = _step == _Step.name;
    return HabitSheetFooter(
      back: isFirst ? l10n.cancel : l10n.habitBack,
      onBack: isFirst ? () => Navigator.of(context).pop() : () => _go(_before),
      next: next,
      onNext: onNext,
      isBackArrow: !isFirst,
      isNextArrow: const {
        _Step.name,
        _Step.tracking,
        _Step.frequency,
      }.contains(_step),
      isWide: _step == _Step.schedule,
      isLoading: _isSaving,
    );
  }
}
