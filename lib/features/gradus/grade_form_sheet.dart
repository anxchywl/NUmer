import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'grade_failure.dart';
import 'grade_form_check.dart';
import 'grade_format.dart';
import 'grade_parts.dart';
import 'grades_overview.dart';
import 'grades_store.dart';

const int _longestName = 40;

// how the form was left when there is more to do than close it
sealed class GradeFormResult {
  const GradeFormResult();
}

class GradeDeleted extends GradeFormResult {
  const GradeDeleted(this.work, this.at);

  final CourseWork work;
  final int at;
}

class GradeLetterWanted extends GradeFormResult {
  const GradeLetterWanted();
}

// null adds a new piece of work
Future<GradeFormResult?> showGradeForm(
  BuildContext context, {
  required String uid,
  required CourseResult? result,
  required String courseId,
  CourseWork? work,
}) => showNumerFormSheet<GradeFormResult>(
  context,
  builder: (_) => _GradeForm(
    uid: uid,
    courseId: courseId,
    others: [
      for (final other in result?.work ?? const <CourseWork>[])
        if (other.id != work?.id) other,
    ],
    at: result?.work.indexWhere((other) => other.id == work?.id) ?? 0,
    work: work,
  ),
);

class _GradeForm extends StatefulWidget {
  const _GradeForm({
    required this.uid,
    required this.courseId,
    required this.others,
    required this.at,
    required this.work,
  });

  final String uid;
  final String courseId;
  final List<CourseWork> others;
  final int at;
  final CourseWork? work;

  @override
  State<_GradeForm> createState() => _GradeFormState();
}

enum _Field { name, score, outOf, weight }

