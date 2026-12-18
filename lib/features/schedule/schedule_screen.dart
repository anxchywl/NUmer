import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/campus/campus_time.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'data/class_changes.dart';
import 'data/class_plan.dart';
import 'data/class_plans.dart';
import 'data/class_timetable.dart';
import 'data/class_timetable_source.dart';
import 'data/course_rules.dart';
import 'weeks/week_builder.dart';
import 'weeks/week_slots.dart';
import 'widgets/build_week.dart';
import 'widgets/changes_sheet.dart';
import 'widgets/class_sheet.dart';
import 'widgets/class_texts.dart';
import 'widgets/courses_sheet.dart';
import 'widgets/old_timetable.dart';
import 'widgets/reveal.dart';
import 'widgets/schedule_line.dart';
import 'widgets/schedule_notices.dart';
import 'widgets/schedule_title.dart';
import 'widgets/shown_week.dart';
import 'widgets/week_stage.dart';

const _tick = Duration(seconds: 20);
const _askAgain = Duration(hours: 1);

// seats and times older than this are said to be old
const _trusted = Duration(days: 3);

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({
    super.key,
    this.source = const FirestoreClassTimetable(),
    this.openPlans = StoredClassPlans.new,
    this.now = DateTime.now,
  });

  final ClassTimetableSource source;
  final ClassPlanStore Function() openPlans;
  final DateTime Function() now;

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  late final ClassPlanStore _plans = widget.openPlans();
  ClassTimetable? _timetable;
  CourseRulebook _rules = CourseRulebook.empty;

  // unsaved weeks wait here until the module closes
  final _builders = <String, WeekBuilder>{};
  String? _termId;

  // null while it goes with the calendar
  DateTime? _monday;

  // open in place of the schedule
  WeekBuilder? _building;
  bool _isForward = true;
  late DateTime _askedAt = widget.now();
  late CampusNow _now = campusTime(widget.now());
  late final Timer _clock = Timer.periodic(_tick, (_) => _follow());

  @override
  void initState() {
    super.initState();
    _clock;
    _plans.addListener(_onPlans);
    unawaited(_load());
  }

  @override
  void dispose() {
    _clock.cancel();
    _plans.removeListener(_onPlans);
    _plans.dispose();
    _building?.removeListener(_onBuilder);
    for (final builder in _builders.values) {
      builder.dispose();
    }
    super.dispose();
  }

  void _onPlans() {
    for (final MapEntry(:key, :value) in _builders.entries) {
      value.adopt(_plans.picksOf(key));
    }
    setState(() {});
  }

  void _follow() {
    final now = campusTime(widget.now());
    if (now != _now) setState(() => _now = now);
    // as a tab the screen can stay open for days
    if (widget.now().difference(_askedAt) >= _askAgain) unawaited(_refresh());
  }

  Future<void> _load() async {
    final (saved, rules) = await (
      widget.source.saved(),
      widget.source.rules(),
    ).wait;
    if (!mounted) return;
    setState(() {
      _timetable = saved;
      _rules = rules;
    });
    await _refresh();
  }

  Future<void> _refresh() async {
    _askedAt = widget.now();
    final latest = await widget.source.latest();
    final shown = _timetable;
    if (!mounted || latest == null || shown == null) return;
    if (!latest.checkedAt.isAfter(shown.checkedAt)) return;
    setState(() => _timetable = latest);
    for (final MapEntry(:key, :value) in _builders.entries) {
      final term = latest.termOf(key);
      if (term != null) value.follow(term);
    }
  }

  void _onBuilder() => setState(() {});

  void _turn(ShownTerm shown, DateTime from, int step) {
    final next = from.add(Duration(days: step * 7));
    if (shown.clamp(next) != next) return;
    setState(() {
      _isForward = step > 0;
      _monday = next == shown.weekOf(_now.day) ? null : next;
    });
  }

  WeekBuilder _builderOf(ClassTerm term) => _builders.putIfAbsent(
    term.id,
    () => WeekBuilder(term, _plans.picksOf(term.id)),
  );

  void _build(ClassTerm term, {PartId? part}) {
    final builder = _builderOf(term)..openPart(null);
    if (part != null && builder.classes.any((one) => one.id == part)) {
      builder.openPart(part);
    }
    builder.addListener(_onBuilder);
    setState(() => _building = builder);
    if (builder.courses.isEmpty) _openCourses(builder);
  }

  void _leaveBuilder() {
    final builder = _building;
    if (builder == null) return;
    builder.removeListener(_onBuilder);
    setState(() => _building = null);
  }

  void _goBack() {
    final builder = _building;
    if (builder?.part == null) return _leaveBuilder();
    builder!.openPart(null);
  }

  void _openCourses(WeekBuilder builder) {
    builder.openPart(null);
    unawaited(showCoursesSheet(context, builder: builder, rules: _rules));
  }

  Future<void> _save(WeekBuilder builder) async {
    await _remember(builder.term, builder.picks);
    if (!mounted) return;
    NumerFeedback.play(NumerTouch.done);
    _leaveBuilder();
  }

  Future<void> _remember(ClassTerm term, List<ClassPick> picks) {
    final timetable = _timetable!;
    return _plans.save(
      term.id,
      rememberHours(
        picks,
        timetable.termOf(term.id) ?? term,
        timetable.checkedAt,
      ),
    );
  }

  Future<void> _showChanges(ShownTerm shown, List<ClassChange> changes) async {
    await showChangesSheet(context, changes);
    if (!mounted) return;
    // only what was on the sheet counts as seen
    final ShownTerm(:term, :timetable) = shown;
    await _plans.save(
      term.id,
      rememberHours(_plans.picksOf(term.id), term, timetable.checkedAt),
    );
  }

  Future<void> _open(ClassTerm term, PlannedClass planned) async {
    final code = planned.course.code;
    final isChanging = await showClassSheet(
      context,
      planned: planned,
      rules: _rules.of(term.id, code),
    );
    if (!mounted || !isChanging) return;
    _build(term, part: (code: code, kind: planned.part.kind));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final timetable = _timetable;
    final builder = _building;
    final terms = timetable?.openTerms(_now.day) ?? const [];
    final term =
        terms.where((one) => one.id == _termId).firstOrNull ??
        terms.firstOrNull;
    final isBuilding = builder != null;
    // another tab in front keeps its own way back
    final holdsBack = isBuilding && TickerMode.of(context);
    return PopScope(
      canPop: !holdsBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && holdsBack) _goBack();
      },
      child: NumerScrollPage(
        title: ScheduleTitle(
          isBuilding ? l10n.buildTitle : l10n.moduleScheduleTitle,
        ),
        onBack: isBuilding ? _goBack : null,
        actions: [if (term != null) ..._actions(l10n, term)],
        bottomBar: Reveal(
          child: builder == null || builder.courses.isEmpty
              ? null
              : BuildFoot(
                  builder: builder,
                  onCourses: () => _openCourses(builder),
                ),
        ),
        slivers: [
          if (timetable == null)
            const SliverToBoxAdapter(
              child: NumerPending(child: NumerSkeleton(rows: 6)),
            )
          else if (term == null)
            _note(l10n.scheduleNoTerm)
          else
            ..._page(
              l10n,
              terms,
              ShownTerm(
                timetable: timetable,
                term: term,
                plan: ClassPlan(term, _plans.picksOf(term.id)),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _actions(AppLocalizations l10n, ClassTerm term) {
    final builder = _building;
    final isAdding = builder != null || _plans.picksOf(term.id).isEmpty;
    return [
      NumerSheetBarAction(
        icon: Icons.check_rounded,
        tooltip: l10n.save,
        isShown: builder != null && builder.canSave,
        onPressed: () => unawaited(_save(builder!)),
      ),
      NumerIconAction(
        icon: AnimatedSwitcher(
          duration: NumerMotion.of(context, NumerMotion.slow),
          child: Icon(
            isAdding ? Icons.add_rounded : Icons.edit_outlined,
            key: ValueKey(isAdding),
          ),
        ),
        tooltip: builder == null ? l10n.buildTitle : l10n.courseList,
        onPressed: () => builder == null ? _build(term) : _openCourses(builder),
      ),
    ];
  }

  DateTime? get _oldFrom {
    final checkedAt = _timetable!.checkedAt;
    return widget.now().difference(checkedAt) > _trusted
        ? campusTime(checkedAt).day
        : null;
  }

  Widget _note(String text) => SliverFillRemaining(
    hasScrollBody: false,
    child: Center(child: NumerPending(child: ScheduleNote(text))),
  );

  List<Widget> _page(
    AppLocalizations l10n,
    List<ClassTerm> terms,
    ShownTerm shown,
  ) {
    final builder = _building;
    final term = shown.term;
    // stands instead of a week
    final empty = builder != null
        ? unbuiltNote(l10n, builder)
        : shown.plan.picks.isEmpty
        ? l10n.studyNothingYet
        : null;
    final hasWeek = empty == null;
    final monday = shown.clamp(_monday ?? shown.weekOf(_now.day));
    final old = _oldFrom;
    return [
      SliverToBoxAdapter(
        child: Reveal(
          child: builder == null && terms.length > 1
              ? NumerModeSwitch(
                  labels: [for (final one in terms) semesterText(l10n, one)],
                  selected: terms.indexOf(term),
                  onSelect: (index) => setState(() {
                    _termId = terms[index].id;
                    _monday = null;
                  }),
                )
              : null,
        ),
      ),
      SliverToBoxAdapter(
        child: Reveal(
          child: builder == null && hasWeek
              ? ScheduleNotices(
                  shown: shown,
                  changes: changesOf(
                    shown.plan,
                    term,
                    shown.timetable.checkedAt,
                  ),
                  oldFrom: old,
                  onChooseAgain: () => _build(term),
                  onChanges: (changes) =>
                      unawaited(_showChanges(shown, changes)),
                )
              : null,
        ),
      ),
      SliverToBoxAdapter(
        child: Reveal(
          child: builder != null && hasWeek ? BuildTop(builder: builder) : null,
        ),
      ),
      if (empty != null)
        _note(empty)
      else ...[
        SliverToBoxAdapter(
          child: WeekStage(
            week: builder != null
                ? builtWeek(context, builder)
                : shownWeek(
                    context,
                    shown: shown,
                    monday: monday,
                    now: _now,
                    onOpen: (hour) => unawaited(_open(term, hour.planned)),
                  ),
            monday: monday,
            now: _now,
            hasDates: builder == null,
            isForward: _isForward,
            onTurn: builder == null
                ? (step) => _turn(shown, monday, step)
                : builder.part == null
                ? builder.turn
                : (_) {},
            onAside: builder?.part == null ? null : _goBack,
          ),
        ),
        if (builder != null && old != null)
          SliverToBoxAdapter(child: OldTimetable(old)),
      ],
      SliverToBoxAdapter(
        child: Reveal(
          child: builder == null && hasWeek
              ? TimelessClasses(
                  shown: shown,
                  onOpen: (planned) => unawaited(_open(term, planned)),
                )
              : null,
        ),
      ),
    ];
  }
}
