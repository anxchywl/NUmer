import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/grade_storage.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/color_picker_button.dart';
import 'package:numer_app/shared/widgets/step_button.dart';
import 'package:numer_app/shared/widgets/underlined_field.dart';

import '../course.dart';
import '../course_credits.dart';
import 'course_swatches.dart';

const _maxName = 32;

Future<void> showEditCourseDialog(BuildContext context, Course course) {
  final live = context.read<AppState>().courses.firstWhere(
    (c) => c.id == course.id,
    orElse: () => course,
  );
  return showNumerFormSheet<void>(
    context,
    builder: (_) => _EditCourseSheet(course: live),
  );
}

class _EditCourseSheet extends StatefulWidget {
  const _EditCourseSheet({required this.course});

  final Course course;

  @override
  State<_EditCourseSheet> createState() => _EditCourseSheetState();
}

class _EditCourseSheetState extends State<_EditCourseSheet> {
  final _focus = NumerSheetFocusMode();
  late final _name = TextEditingController(text: widget.course.name);
  late Color _color = widget.course.color;
  bool _hasPicker = false;

  // null until it is changed, so what is stored is never rounded
  double? _credits;

  bool get _hasGrades => GradeStorage.hasCourseGrade(widget.course.id);

  @override
  void dispose() {
    _name.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final navigator = Navigator.of(context);
    final state = context.read<AppState>();
    final live = state.courses.firstWhere(
      (course) => course.id == widget.course.id,
      orElse: () => widget.course,
    );
    // a grade may have come from another device while the sheet was open
    final losesGrades = _credits == 0 && _hasGrades;
    await state.updateCourse(
      live.copyWith(
        name: name,
        colorValue: _color.toARGB32(),
        credits: losesGrades ? null : _credits,
      ),
    );
    if (mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return NumerSheetBody(
      title: l10n.editCourse,
      focusMode: _focus,
      doneLabel: l10n.focusDone,
      primaryAction: FilledButton(onPressed: _save, child: Text(l10n.save)),
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _nameField(context),
          NumerFocusFold(
            hidden: _focus.hidesChrome,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: NumerSpace.lg),
                _swatches(),
                _picker(context),
                const SizedBox(height: NumerSpace.sm),
                _creditsRow(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _nameField(BuildContext context) => TextField(
    controller: _name,
    focusNode: _focus.nodeFor('name'),
    style: context.text.heading,
    textCapitalization: TextCapitalization.words,
    inputFormatters: [
      LengthLimitingTextInputFormatter(_maxName),
      FilteringTextInputFormatter.allow(
        RegExp(r'[\p{L}\p{N} ]', unicode: true),
      ),
    ],
    decoration: underlinedField(
      context,
      label: AppLocalizations.of(context)!.courseName,
    ),
  );

  Widget _swatches() => CourseSwatches(
    color: _color,
    onPick: (color) => setState(() {
      _color = color;
      _hasPicker = false;
    }),
    onCustom: () => setState(() => _hasPicker = !_hasPicker),
  );

  Widget _creditsRow(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final credits = _credits ?? widget.course.credits ?? 0;
    final amount = NumberFormat.decimalPattern(l10n.localeName).format(credits);
    VoidCallback? step(int by) {
      final next = stepCredits(credits, by, hasGrades: _hasGrades);
      return next == null ? null : () => setState(() => _credits = next);
    }

    return Row(
      children: [
        Expanded(
          child: Text(l10n.courseCredits, style: context.text.itemStrong),
        ),
        StepButton(
          icon: Icons.remove_rounded,
          label: l10n.creditsFewer,
          onTap: step(-1),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 64),
          child: Text(
            amount,
            semanticsLabel: l10n.homeGpaCredits(credits, amount),
            textAlign: TextAlign.center,
            style: context.text.itemStrong,
          ),
        ),
        StepButton(
          icon: Icons.add_rounded,
          label: l10n.creditsMore,
          onTap: step(1),
        ),
      ],
    );
  }

  Widget _picker(BuildContext context) => AnimatedCrossFade(
    duration: NumerMotion.of(context, NumerMotion.slow),
    crossFadeState: _hasPicker
        ? CrossFadeState.showSecond
        : CrossFadeState.showFirst,
    firstChild: const SizedBox(width: double.infinity),
    secondChild: Padding(
      padding: const EdgeInsets.only(top: NumerSpace.lg),
      child: CustomColorPicker(
        initial: _color,
        onChanged: (color) => setState(() => _color = color),
      ),
    ),
  );
}
