import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'grade_form_check.dart';
import 'grade_format.dart';
import 'grade_need.dart';
import 'grade_parts.dart';
import 'grades_overview.dart';
import 'grades_store.dart';

const int _highest = 400;
const int _suggested = 350;
const double _fieldWidth = 128;

Future<void> showTargetSheet(BuildContext context, String uid) =>
    showNumerFormSheet<void>(context, builder: (_) => _TargetForm(uid: uid));

class _TargetForm extends StatefulWidget {
  const _TargetForm({required this.uid});

  final String uid;

  @override
  State<_TargetForm> createState() => _TargetFormState();
}

class _TargetFormState extends State<_TargetForm> {
  final _focus = NumerSheetFocusMode();
  final _text = TextEditingController();
  late final double? _target = context.read<GradesStore>().target(widget.uid);
  bool _isFilled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isFilled) return;
    _isFilled = true;
    final target = _target;
    _show(target == null ? _suggested : gpaHundredths(target));
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  String _format(int value) =>
      formatGpa(AppLocalizations.of(context)!.localeName, value / 100);

  void _show(int value) => _text.text = _format(value);

  // a new target replaces the shown one, it is rarely edited by a digit
  void _selectAll() => _text.selection = TextSelection(
    baseOffset: 0,
    extentOffset: _text.text.length,
  );

  // null while the field holds no gpa
  int? get _value {
    final typed = parseAmount(_text.text);
    if (typed == null) return null;
    final value = hundredths(typed);
    return value > 0 && value <= _highest ? value : null;
  }

  void _step(int by) => setState(() {
    final value = _value;
    _show(value == null ? _suggested : (value + by).clamp(1, _highest));
  });

  Future<void> _keep(double? target) async {
    await context.read<GradesStore>().setTarget(widget.uid, target);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final value = _value;
    return NumerSheetBody(
      title: l10n.homeGpaTarget,
      focusMode: _focus,
      builder: _field,
      primaryAction: ListenableBuilder(
        listenable: _focus,
        builder: (context, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton(
              onPressed: value == null ? null : () => _keep(value / 100),
              child: Text(l10n.save),
            ),
            if (_target != null)
              NumerFocusFold(
                hidden: _focus.isTyping,
                child: Padding(
                  padding: const EdgeInsets.only(top: NumerSpace.sm),
                  child: TextButton(
                    onPressed: () => _keep(null),
                    child: Text(l10n.gpaTargetClear),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _field(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isWrong = _text.text.isNotEmpty && _value == null;
    return Column(
      spacing: NumerSpace.md,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: NumerSpace.lg,
          children: [
            if (!_focus.isTyping)
              _stepper(Icons.remove, l10n.gpaTargetLower, -1),
            SizedBox(
              width: _fieldWidth,
              child: Semantics(
                label: l10n.homeGpaTarget,
                child: TextField(
                  controller: _text,
                  focusNode: _focus.nodeFor('target'),
                  onTap: _selectAll,
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _focus.release(),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [gradeNumberFormatter],
                  textInputAction: TextInputAction.done,
                  textAlign: TextAlign.center,
                  style: context.text.figure,
                  decoration: InputDecoration(
                    hintText: _format(_suggested),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: NumerSpace.md,
                    ),
                  ),
                ),
              ),
            ),
            if (!_focus.isTyping) _stepper(Icons.add, l10n.gpaTargetRaise, 1),
          ],
        ),
        GradesHint(l10n.gpaTargetHint, isError: isWrong),
      ],
    );
  }

  Widget _stepper(IconData icon, String label, int by) => NumerPressable(
    semanticLabel: label,
    onTap: () => _step(by),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(dimension: gradesTarget, child: Icon(icon)),
    ),
  );
}
