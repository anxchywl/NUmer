import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/campus/campus_time.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'build/week_builder.dart';
import 'build/week_slots.dart';
import 'build_screen.dart';
import 'data/class_plan.dart';
import 'data/class_plans.dart';
import 'data/class_timetable.dart';
import 'data/class_timetable_source.dart';
import 'data/course_rules.dart';
import 'schedule_views.dart';
import 'widgets/class_sheet.dart';
import 'widgets/class_texts.dart';
import 'widgets/day_classes.dart';
import 'widgets/old_timetable.dart';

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
  DateTime? _day;
  bool _isWeek = false;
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
      setState(() {
        // a day left open overnight goes on with the calendar
        if (_day == _now.day) _day = now.day;
        _now = now;
      });
    }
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

  void _show(DateTime day) => setState(() {
    final from = _day ?? _now.day;
    _isForward = !day.isBefore(from);
    _day = day;
  });

  WeekBuilder _builderOf(ClassTerm term) => _builders.putIfAbsent(
    term.id,
    () => WeekBuilder(term, _plans.picksOf(term.id)),
  );

  void _build(ClassTerm term, {PartId? part}) {
    final builder = _builderOf(term)..openPart(null);
    if (part != null && builder.classes.any((one) => one.id == part)) {
      builder.openPart(part);
    }
    unawaited(
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(
          builder: (_) => BuildScreen(
            builder: builder,
            rules: _rules,
            oldFrom: _oldFrom,
            onSave: (picks) => _plans.save(term.id, picks),
          ),
        ),
      ),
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
    final terms = timetable?.openTerms(_now.day) ?? const [];
    final term =
        terms.where((one) => one.id == _termId).firstOrNull ??
        terms.firstOrNull;
    final picks = term == null ? null : _plans.picksOf(term.id);
    return NumerScrollPage(
      title: NumerFittedTitle(l10n.moduleScheduleTitle),
      actions: [
        if (term != null) ...[
          if (picks!.isNotEmpty)
            NumerIconAction(
              icon: Icon(
                _isWeek
                    ? Icons.view_agenda_outlined
                    : Icons.calendar_today_outlined,
              ),
              tooltip: _isWeek ? l10n.scheduleDay : l10n.scheduleWeek,
              onPressed: () => setState(() => _isWeek = !_isWeek),
            ),
          NumerIconAction(
            icon: Icon(picks.isEmpty ? Icons.add_rounded : Icons.edit_outlined),
            tooltip: l10n.buildTitle,
            onPressed: () => _build(term),
          ),
        ],
      ],
      slivers: [
        if (timetable == null)
          const SliverToBoxAdapter(
            child: NumerPending(child: NumerSkeleton(rows: 6)),
          )
        else if (term == null)
          _note(l10n.scheduleNoTerm)
        else ...[
          if (terms.length > 1) _terms(l10n, terms, term),
          if (picks!.isEmpty)
            _note(l10n.studyNothingYet)
          else
            ..._schedule(
              context,
              l10n,
              ShownTerm(
                timetable: timetable,
                term: term,
                plan: ClassPlan(term, picks),
              ),
            ),
        ],
      ],
    );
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

  Widget _terms(
    AppLocalizations l10n,
    List<ClassTerm> terms,
    ClassTerm chosen,
  ) => SliverToBoxAdapter(
    child: NumerModeSwitch(
      labels: [for (final term in terms) semesterText(l10n, term)],
      selected: terms.indexOf(chosen),
      onSelect: (index) => setState(() => _termId = terms[index].id),
    ),
  );

  List<Widget> _schedule(
    BuildContext context,
    AppLocalizations l10n,
    ShownTerm shown,
  ) {
    final term = shown.term;
    // before the term it opens on its first day
    final day = _day == null && _now.day.isBefore(term.from)
        ? term.from
        : shown.clamp(_day ?? _now.day);
    void open(ClassHour hour) => unawaited(_open(term, hour.planned));
    void show(DateTime next) => _show(shown.clamp(next));
    final timeless = [
      for (final planned in shown.plan.classes)
        if (planned.section.meets.isEmpty) planned,
    ];
    return [
      if (shown.plan.lost.isNotEmpty)
        SliverToBoxAdapter(
          child: _Line(
            text: l10n.scheduleChooseAgain(shown.plan.lost.join(', ')),
            color: Theme.of(context).colorScheme.primary,
            onTap: () => _build(term),
          ),
        ),
      if (_oldFrom case final day?)
        SliverToBoxAdapter(child: OldTimetable(day)),
      if (_isWeek)
        SliverToBoxAdapter(
          child: WeekView(
            shown: shown,
            day: day,
            now: _now,
            isForward: _isForward,
            onWeek: (step) => show(day.add(Duration(days: step * 7))),
            onDay: (date) {
              show(date);
              setState(() => _isWeek = false);
            },
            onOpen: open,
          ),
        )
      else
        SliverFillRemaining(
          hasScrollBody: false,
          child: DayView(
            shown: shown,
            day: day,
            now: _now,
            isForward: _isForward,
            onDay: show,
            onOpen: open,
          ),
        ),
      SliverList.list(
        children: [
          for (final planned in timeless)
            _Line(
              text: [
                planned.course.code,
                kindText(l10n, planned.part.kind),
                l10n.scheduleNoTime,
              ].join(', '),
              onTap: () => unawaited(_open(term, planned)),
            ),
        ],
      ),
      const SliverSafeArea(
        top: false,
        sliver: SliverToBoxAdapter(child: SizedBox(height: NumerSpace.xl)),
      ),
    ];
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.text, required this.onTap, this.color});

  final String text;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) => NumerPressable(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: scheduleSide),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: context.text.itemStrong.copyWith(color: color),
          ),
        ),
      ),
    ),
  );
}
