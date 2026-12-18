import 'dart:math';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../data/class_timetable.dart';
import '../weeks/week_builder.dart';
import '../weeks/week_slots.dart';
import '../weeks/week_solver.dart';
import 'build_detail.dart';
import 'class_colors.dart';
import 'class_texts.dart';
import 'course_line.dart';
import 'week_grid.dart';
import 'week_stage.dart';

const _topHeight = 48.0;
const _minHour = 40.0;
const _lastHour = 18;

// what stands around the grid, the hours share the rest of the screen
const _around = 308.0;

// why there is no week to show, null when there is one
String? unbuiltNote(AppLocalizations l10n, WeekBuilder builder) {
  if (builder.courses.isEmpty) return l10n.studyNothingYet;
  if (builder.hasWeek) return null;
  final codes = builder.inTheWay;
  return codes.isEmpty
      ? l10n.buildNoWeek
      : l10n.buildNoWeekWith(codes.join(', '));
}

StagedWeek builtWeek(BuildContext context, WeekBuilder builder) {
  final l10n = AppLocalizations.of(context)!;
  final classes = builder.classes;
  final places = builder.openSpots;
  final meets = [
    for (final one in classes) ...one.section.meets,
    for (final place in places) ...place.spot.meets,
  ];
  final hours = hoursOf(meets, to: _lastHour);
  final media = MediaQuery.of(context);
  final room = media.size.height - media.padding.vertical - _around;
  return StagedWeek(
    days: daysOf(meets),
    hours: hours,
    hourHeight: max(_minHour, room / (hours.to - hours.from)),
    blocks: [
      for (final one in classes)
        for (final (index, meet) in one.section.meets.indexed)
          _block(context, l10n, builder, one, index, meet),
      for (final place in places)
        for (final (index, meet) in place.spot.meets.indexed)
          _place(context, l10n, builder, place, index, meet),
    ],
  );
}

WeekBlock _block(
  BuildContext context,
  AppLocalizations l10n,
  WeekBuilder builder,
  BuiltClass one,
  int index,
  ClassMeet meet,
) {
  final color = ClassColor(context, one.color);
  final part = builder.part;
  final isActive = part == one.id;
  final kind = kindText(l10n, one.id.kind);
  return WeekBlock(
    key: blockKey(one.id.code, one.id.kind, index),
    meet: meet,
    title: shortCode(one.id.code),
    label: one.section.isFull ? l10n.classFull : kind,
    fill: color.tint,
    isDimmed: part != null && !isActive,
    semantics: [
      one.id.code,
      kind,
      weekdayLong(context, meet.weekday),
      spanText(l10n, meet),
      ?seatsText(l10n, one.section),
    ].join(', '),
    onTap: () => builder.openPart(isActive ? null : one.id),
  );
}

WeekBlock _place(
  BuildContext context,
  AppLocalizations l10n,
  WeekBuilder builder,
  ({int index, ClassSpot spot}) place,
  int index,
  ClassMeet meet,
) {
  final color = ClassColor(
    context,
    builder.courses
        .firstWhere((built) => built.course.code == builder.part!.code)
        .color,
  );
  final isFull = place.spot.isFull;
  final time = '${weekdayLong(context, meet.weekday)} ${clockText(meet.from)}';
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
    onTap: () => builder.moveTo(place.index),
  );
}

// the orders of the weeks, or the parts of the course being placed
class BuildTop extends StatelessWidget {
  const BuildTop({super.key, required this.builder});

  final WeekBuilder builder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final part = builder.part;
    return SizedBox(
      height: _topHeight,
      child: _Swap(
        shown: part?.code ?? '',
        child: part == null ? _ways(l10n) : _kinds(l10n, part),
      ),
    );
  }

  Widget _ways(AppLocalizations l10n) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: NumerSpace.sm),
    child: NumerModeSwitch(
      labels: [l10n.buildFewerDays, l10n.buildLaterStart, l10n.buildFewerGaps],
      selected: builder.way?.index ?? -1,
      onSelect: (index) => builder.choose(WeekWay.values[index]),
    ),
  );

  Widget _kinds(AppLocalizations l10n, PartId part) {
    final parts = builder.courses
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
                          builder.openPart((code: part.code, kind: one.kind)),
                    ),
              ],
            ),
          ),
        ),
        const SizedBox(width: NumerSpace.sm),
      ],
    );
  }
}

class BuildFoot extends StatelessWidget {
  const BuildFoot({super.key, required this.builder, required this.onCourses});

  final WeekBuilder builder;
  final VoidCallback onCourses;

  void _openCourse(String code) {
    if (builder.part?.code == code) return builder.openPart(null);
    final first = builder.classes.where((one) => one.id.code == code);
    if (first.isNotEmpty) builder.openPart(first.first.id);
  }

  @override
  Widget build(BuildContext context) {
    final part = builder.part;
    final active = builder.classes.where((one) => one.id == part).firstOrNull;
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
                  ? PartDetail(builder: builder, shown: active)
                  : builder.hasWeek
                  ? WeekTurner(builder: builder)
                  : const SizedBox.shrink(),
            ),
          ),
          CourseLine(
            courses: builder.courses,
            selected: part?.code,
            onSelect: builder.hasWeek ? _openCourse : (_) => onCourses(),
          ),
          const SizedBox(height: NumerSpace.sm),
        ],
      ),
    );
  }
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
