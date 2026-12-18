import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'weeks/week_builder.dart';
import 'weeks/week_slots.dart';
import 'weeks/week_solver.dart';
import 'data/class_plan.dart';
import 'data/class_timetable.dart';
import 'data/course_rules.dart';
import 'widgets/build_detail.dart';
import 'widgets/class_colors.dart';
import 'widgets/class_texts.dart';
import 'widgets/course_line.dart';
import 'widgets/courses_sheet.dart';
import 'widgets/day_classes.dart';
import 'widgets/old_timetable.dart';
import 'widgets/side_switcher.dart';
import 'widgets/week_grid.dart';

const _topHeight = 48.0;
const _daysHeight = 28.0;
const _minHour = 40.0;
const _lastHour = 18;

// what stands around the grid, the hours share the rest of the screen
const _around = 300.0;

// puts weeks together from the courses, a tap on a class shows where it can go
class BuildScreen extends StatefulWidget {
  const BuildScreen({
    super.key,
    required this.builder,
    required this.rules,
    required this.onSave,
    this.oldFrom,
  });

  final WeekBuilder builder;
  final CourseRulebook rules;
  final Future<void> Function(List<ClassPick> picks) onSave;

  // the day of a timetable that may no longer be right
  final DateTime? oldFrom;

  @override
  State<BuildScreen> createState() => _BuildScreenState();
}

class _BuildScreenState extends State<BuildScreen> {
  WeekBuilder get _builder => widget.builder;

  @override
  void initState() {
    super.initState();
    if (_builder.courses.isNotEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _addCourses());
  }

  void _addCourses() {
    if (!mounted) return;
    _builder.openPart(null);
    unawaited(
      showCoursesSheet(context, builder: _builder, rules: widget.rules),
    );
  }

  Future<void> _save() async {
    await widget.onSave(_builder.picks);
    if (!mounted) return;
    NumerFeedback.play(NumerTouch.done);
    Navigator.of(context).pop();
  }

