import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/custom_color_picker.dart';
import 'package:numer_app/shared/widgets/step_button.dart';
import 'package:numer_app/shared/widgets/underlined_field.dart';

import '../course_credits.dart';
import '../course_format.dart';
import 'course_swatches.dart';

const _maxName = 32;
const _levels = 5;

// the credits are null until they are changed, so what is stored is never rounded
typedef CourseDraft = ({String name, Color color, double? credits, int level});

// the one form a course is added and edited with
class CourseSheet extends StatefulWidget {
  const CourseSheet({
    super.key,
    required this.title,
    required this.onSave,
    this.name = '',
    required this.color,
    this.credits = 0,
    this.hasGrades = _never,
    this.asksLevel = false,
    this.rows = const [],
  });

  final String title;
  final Future<void> Function(CourseDraft draft) onSave;
  final String name;
  final Color color;
  final double credits;

  // a course with grades keeps some credits
  final bool Function() hasGrades;

  // how much is known already, it sets the first weekly goal
  final bool asksLevel;

  // what only a course that exists already has
  final List<Widget> rows;

  static bool _never() => false;

  @override
  State<CourseSheet> createState() => _CourseSheetState();
}

class _CourseSheetState extends State<CourseSheet> {
  final _focus = NumerSheetFocusMode();
  late final _name = TextEditingController(text: widget.name);
  late Color _color = widget.color;
  bool _hasPicker = false;
  double? _credits;
  int _level = 3;

  @override
  void dispose() {
    _name.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final navigator = Navigator.of(context);
    await widget.onSave((
      name: _name.text.trim(),
      color: _color,
      credits: _credits,
      level: _level,
    ));
    if (mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return NumerSheetBody(
      title: widget.title,
      focusMode: _focus,
      doneLabel: l10n.focusDone,
      primaryAction: FilledButton(
        onPressed: _name.text.trim().isEmpty ? null : _save,
        child: Text(l10n.save),
      ),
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
                if (widget.asksLevel) _levelSection(context),
                ...widget.rows,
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

  Widget _levelSection(BuildContext context) => AnimatedCrossFade(
    duration: NumerMotion.of(context, NumerMotion.slow),
    crossFadeState: (_credits ?? widget.credits) > 0
        ? CrossFadeState.showSecond
        : CrossFadeState.showFirst,
    firstChild: const SizedBox(width: double.infinity),
    secondChild: Padding(
      padding: const EdgeInsets.only(top: NumerSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppLocalizations.of(context)!.experienceLevel,
            style: context.text.itemStrong,
          ),
          Slider(
            min: 1,
            max: _levels.toDouble(),
            divisions: _levels - 1,
            value: _level.toDouble(),
            semanticFormatterCallback: (level) =>
                expShortLabel(context, level.round()),
            onChanged: (level) => setState(() => _level = level.round()),
          ),
          Text(
            expShortLabel(context, _level),
            style: context.text.label.copyWith(fontWeight: FontWeight.w400),
          ),
        ],
      ),
    ),
  );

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