class _GradeFormState extends State<_GradeForm> {
  final _focus = NumerSheetFocusMode();
  final _text = {for (final f in _Field.values) f: TextEditingController()};
  final _given = <_Field, (String, double)>{};
  bool _isFilled = false;
  bool _isSaving = false;
  String? _failure;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isFilled) return;
    _isFilled = true;
    final work = widget.work;
    _text[_Field.name]!.text = work?.name ?? '';
    _fill(_Field.outOf, work?.outOf ?? 100);
    if (work == null) return;
    _fill(_Field.weight, work.weight);
    if (work.score case final score?) _fill(_Field.score, score);
  }

  void _fill(_Field field, double value) {
    final text = formatAmount(AppLocalizations.of(context)!.localeName, value);
    _text[field]!.text = text;
    _given[field] = (text, value);
  }

  @override
  void dispose() {
    for (final controller in _text.values) {
      controller.dispose();
    }
    _focus.dispose();
    super.dispose();
  }

  // a field nobody touched keeps the decimals it does not show
  double? _number(_Field field) {
    final text = _text[field]!.text;
    final given = _given[field];
    return given != null && given.$1 == text ? given.$2 : parseAmount(text);
  }

  bool get _isScoreBroken =>
      _text[_Field.score]!.text.isNotEmpty && _number(_Field.score) == null;

  ({bool isReady, bool isError, String text}) _check(AppLocalizations l10n) =>
      checkGradeForm(
        l10n,
        name: _text[_Field.name]!.text,
        score: _number(_Field.score),
        outOf: _text[_Field.outOf]!.text.isEmpty ? 100 : _number(_Field.outOf),
        weight: _number(_Field.weight),
        weightOfOthers: widget.others.fold(0, (sum, w) => sum + w.weight),
      );

  Future<void> _run(
    Future<bool> Function() write,
    GradeFormResult? left,
  ) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    final kept = await write();
    if (!mounted) return;
    if (kept) return Navigator.pop(context, left);
    setState(() {
      _isSaving = false;
      _failure = gradeFailureText(
        AppLocalizations.of(context)!,
        context.read<GradesStore>(),
        uid: widget.uid,
        courseId: widget.courseId,
      );
    });
  }

  Future<void> _save() {
    final store = context.read<GradesStore>();
    final work = CourseWork(
      id:
          widget.work?.id ??
          'assignment_${DateTime.now().microsecondsSinceEpoch}',
      name: _text[_Field.name]!.text.trim(),
      weight: _number(_Field.weight)!,
      outOf: _number(_Field.outOf) ?? 100,
      score: _number(_Field.score),
    );
    final semester = semesterNameOn(
      AppLocalizations.of(context)!,
      DateTime.now(),
    );
    return _run(
      () => store.saveWork(
        widget.uid,
        widget.courseId,
        work,
        newSemesterName: semester,
      ),
      null,
    );
  }

  Future<void> _delete(CourseWork work) {
    final store = context.read<GradesStore>();
    return _run(
      () => store.deleteWork(widget.uid, widget.courseId, work.id),
      GradeDeleted(work, widget.at),
    );
  }

  void _changed() => setState(() => _failure = null);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isNew = widget.work == null;
    return NumerSheetBody(
      title: isNew ? l10n.gradesAddTitle : l10n.gradesEditTitle,
      focusMode: _focus,
      doneLabel: l10n.focusDone,
      builder: _fields,
      primaryAction: _actions(l10n),
    );
  }

  Widget _actions(AppLocalizations l10n) {
    final work = widget.work;
    final canSave = _check(l10n).isReady && !_isScoreBroken && !_isSaving;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NumerSpace.sm,
      children: [
        FilledButton(
          onPressed: canSave ? _save : null,
          child: Text(work == null ? l10n.gradesAdd : l10n.save),
        ),
        if (work == null)
          TextButton(
            onPressed: () => Navigator.pop(context, const GradeLetterWanted()),
            child: Text(l10n.gradesSetLetter),
          )
        else
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: _isSaving ? null : () => _delete(work),
            child: Text(l10n.gradesDelete),
          ),
      ],
    );
  }

  Widget _fields(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final check = _check(l10n);
    // the three numbers belong together and stay while one of them is typed
    final hidesNumbers = _focus.isTyping && !_focus.hides(_Field.name);
    final hidesName = _focus.hides(_Field.name);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NumerFocusFold(hidden: hidesName, child: _name(l10n)),
        NumerFocusGap(hidden: _focus.isTyping, height: NumerSpace.xl),
        NumerFocusFold(
          hidden: hidesNumbers,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: NumerSpace.lg,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: NumerSpace.md,
                children: [
                  _numberField(
                    _Field.score,
                    l10n.gradesScore,
                    l10n.gradesNotYet,
                  ),
                  _numberField(_Field.outOf, l10n.gradesOutOf, '100'),
                  _numberField(_Field.weight, l10n.gradesWeight, '0'),
                ],
              ),
              GradesHint(
                _failure ?? check.text,
                isError: _failure != null || check.isError,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _name(AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    UnderlineInputBorder line(Color color) =>
        UnderlineInputBorder(borderSide: BorderSide(color: color, width: 1.5));
    return Semantics(
      label: l10n.gradesName,
      child: TextField(
        controller: _text[_Field.name],
        focusNode: _focus.nodeFor(_Field.name),
        onChanged: (_) => _changed(),
        maxLength: _longestName,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.next,
        onSubmitted: (_) => _focus.moveTo(_Field.score),
        style: context.text.figureSmall,
        decoration: InputDecoration(
          filled: false,
          counterText: '',
          hintText: l10n.gradesNameHint,
          hintMaxLines: 1,
          contentPadding: const EdgeInsets.only(bottom: NumerSpace.md),
          enabledBorder: line(scheme.outlineVariant),
          focusedBorder: line(scheme.primary),
        ),
      ),
    );
  }

  Widget _numberField(_Field field, String label, String hint) {
    final isLast = field == _Field.weight;
    return Expanded(
      child: Column(
        spacing: NumerSpace.sm,
        children: [
          Semantics(
            label: label,
            child: TextField(
              controller: _text[field],
              focusNode: _focus.nodeFor(field),
              onChanged: (_) => _changed(),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [gradeNumberFormatter],
              textInputAction: isLast
                  ? TextInputAction.done
                  : TextInputAction.next,
              onSubmitted: (_) => isLast
                  ? _focus.release()
                  : _focus.moveTo(_Field.values[field.index + 1]),
              textAlign: TextAlign.center,
              style: context.text.heading,
              decoration: InputDecoration(
                hintText: hint,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: NumerSpace.xs,
                  vertical: NumerSpace.lg,
                ),
              ),
            ),
          ),
          ExcludeSemantics(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: gradesQuiet(context),
            ),
          ),
        ],
      ),
    );
  }
}
