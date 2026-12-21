import 'dart:async';

import 'package:flutter/foundation.dart';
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
import 'widgets/courses_sheet.dart';
import 'widgets/reveal.dart';
import 'widgets/schedule_options.dart';
import 'widgets/schedule_title.dart';
import 'widgets/schedule_week.dart';
import 'widgets/shown_week.dart';
import 'widgets/week_stage.dart';

const _tick = Duration(seconds: 20);
const _askAgain = Duration(hours: 1);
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
  // drafts stay with their variant when the student switches weeks
  final _builders = <String, WeekBuilder>{};
  String? _termId;
  DateTime? _monday;
  bool _editing = false;
  bool _isForward = true;
  bool _adding = false;
  bool _failed = false;
  late DateTime _askedAt = widget.now();
  late CampusNow _now = campusTime(widget.now());
  late final Timer _clock = Timer.periodic(_tick, (_) => _follow());
  ClassTerm? get _term =>
      _timetable?.termOf(_termId) ?? _timetable?.defaultTerm(_now.day);

  bool _canEdit(ClassTerm term) => !_timetable!.hasEnded(term, _now.day);

  String _shownId(ClassTerm term, List<String> ids) {
    final selected = _plans.selectedOf(term.id);
    return ids.contains(selected) ? selected! : ids.firstOrNull ?? term.id;
  }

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
    if (now != _now) {
      final was = _term?.id;
      setState(() {
        _now = now;
        _followTerm(was);
      });
    }
    if (widget.now().difference(_askedAt) >= _askAgain && _timetable != null) {
      unawaited(_refresh());
    }
  }

  void _followTerm(String? previous) {
    final term = _term;
    if (term?.id != previous || term == null || !_canEdit(term)) {
      _editing = false;
    }
    if (term?.id != previous) _monday = null;
  }

  Future<void> _load() async {
    if (_failed) setState(() => _failed = false);
    try {
      final (saved, rules) = await (
        widget.source.saved(),
        widget.source.rules(),
      ).wait;
      if (!mounted) return;
      setState(() {
        _timetable = saved;
        _rules = rules;
      });
    } on ParallelWaitError {
      if (mounted) setState(() => _failed = true);
      return;
    }
    await _refresh();
  }

  Future<void> _refresh() async {
    _askedAt = widget.now();
    final latest = await widget.source.latest();
    final shown = _timetable;
    if (!mounted || latest == null || shown == null) return;
    if (!latest.checkedAt.isAfter(shown.checkedAt)) return;
    final was = _term?.id;
    setState(() {
      _timetable = latest;
      _followTerm(was);
    });
    for (final MapEntry(:key, :value) in _builders.entries) {
      final term = latest.termOf(termOfPlan(key));
      if (term != null) value.follow(term);
    }
  }

  void _turn(ShownTerm shown, DateTime from, int step) {
    final next = from.add(Duration(days: step * 7));
    if (shown.clamp(next) != next) return;
    setState(() {
      _isForward = step > 0;
      _monday = next == shown.weekOf(_now.day) ? null : next;
    });
  }

  void _selectTerm(ClassTerm term) {
    final previous = _term;
    if (previous?.id == term.id) return;
    setState(() {
      _termId = term.id;
      _monday = null;
      _isForward = previous == null || term.from.isAfter(previous.from);
      if (!_canEdit(term)) _editing = false;
    });
  }

  WeekBuilder _builderOf(ClassTerm term, String id) =>
      _builders.putIfAbsent(id, () => WeekBuilder(term, _plans.picksOf(id)));

  void _build(ClassTerm term, String id, {PartId? part}) {
    if (_term?.id != term.id || !_canEdit(term)) return;
    final builder = _builderOf(term, id);
    builder.openPart(
      builder.classes.any((one) => one.id == part) ? part : null,
    );
    setState(() => _editing = true);
    if (builder.courses.isEmpty) _openCourses(builder);
  }

  void _goBack(WeekBuilder builder) {
    if (builder.part == null) {
      setState(() => _editing = false);
    } else {
      builder.openPart(null);
    }
  }

  void _openCourses(WeekBuilder builder) {
    builder.openPart(null);
    unawaited(showCoursesSheet(context, builder: builder, rules: _rules));
  }

  Future<void> _save(String id, WeekBuilder builder) async {
    final term = _timetable!.termOf(builder.term.id);
    if (term == null || !_canEdit(term)) return;
    await _plans.save(
      id,
      rememberHours(builder.picks, term, _timetable!.checkedAt),
    );
    if (!mounted ||
        _term?.id != term.id ||
        _shownId(term, _plans.idsOf(term.id)) != id) {
      return;
    }
    NumerFeedback.play(NumerTouch.done);
    setState(() => _editing = false);
  }

  void _selectVariant(ShownTerm shown, String id) {
    final monday = shown.weekOf(_now.day);
    if (_monday == null &&
        shown.withPicks(_plans.picksOf(id)).weekOf(_now.day) != monday) {
      setState(() => _monday = monday);
    }
    unawaited(_plans.select(shown.term.id, id));
  }

  Future<void> _add(ShownTerm shown, WeekBuilder? builder) async {
    final term = shown.term;
    if (_adding || !_canEdit(term)) return;
    _adding = true;
    try {
      final picks = builder != null && builder.hasWeek && builder.canSave
          ? rememberHours(builder.picks, term, shown.timetable.checkedAt)
          : shown.plan.picks;
      final id = await _plans.add(term.id, picks);
      if (!mounted || id == null) return;
      await _plans.select(term.id, id);
      if (mounted) _build(term, id);
    } finally {
      _adding = false;
    }
  }

  Future<void> _showChanges(
    String id,
    ShownTerm shown,
    List<ClassChange> changes,
  ) async {
    await showChangesSheet(context, changes);
    if (!mounted || !_plans.idsOf(shown.term.id).contains(id)) return;
    final picks = _plans.picksOf(id);
    final checkedAt = shown.timetable.checkedAt;
    if (!listEquals(picks, shown.plan.picks) ||
        picks.any(
          (pick) => (pick.seen?.atMs ?? 0) > checkedAt.millisecondsSinceEpoch,
        )) {
      return;
    }
    await _plans.save(id, rememberHours(picks, shown.term, checkedAt));
  }

  Future<void> _open(ShownTerm shown, String id, PlannedClass planned) async {
    final term = shown.term;
    final code = planned.course.code;
    final isChanging = await showClassSheet(
      context,
      planned: planned,
      rules: _rules.of(term.id, code),
      canChange: !shown.isPast,
    );
    if (!mounted || !isChanging) return;
    _build(term, id, part: (code: code, kind: planned.part.kind));
  }

  @override
  Widget build(BuildContext context) {
    final term = _term;
    final ids = term == null
        ? const <String>[]
        : _plans.idsOf(term.id).take(classPlanLimit).toList();
    final id = term == null ? null : _shownId(term, ids);
    final builder = _editing && term != null && _canEdit(term)
        ? _builderOf(term, id!)
        : null;
    return ListenableBuilder(
      listenable: builder ?? const AlwaysStoppedAnimation(0),
      builder: (context, _) => _page(term, ids, id, builder),
    );
  }

  Widget _page(
    ClassTerm? term,
    List<String> ids,
    String? id,
    WeekBuilder? builder,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final timetable = _timetable;
    final shown = term == null
        ? null
        : ShownTerm(
            timetable: timetable!,
            term: term,
            plan: ClassPlan(term, _plans.picksOf(id!)),
            isPast: !_canEdit(term),
          );
    final holdsBack = builder != null && TickerMode.of(context);
    return PopScope(
      canPop: !holdsBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && holdsBack) _goBack(builder);
      },
      child: NumerScrollPage(
        title: ScheduleTitle(
          builder == null ? l10n.moduleScheduleTitle : l10n.buildTitle,
        ),
        onBack: builder == null ? null : () => _goBack(builder),
        actions: shown == null || shown.isPast
            ? const []
            : scheduleActions(
                context,
                isBuilding: builder != null,
                hasPicks: shown.plan.picks.isNotEmpty,
                onSave: builder != null && builder.canSave
                    ? () => unawaited(_save(id!, builder))
                    : null,
                onEdit: () => builder == null
                    ? _build(shown.term, id!)
                    : _openCourses(builder),
              ),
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
            scheduleLoadSliver(
              l10n,
              onRetry: _failed ? () => unawaited(_load()) : null,
            )
          else if (timetable.terms.isEmpty)
            scheduleNoteSliver(l10n.scheduleNoTerm)
          else ...[
            SliverToBoxAdapter(
              child: ScheduleOptions(
                terms: timetable.terms,
                selectedTerm: term,
                onTerm: _selectTerm,
                variants: ids,
                selectedVariant: id,
                onVariant: (id) => _selectVariant(shown!, id),
                onAdd:
                    shown == null ||
                        shown.isPast ||
                        ids.length >= classPlanLimit
                    ? null
                    : () => unawaited(_add(shown, builder)),
                onDelete: shown == null || ids.length <= 1
                    ? null
                    : (id) => unawaited(_plans.remove(shown.term.id, id)),
              ),
            ),
            if (shown == null)
              scheduleNoteSliver(l10n.scheduleChooseTerm)
            else
              ..._weekSlivers(shown, id!, builder),
          ],
        ],
      ),
    );
  }

  List<Widget> _weekSlivers(ShownTerm shown, String id, WeekBuilder? builder) {
    final monday = shown.clamp(_monday ?? shown.weekOf(_now.day));
    final checkedAt = shown.timetable.checkedAt;
    return scheduleWeekSlivers(
      context,
      shown: shown,
      builder: builder,
      now: _now,
      monday: monday,
      oldFrom: widget.now().difference(checkedAt) > _trusted
          ? campusTime(checkedAt).day
          : null,
      isForward: _isForward,
      onTurn: (step) => _turn(shown, monday, step),
      onOpen: (planned) => unawaited(_open(shown, id, planned)),
      onChooseAgain: shown.isPast ? null : () => _build(shown.term, id),
      onChanges: (changes) => unawaited(_showChanges(id, shown, changes)),
      onAside: () => _goBack(builder!),
    );
  }
}
