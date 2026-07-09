import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'current_semester_sheet.dart';
import 'gpa_semester_list.dart';
import 'grade_parts.dart';
import 'grades_overview.dart';
import 'grades_store.dart';
import 'target_sheet.dart';

const double _sidePadding = 18;

class GpaScreen extends StatelessWidget {
  const GpaScreen({
    super.key,
    required this.onOpenCourse,
    required this.onEditSemesters,
  });

  final void Function(BuildContext context, String courseId) onOpenCourse;

  // opens the gradus module, which owns semesters and the syllabus import
  final void Function(BuildContext context) onEditSemesters;

  @override
  Widget build(BuildContext context) {
    final uid = context.select<AuthController, String>(
      (auth) => auth.currentUser?.uid ?? '',
    );
    final overview = context.watch<GradesStore>().overview(uid);
    final hasCourses = overview.semesters.any((s) => s.courses.isNotEmpty);
    return NumerModuleScaffold(
      title: AppLocalizations.of(context)!.moduleGradusTitle,
      body: hasCourses ? _content(context, uid, overview) : _empty(context),
    );
  }

  Widget _content(BuildContext context, String uid, GradesOverview overview) {
    final l10n = AppLocalizations.of(context)!;
    final current = overview.current!;
    final (target, cgpa) = (overview.target, overview.cgpa);
    String gpa(double value) => formatGpa(l10n.localeName, value);
    return ListView(
      padding: EdgeInsets.fromLTRB(
        _sidePadding,
        NumerSpace.sm,
        _sidePadding,
        NumerSpace.xxl + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        _CurrentGpa(semester: current, target: target),
        const SizedBox(height: NumerSpace.md),
        GradesLine(
          title: l10n.homeGpaTarget,
          value: target == null ? l10n.gpaTargetNotSet : gpa(target),
          onTap: () => showTargetSheet(context, uid),
        ),
        const _Hairline(),
        GradesLine(
          title: l10n.gpaAllSemesters,
          value: cgpa == null ? l10n.gradesNotYet : gpa(cgpa),
        ),
        if (overview.semesters.length > 1) ...[
          const _Hairline(),
          GradesLine(
            title: l10n.gpaCurrentSemester,
            value: semesterTitle(l10n, current),
            onTap: () =>
                showCurrentSemesterSheet(context, uid: uid, overview: overview),
          ),
        ],
        for (final semester in overview.semesters)
          GpaSemesterList(
            semester: semester,
            onOpenCourse: (id) => onOpenCourse(context, id),
          ),
        const SizedBox(height: NumerSpace.xl),
        _editSemesters(context),
      ],
    );
  }

  Widget _empty(BuildContext context) => Column(
    children: [
      Expanded(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(_sidePadding),
            child: Text(
              AppLocalizations.of(context)!.homeGpaEmpty,
              textAlign: TextAlign.center,
              style: context.text.heading.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
      SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: _sidePadding,
            vertical: NumerSpace.lg,
          ),
          child: _editSemesters(context),
        ),
      ),
    ],
  );

  Widget _editSemesters(BuildContext context) => NumerPressable(
    onTap: () => onEditSemesters(context),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: gradesTarget),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: Text(
          AppLocalizations.of(context)!.gpaEditSemesters,
          style: context.text.item.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    ),
  );
}

class _Hairline extends StatelessWidget {
  const _Hairline();

  @override
  Widget build(BuildContext context) => Divider(
    height: 1,
    thickness: 1,
    color: Theme.of(context).colorScheme.outlineVariant,
  );
}

class _CurrentGpa extends StatelessWidget {
  const _CurrentGpa({required this.semester, required this.target});

  final SemesterResult semester;
  final double? target;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final gpa = semester.gpa;
    final quiet = context.text.item.copyWith(
      fontWeight: FontWeight.w400,
      color: scheme.onSurfaceVariant,
    );
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(semesterTitle(l10n, semester), style: gradesQuiet(context)),
          if (gpa == null)
            Text(
              semester.courses.every((course) => course.letter == null)
                  ? l10n.homeGpaEmpty
                  : l10n.homeGpaNone,
              style: context.text.heading,
            )
          else ...[
            Text.rich(
              TextSpan(
                text: formatGpa(l10n.localeName, gpa),
                style: context.text.figureLarge.copyWith(color: scheme.primary),
                children: [
                  TextSpan(
                    text: '  ${gpaLetter(gpa)}',
                    style: context.text.figureSmall.copyWith(
                      fontWeight: FontWeight.w500,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (target case final target?)
              Text(_gap(l10n, gpa, target), style: quiet),
          ],
        ],
      ),
    );
  }

  String _gap(AppLocalizations l10n, double gpa, double target) {
    final over = gpaHundredths(gpa) - gpaHundredths(target);
    if (over == 0) return l10n.homeGpaOnTarget;
    final gap = formatGpa(l10n.localeName, over.abs() / 100);
    return over > 0
        ? l10n.homeGpaAboveTarget(gap)
        : l10n.homeGpaBelowTarget(gap);
  }
}
