import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/underlined_field.dart';
import 'package:numer_app/shared/widgets/color_picker_button.dart';

import '../course.dart';
import '../course_format.dart';

const _maxName = 32;
const _swatchSize = 36.0;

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
    await context.read<AppState>().updateCourse(
      widget.course.copyWith(name: name, colorValue: _color.toARGB32()),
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
                const SizedBox(height: NumerSpace.xl),
                _swatches(),
                _picker(context),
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

  Widget _swatches() => Wrap(
    spacing: NumerSpace.md,
    runSpacing: NumerSpace.md,
    children: [
      for (final color in courseColorChoices)
        GestureDetector(
          onTap: () => setState(() {
            _color = color;
            _hasPicker = false;
          }),
          child: Container(
            width: _swatchSize,
            height: _swatchSize,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: _color.toARGB32() == color.toARGB32()
                  ? Border.all(
                      width: 3,
                      color: Theme.of(context).colorScheme.onSurface,
                    )
                  : null,
            ),
          ),
        ),
      ColorPickerButton(
        color: _color,
        onCustomTap: () => setState(() => _hasPicker = !_hasPicker),
        onColorPicked: (color) => setState(() => _color = color),
      ),
    ],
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
