import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../weeks/week_builder.dart';
import '../weeks/week_slots.dart';
import '../weeks/week_solver.dart';
import 'build_detail.dart';
import 'class_texts.dart';
import 'course_line.dart';
import 'reveal.dart';

const _choiceHeight = 48.0;

// all that changes the week, in reach of the thumb: its courses and the wishes,
// or the class being placed and the parts of its course
class BuildFoot extends StatelessWidget {
  const BuildFoot({
    super.key,
    required this.builder,
    required this.seatsAt,
    required this.today,
    required this.onCourses,
  });

  final WeekBuilder builder;

  // when the registrar counted the seats
  final DateTime seatsAt;
  final DateTime today;
  final VoidCallback onCourses;

  void _openCourse(String code) {
    if (builder.part?.code == code) return builder.openPart(null);
    final first = builder.classes.where((one) => one.id.code == code);
    // a course without sections has nothing to move, only the list shows it
    if (first.isEmpty) return onCourses();
    builder.openPart(first.first.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final part = builder.part;
    final active = builder.classes.where((one) => one.id == part).firstOrNull;
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CourseLine(
            courses: builder.courses,
            selected: part?.code,
            onSelect: builder.hasWeek ? _openCourse : (_) => onCourses(),
          ),
          Reveal(
            child: active == null
                ? null
                : SizedBox(
                    height: buildDetailHeight,
                    child: _Swap(
                      shown: '$part',
                      child: PartDetail(
                        builder: builder,
                        shown: active,
                        seatsAt: seatsAt,
                        today: today,
                      ),
                    ),
                  ),
          ),
          Reveal(
            child: !builder.hasWeek && active == null
                ? null
                : SizedBox(
                    height: _choiceHeight,
                    child: _Swap(
                      shown: part?.code ?? '',
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: NumerSpace.sm,
                        ),
                        child: part == null
                            ? _wishes(l10n)
                            : _kinds(l10n, part),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: NumerSpace.sm),
        ],
      ),
    );
  }

  Widget _wishes(AppLocalizations l10n) => NumerModeSwitch(
    labels: [
      l10n.buildFewerDays,
      l10n.buildMornings,
      l10n.buildLaterStart,
      l10n.buildFewerGaps,
    ],
    selected: builder.way?.index ?? -1,
    onSelect: (index) => builder.choose(WeekWay.values[index]),
  );

  Widget _kinds(AppLocalizations l10n, PartId part) {
    final kinds = [
      for (final one
          in builder.courses
              .firstWhere((built) => built.course.code == part.code)
              .course
              .parts)
        if (one.sections.isNotEmpty) one.kind,
    ];
    return Row(
      children: [
        Expanded(
          child: NumerModeSwitch(
            labels: [for (final kind in kinds) kindText(l10n, kind)],
            selected: kinds.indexOf(part.kind),
            onSelect: (index) =>
                builder.openPart((code: part.code, kind: kinds[index])),
          ),
        ),
        NumerIconAction(
          icon: const Icon(Icons.close_rounded),
          tooltip: l10n.courseRemove,
          onPressed: () => builder.remove(part.code),
        ),
      ],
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