  void _openCourse(String code) {
    if (_builder.part?.code == code) return _builder.openPart(null);
    final first = _builder.classes.where((one) => one.id.code == code);
    if (first.isNotEmpty) _builder.openPart(first.first.id);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _builder,
    builder: (context, _) {
      final l10n = AppLocalizations.of(context)!;
      return PopScope(
        canPop: _builder.part == null,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _builder.openPart(null);
        },
        child: NumerScrollPage(
          title: NumerFittedTitle(l10n.buildTitle),
          actions: [
            NumerSheetBarAction(
              icon: Icons.check_rounded,
              tooltip: l10n.save,
              isShown: _builder.canSave,
              onPressed: () => unawaited(_save()),
            ),
            NumerIconAction(
              icon: const Icon(Icons.add_rounded),
              tooltip: l10n.courseList,
              onPressed: _addCourses,
            ),
          ],
          slivers: _builder.courses.isEmpty
              ? [_note(l10n.studyNothingYet)]
              : _week(context, l10n),
          bottomBar: _builder.courses.isEmpty ? null : _foot(context),
        ),
      );
    },
  );

  Widget _note(String text) =>
      SliverFillRemaining(hasScrollBody: false, child: BuildNote(text));

  List<Widget> _week(BuildContext context, AppLocalizations l10n) {
    if (!_builder.hasWeek) {
      final codes = _builder.inTheWay;
      return [
        _note(
          codes.isEmpty
              ? l10n.buildNoWeek
              : l10n.buildNoWeekWith(codes.join(', ')),
        ),
      ];
    }
    final part = _builder.part;
    return [
      SliverToBoxAdapter(
        child: SizedBox(
          height: _topHeight,
          child: _Swap(
            shown: part?.code ?? '',
            child: part == null ? _ways(l10n) : _kinds(l10n, part),
          ),
        ),
      ),
      SliverToBoxAdapter(child: _grid(context, l10n)),
      if (widget.oldFrom case final day?)
        SliverToBoxAdapter(child: OldTimetable(day)),
    ];
  }

  Widget _ways(AppLocalizations l10n) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: NumerSpace.sm),
    child: NumerModeSwitch(
      labels: [l10n.buildFewerDays, l10n.buildLaterStart, l10n.buildFewerGaps],
      selected: _builder.way?.index ?? -1,
      onSelect: (index) => _builder.choose(WeekWay.values[index]),
    ),
  );

  Widget _kinds(AppLocalizations l10n, PartId part) {
    final parts = _builder.courses
        .firstWhere((built) => built.course.code == part.code)
        .course
        .parts;
    return Row(
      children: [
        const SizedBox(width: scheduleSide - NumerSpace.sm),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: NumerSpace.sm,
              children: [
                for (final one in parts)
                  if (one.sections.isNotEmpty)
                    NumerWordChoice(
                      label: kindText(l10n, one.kind),
                      isSelected: one.kind == part.kind,
                      onTap: () =>
                          _builder.openPart((code: part.code, kind: one.kind)),
                    ),
              ],
            ),
          ),
        ),
        if (_builder.hasChoice(part)) _keep(l10n, part),
        const SizedBox(width: NumerSpace.sm),
      ],
    );
  }

  Widget _keep(AppLocalizations l10n, PartId part) {
    final isKept = _builder.isKept(part);
    return NumerIconAction(
      icon: Icon(isKept ? Icons.lock_rounded : Icons.lock_open_rounded),
      tooltip: isKept ? l10n.buildRelease : l10n.buildKeep,
      onPressed: () => _builder.toggleKept(part),
    );
  }

  Widget _grid(BuildContext context, AppLocalizations l10n) {
    final classes = _builder.classes;
    final places = _builder.openSpots;
    final meets = [
      for (final one in classes) ...one.section.meets,
      for (final place in places) ...place.spot.meets,
    ];
    final days = daysOf(meets);
    final hours = hoursOf(meets, to: _lastHour);
    final media = MediaQuery.of(context);
    final room = media.size.height - media.padding.vertical - _around;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: _builder.part == null ? null : () => _builder.openPart(null),
      child: SideSwipe(
        onTurn: _builder.part == null ? _builder.turn : (_) {},
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NumerSpace.sm),
          child: Column(
            children: [
              _WeekdayRow(days: days),
              WeekGrid(
                days: days,
                hours: hours,
                hourHeight: max(_minHour, room / (hours.to - hours.from)),
                blocks: [
                  for (final one in classes)
                    for (final (index, meet) in one.section.meets.indexed)
                      _block(context, l10n, one, index, meet),
                  for (final place in places)
                    for (final (index, meet) in place.spot.meets.indexed)
                      _place(context, l10n, place, index, meet),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  WeekBlock _block(
    BuildContext context,
    AppLocalizations l10n,
    BuiltClass one,
    int index,
    ClassMeet meet,
  ) {
    final color = ClassColor(context, one.color);
    final part = _builder.part;
    final isActive = part == one.id;
    final kind = kindText(l10n, one.id.kind);
    return WeekBlock(
      key: (one.id, index),
      meet: meet,
      title: shortCode(one.id.code),
      label: one.section.isFull ? l10n.classFull : kind,
      fill: color.tint,
      isDimmed: part != null && !isActive,
      isKept: _builder.isKept(one.id),
      semantics: [
        one.id.code,
        kind,
        weekdayLong(context, meet.weekday),
        spanText(l10n, meet),
        ?seatsText(l10n, one.section),
      ].join(', '),
      onTap: () => _builder.openPart(isActive ? null : one.id),
    );
  }

  WeekBlock _place(
    BuildContext context,
    AppLocalizations l10n,
    ({int index, ClassSpot spot}) place,
    int index,
    ClassMeet meet,
  ) {
    final color = ClassColor(
      context,
      _builder.courses
          .firstWhere((built) => built.course.code == _builder.part!.code)
          .color,
    );
    final isFull = place.spot.isFull;
    final time =
        '${weekdayLong(context, meet.weekday)} ${clockText(meet.from)}';
    return WeekBlock(
      key: ('place', place.index, index),
      meet: meet,
      title: '',
      label: '',
      isPlace: true,
      fill: color.faint,
      ink: isFull ? color.ink.withValues(alpha: 0.45) : color.ink,
      semantics: [
        l10n.buildMoveHere(time),
        if (isFull) l10n.classFull,
      ].join(', '),
      onTap: () => _builder.moveTo(place.index),
    );
  }

  Widget _foot(BuildContext context) {
    final part = _builder.part;
    final active = _builder.classes.where((one) => one.id == part).firstOrNull;
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: buildDetailHeight,
            child: _Swap(
              shown: active == null ? '' : '$part',
              child: active != null
                  ? PartDetail(builder: _builder, shown: active)
                  : _builder.hasWeek
                  ? WeekTurner(builder: _builder)
                  : const SizedBox.shrink(),
            ),
          ),
          CourseLine(
            courses: _builder.courses,
            selected: part?.code,
            onSelect: _builder.hasWeek ? _openCourse : (_) => _addCourses(),
          ),
          const SizedBox(height: NumerSpace.sm),
        ],
      ),
    );
  }
}

class _WeekdayRow extends StatelessWidget {
  const _WeekdayRow({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _daysHeight,
    child: Row(
      children: [
        const SizedBox(width: weekGutter),
        for (var day = 1; day <= days; day++)
          Expanded(
            child: Text(
              weekdayShort(context, day),
              maxLines: 1,
              textAlign: TextAlign.center,
              style: context.text.label,
            ),
          ),
      ],
    ),
  );
}

// what stands in one place gives way to the other without moving the rest
class _Swap extends StatelessWidget {
  const _Swap({required this.shown, required this.child});

  final String shown;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: NumerMotion.of(context, NumerMotion.base),
    switchInCurve: NumerMotion.enter,
    switchOutCurve: NumerMotion.exit,
    child: SizedBox.expand(key: ValueKey(shown), child: child),
  );
}
