import 'dart:math';

import 'package:flutter/material.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../data/class_timetable.dart';
import '../weeks/week_builder.dart';
import '../weeks/week_slots.dart';
import 'build_detail.dart';
import 'class_colors.dart';
import 'class_texts.dart';
import 'week_block.dart';
import 'week_grid.dart';
import 'week_stage.dart';

const _minHour = 40.0;
const _lastHour = 18;

// what stands around the grid, the hours share the rest of the screen
const _around = 140.0;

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
  final room =
      media.size.height -
      media.padding.vertical -
      _around -
      (builder.part == null ? 0 : buildDetailHeight + buildKindsHeight);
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
    label: kind,
    over: one.section.isFull ? l10n.classFull : null,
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
    over: isFull ? l10n.classFull : null,
    fill: color.faint,
    ink: isFull ? color.ink.withValues(alpha: 0.45) : color.ink,
    semantics: [
      l10n.buildMoveHere(time),
      if (isFull) l10n.classFull,
    ].join(', '),
    onTap: () => builder.moveTo(place.index),
  );
}
