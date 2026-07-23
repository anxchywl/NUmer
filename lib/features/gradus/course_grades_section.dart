import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';

import 'final_letter_sheet.dart';
import 'grade_failure.dart';
import 'grade_form_sheet.dart';
import 'grade_format.dart';
import 'grade_need.dart';
import 'grade_need_text.dart';
import 'grade_parts.dart';
import 'grades_overview.dart';
import 'grades_store.dart';
import 'hive_transcript_reader.dart';

// the grade of one course and the marked work it comes from
class CourseGradesSection extends StatelessWidget {
  const CourseGradesSection({
    super.key,
    required this.course,
    required this.onSetCredits,
  });

  final Course course;

  // null while the course may not be changed
  final VoidCallback? onSetCredits;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onSetCredits = this.onSetCredits;
    final uid = context.select<AuthController, String>(
      (auth) => auth.currentUser?.uid ?? '',
    );
    final result = context.select<GradesStore, CourseResult?>(
      (store) => store.overview(uid).courseResult(course.id),
    );
    final isAwaiting = context.select<GradesStore, bool>(
      (store) => store.awaitsSemester(uid, course.id),
    );
    final canGrade = const HiveTranscriptReader(gradusScale).accepts(course);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.gradesTitle, style: context.text.heading),
        ),
        const SizedBox(height: NumerSpace.sm),
        if (!canGrade) ...[
          Text(l10n.gradesNeedCredits, style: _quietLine(context)),
          if (onSetCredits != null) ...[
            const SizedBox(height: NumerSpace.md),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: GradesSoftButton(
                label: l10n.gradesSetCredits,
                onTap: onSetCredits,
              ),
            ),
          ],
        ] else if (result == null && isAwaiting)
          Text(l10n.gradesStillSyncing, style: _quietLine(context))
        else ...[
          _head(context, l10n, uid, result),
          for (final work in result?.work ?? const <CourseWork>[])
            _WorkRow(
              work: work,
              onTap: () => _openForm(context, uid, result, work),
            ),
        ],
      ],
    );
  }

  Widget _head(
    BuildContext context,
    AppLocalizations l10n,
    String uid,
    CourseResult? result,
  ) {
    final need = result == null ? null : gradeNeed(result);
    final add = GradesSoftButton(
      label: l10n.gradesAdd,
      onTap: () => _openForm(context, uid, result, null),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: NumerSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NumerSpace.sm,
        children: [
          // the button moves below when a language needs the width
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: NumerSpace.md,
            runSpacing: NumerSpace.sm,
            children: [
              if (result?.letter == null)
                Text(
                  result == null || result.work.isEmpty
                      ? l10n.gradesEmpty(formatCredits(l10n, course.credits!))
                      : l10n.gradesNoneGraded(
                          formatCredits(l10n, course.credits!),
                        ),
                  style: _quietLine(context),
                )
              else if (result!.isChosen)
                NumerPressable(
                  onTap: () => showFinalLetterSheet(
                    context,
                    uid: uid,
                    courseId: course.id,
                    result: result,
                  ),
                  child: _Figure(result: result),
                )
              else
                _Figure(result: result),
              add,
            ],
          ),
          if (need != null)
            Text(gradeNeedText(l10n, need), style: context.text.item),
        ],
      ),
    );
  }

  TextStyle _quietLine(BuildContext context) => context.text.item.copyWith(
    fontWeight: FontWeight.w400,
    color: Theme.of(context).colorScheme.onSurfaceVariant,
  );

  Future<void> _openForm(
    BuildContext context,
    String uid,
    CourseResult? result,
    CourseWork? work,
  ) async {
    final left = await showGradeForm(
      context,
      uid: uid,
      courseId: course.id,
      result: result,
      work: work,
    );
    if (!context.mounted) return;
    switch (left) {
      case null:
        return;
      case GradeLetterWanted():
        await showFinalLetterSheet(
          context,
          uid: uid,
          courseId: course.id,
          result: result,
        );
      case GradeDeleted():
        _offerUndo(context, uid, left);
    }
  }

  void _offerUndo(BuildContext context, String uid, GradeDeleted deleted) {
    final l10n = AppLocalizations.of(context)!;
    final store = context.read<GradesStore>();
    showAppMessage(
      context,
      l10n.gradesDeleted(deleted.work.name),
      actionLabel: l10n.gradesUndo,
      onAction: () async {
        final kept = await store.saveWork(
          uid,
          course.id,
          deleted.work,
          at: deleted.at,
          newSemesterName: semesterNameOn(l10n, DateTime.now()),
        );
        if (kept || !context.mounted) return;
        showAppMessage(
          context,
          gradeFailureText(l10n, store, uid: uid, courseId: course.id),
          isError: true,
        );
      },
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.result});

  final CourseResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final credits = formatCredits(l10n, result.credits);
    final (percent, points) = (result.percent, result.points);
    final source = percent == null || result.isChosen
        ? l10n.gradesFinalLetter
        : '${formatPercent(l10n.localeName, percent)}%';
    final worth = points == null
        ? credits
        : l10n.gradesPoints(formatGpa(l10n.localeName, points), credits);
    return Semantics(
      label: '${result.letter!}, $source, $worth',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: NumerSpace.md,
        children: [
          Text(
            result.letter!,
            style: context.text.figureLarge.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(source, style: context.text.heading),
                Text(worth, style: gradesQuiet(context)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkRow extends StatelessWidget {
  const _WorkRow({required this.work, required this.onTap});

  final CourseWork work;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final score = work.score;
    String amount(double value) => formatAmount(l10n.localeName, value);
    final weight = l10n.gradesWeightOf(amount(work.weight));
    final mark = score == null
        ? l10n.gradesNotYet
        : work.outOf == 100
        ? '${amount(score)}%'
        : l10n.gradesScoreOf(amount(score), amount(work.outOf));
    return NumerPressable(
      onTap: onTap,
      semanticLabel: '${work.name}, $weight, $mark',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: gradesTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: NumerSpace.sm),
          child: Row(
            spacing: NumerSpace.md,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(work.name, style: context.text.itemStrong),
                    Text(weight, style: gradesQuiet(context)),
                  ],
                ),
              ),
              Text(
                mark,
                style: score == null
                    ? context.text.item.copyWith(
                        fontWeight: FontWeight.w400,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      )
                    : context.text.itemStrong,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
