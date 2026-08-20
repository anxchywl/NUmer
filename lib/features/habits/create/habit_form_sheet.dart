import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/custom_color_picker.dart';
import 'package:numer_app/shared/widgets/sheet_steps_scope.dart';

import '../data/habit_service.dart';
import '../models/habit_category.dart';
import 'habit_category_choices.dart';
import 'habit_category_step.dart';
import 'habit_date_pane.dart';
import 'habit_form.dart';
import 'habit_frequency_step.dart';
import 'habit_sheet_frame.dart';
import 'habit_tracking_step.dart';

// a later one slides in from the right
enum HabitStep {
  main,
  category,
  color,
  tracking,
  frequency,
  yearDate,
  schedule,
  start,
  end,
}

// a yearly date has no year of its own, this one also holds 29 february
const _leapYear = 2028;

// the steps that creating and editing a habit share
abstract class HabitFormSheetState<T extends StatefulWidget> extends State<T> {
  final focus = NumerSheetFocusMode();
  final _categoryName = TextEditingController();
  StreamSubscription<List<HabitCategory>>? _categories;
  List<HabitCategory> custom = const [];
  Color _color = habitCategoryChoices.first.color;
  IconData _icon = habitCategoryIcons.first;
  HabitStep step = HabitStep.main;
  bool _isForward = true;
  bool _isUnfolding = false;
  late Color _mixed = _color;
  bool isSaving = false;
  late DateTime _picked;

  HabitForm get form;
  String get mainTitle;

  // null where back closes the sheet
  VoidCallback? get onMainBack;
  HabitStep get before;
  Widget mainBody(BuildContext context);
  HabitSheetFooter ownFooter(AppLocalizations l10n);

  String? get uid => context.read<AuthController>().currentUser?.uid;

  @override
  void initState() {
    super.initState();
    form.addListener(_rebuild);
    _categoryName.addListener(_rebuild);
    final uid = this.uid;
    if (uid == null) return;
    _categories = context.read<HabitService>().getCategories(uid).listen((all) {
      if (mounted) setState(() => custom = all);
    });
  }

  @override
  void dispose() {
    _categories?.cancel();
    _categoryName.dispose();
    form.dispose();
    focus.dispose();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  void go(HabitStep next) {
    focus.release();
    setState(() {
      _isForward = next.index > step.index;
      _isUnfolding = next == HabitStep.color || step == HabitStep.color;
      step = next;
    });
  }

  void _pick(HabitStep next, DateTime from) {
    _picked = from;
    go(next);
  }

  void pickStart() => _pick(HabitStep.start, form.startDate);
  void pickEnd() => _pick(HabitStep.end, form.nextEnd);

  // one save at a time, nothing closes the sheet meanwhile
  Future<void> whileSaving(Future<void> Function(String uid) save) async {
    final uid = this.uid;
    if (uid == null || isSaving) return;
    setState(() => isSaving = true);
    try {
      await save(uid);
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  bool get _isTaken {
    final name = _categoryName.text.trim().toLowerCase();
    final l10n = AppLocalizations.of(context)!;
    return [...custom, ...habitCategoryChoices].any(
      (category) =>
          category.name.toLowerCase() == name ||
          habitCategoryName(l10n, category.name).toLowerCase() == name,
    );
  }

  Future<void> _saveCategory() => whileSaving((uid) async {
    final category = HabitCategory(
      id: '${DateTime.now().millisecondsSinceEpoch}',
      name: _categoryName.text.trim(),
      color: _color,
      iconCodePoint: _icon.codePoint,
    );
    await context.read<HabitService>().createCategory(uid, category);
    if (!mounted) return;
    form.change(() => form.category = category);
    _categoryName.clear();
    go(HabitStep.main);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SheetStepsScope(
      onBack: step == HabitStep.main ? onMainBack : () => go(before),
      isBusy: isSaving,
      child: HabitSheetFrame(
        focus: focus,
        step: step.index,
        isForward: _isForward,
        isUnfolding: _isUnfolding,
        isEdgeToEdge: step == HabitStep.main || step == HabitStep.category,
        title: _title(l10n),
        body: _body,
        footer: _footer(l10n),
      ),
    );
  }

  String _title(AppLocalizations l10n) => switch (step) {
    HabitStep.main => mainTitle,
    HabitStep.category => l10n.habitCategoryNew,
    HabitStep.color => l10n.customColor,
    HabitStep.tracking => l10n.habitTrackingTitle,
    HabitStep.frequency => l10n.habitFrequencySectionTitle,
    HabitStep.yearDate => l10n.habitAddDateAction,
    HabitStep.schedule => l10n.habitSchedulingTitle,
    HabitStep.start => l10n.habitStartDateLabel,
    HabitStep.end => l10n.habitEndDateLabel,
  };

  Widget _body(BuildContext context) => switch (step) {
    HabitStep.main || HabitStep.schedule => mainBody(context),
    HabitStep.category => HabitCategoryStep(
      focus: focus,
      name: _categoryName,
      color: _color,
      icon: _icon,
      isTaken: _isTaken,
      onColor: (color) => setState(() => _color = color),
      onOwnColor: () {
        _mixed = _color;
        go(HabitStep.color);
      },
      onIcon: (icon) => setState(() => _icon = icon),
    ),
    HabitStep.color => CustomColorPicker(
      initial: _mixed,
      onChanged: (color) => _mixed = color,
    ),
    HabitStep.tracking => HabitTrackingStep(
      form: form,
      focus: focus,
      courses: context.watch<AppState>().courses,
    ),
    HabitStep.frequency => HabitFrequencyStep(
      form: form,
      weekStart: context.read<AppState>().weekStart,
      onAddDate: () {
        final now = DateTime.now();
        _pick(HabitStep.yearDate, DateTime(_leapYear, now.month, now.day));
      },
    ),
    HabitStep.yearDate || HabitStep.start || HabitStep.end => _pane(context),
  };

  Widget _pane(BuildContext context) {
    final (first, last) = switch (step) {
      HabitStep.yearDate => (DateTime(_leapYear), DateTime(_leapYear, 12, 31)),
      HabitStep.end => (form.firstEnd, form.lastEnd),
      _ => (form.firstStart, form.lastStart),
    };
    return HabitDatePane(
      picked: _picked,
      isYearly: step == HabitStep.yearDate,
      first: first,
      last: last,
      weekStart: context.read<AppState>().weekStart,
      onPick: (day) => setState(() => _picked = day),
    );
  }

  void _select() {
    final day = _picked;
    final to = before;
    switch (step) {
      case HabitStep.yearDate:
        form.change(() => form.days.add(day.month * 100 + day.day));
      case HabitStep.end:
        form.change(() => form.endDate = day);
      default:
        form.setStart(day);
    }
    go(to);
  }

  Widget _footer(AppLocalizations l10n) {
    final (next, onNext) = switch (step) {
      HabitStep.category => (
        l10n.save,
        _categoryName.text.trim().isEmpty || _isTaken ? null : _saveCategory,
      ),
      HabitStep.color => (
        l10n.done,
        () {
          _color = _mixed;
          go(HabitStep.category);
        },
      ),
      HabitStep.yearDate ||
      HabitStep.start ||
      HabitStep.end => (l10n.habitSelectDatePlaceholder, _select),
      _ => (null, null),
    };
    if (next == null) return ownFooter(l10n);
    return HabitSheetFooter(
      back: l10n.habitBack,
      onBack: () => go(before),
      next: next,
      onNext: onNext,
      isBackArrow: true,
      isLoading: isSaving,
    );
  }
}
