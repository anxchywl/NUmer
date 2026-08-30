import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/custom_color_picker.dart';
import 'package:numer_app/shared/widgets/focus_form.dart';
import 'package:numer_app/shared/widgets/sheet_bar.dart';
import 'package:numer_app/shared/widgets/step_button.dart';
import 'package:numer_app/shared/widgets/underlined_field.dart';

import '../course_credits.dart';
import 'course_swatches.dart';

const _maxName = 32;

// the credits are null until they are changed, so what is stored is never rounded
typedef CourseDraft = ({String name, Color color, double? credits});

// the one form a course is added and edited with
class CourseForm extends StatefulWidget {
  const CourseForm({
    super.key,
    required this.title,
    required this.onSave,
    this.name = '',
    required this.color,
    this.credits = 0,
    this.hasGrades = _never,
    this.onBack,
    this.draft,
    this.rows,
  });

  final String title;
  final Future<void> Function(CourseDraft draft) onSave;
  final String name;
  final Color color;
  final double credits;

  // a course with grades keeps some credits
  final bool Function() hasGrades;

  // null on the first step of a sheet
  final VoidCallback? onBack;

  // changes made before, they outweigh what is stored
  final CourseDraft? draft;

  // what only a course that exists already has
  final List<Widget> Function(CourseDraft draft)? rows;

  static bool _never() => false;

  @override
  State<CourseForm> createState() => _CourseFormState();
}

class _CourseFormState extends State<CourseForm> {
  final _focus = NumerSheetFocusMode();
  late final _name = TextEditingController(
    text: widget.draft?.name ?? widget.name,
  );
  late Color _color = widget.draft?.color ?? widget.color;
  bool _hasPicker = false;
  late double? _credits = widget.draft?.credits;
  bool _isSaving = false;

  @override
  void dispose() {
    _name.dispose();
    _focus.dispose();
    super.dispose();
  }

  // what follows a save is up to the sheet around the form
  Future<void> _save() async {
    setState(() => _isSaving = true);
    _focus.release();
    await widget.onSave((
      name: _name.text.trim(),
      color: _color,
      credits: _credits,
    ));
    if (mounted) setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canSave = _name.text.trim().isNotEmpty && !_isSaving;
    return FocusForm(
      focus: _focus,
      doneLabel: l10n.focusDone,
      bar: Padding(
        padding: const EdgeInsets.only(bottom: NumerSpace.md),
        child: SheetBar(
          title: widget.title,
          hasBack: widget.onBack != null,
          onBack: _isSaving ? null : widget.onBack,
          actions: [
            SheetBarAction(
              icon: Icons.check_rounded,
              tooltip: l10n.save,
              onPressed: canSave ? _save : null,
            ),
          ],
        ),
      ),
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _nameField(context),
          NumerFocusFold(
            hidden: _focus.hidesChrome,
            animateSize: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: NumerSpace.lg),
                _swatches(),
                _picker(context),
                const SizedBox(height: NumerSpace.sm),
                _creditsRow(context),
                ...?widget.rows?.call((
                  name: _name.text,
                  color: _color,
                  credits: _credits,
                )),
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
    onChanged: (_) => setState(() {}),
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
    final credits = _credits ?? widget.credits;
    final amount = NumberFormat.decimalPattern(l10n.localeName).format(credits);
    VoidCallback? step(int by) {
      final next = stepCredits(credits, by, hasGrades: widget.hasGrades());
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
