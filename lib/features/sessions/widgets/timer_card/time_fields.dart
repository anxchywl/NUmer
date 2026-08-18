import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

const double _width = 88;
const double _height = 48;
const int _digits = 2;
const double _hintOpacity = 0.6;
const double _disabledOpacity = 0.4;
// the scroll view keeps this much below the field free, the done button sits there
const double _roomBelow = 120;

// the text of the three fields, which outlives them while another mode is shown
class TimeEntry {
  final fields = List.generate(3, (_) => TextEditingController());

  int get seconds => fields.fold(
    0,
    (total, field) => total * 60 + (int.tryParse(field.text) ?? 0),
  );

  bool get isEmpty => fields.every((field) => field.text.isEmpty);

  void fill(int seconds) {
    final parts = [seconds ~/ 3600, seconds % 3600 ~/ 60, seconds % 60];
    for (final (index, part) in parts.indexed) {
      fields[index].text = part == 0 ? '' : '$part';
    }
  }

  void dispose() {
    for (final field in fields) {
      field.dispose();
    }
  }
}

class TimeFields extends StatelessWidget {
  const TimeFields({
    super.key,
    required this.entry,
    required this.focus,
    required this.enabled,
    required this.onChanged,
  });

  final TimeEntry entry;
  final NumerSheetFocusMode focus;
  final bool enabled;
  final VoidCallback onChanged;

  FocusNode _node(int index) => focus.nodeFor(index);

  void _moveTo(int index) {
    _node(index).requestFocus();
    final field = entry.fields[index];
    field.selection = TextSelection.collapsed(offset: field.text.length);
  }

  void _typed(int index, String value) {
    onChanged();
    if (value.isEmpty && index > 0) {
      if (entry.fields[index - 1].text.isNotEmpty) _moveTo(index - 1);
    } else if (value.length == _digits && index < entry.fields.length - 1) {
      _moveTo(index + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final labels = [
      l10n.sessionHours,
      l10n.sessionMinutes,
      l10n.sessionSeconds,
    ];
    return AnimatedOpacity(
      duration: NumerMotion.fast,
      opacity: enabled ? 1 : _disabledOpacity,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: NumerSpace.md,
        children: [
          for (final (index, label) in labels.indexed)
            Flexible(child: _column(context, index, label)),
        ],
      ),
    );
  }

  Widget _column(BuildContext context, int index, String label) =>
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _width),
        child: Column(
          spacing: NumerSpace.xs,
          children: [
            Semantics(label: label, child: _field(context, index)),
            ExcludeSemantics(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label, style: context.text.meta),
              ),
            ),
          ],
        ),
      );

  Widget _field(BuildContext context, int index) {
    final scheme = Theme.of(context).colorScheme;
    final style = context.text.figureSmall;
    OutlineInputBorder border(BorderSide side) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(NumerRadius.field),
      borderSide: side,
    );
    return SizedBox(
      height: _height,
      child: TextField(
        controller: entry.fields[index],
        focusNode: _node(index),
        enabled: enabled,
        textAlign: TextAlign.center,
        style: style,
        keyboardType: TextInputType.number,
        textInputAction: index == 2
            ? TextInputAction.done
            : TextInputAction.next,
        scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, _roomBelow),
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(_digits),
        ],
        onChanged: (value) => _typed(index, value),
        decoration: InputDecoration(
          // read out it would run into the label of the field
          hint: ExcludeSemantics(
            child: Text(
              '0',
              textAlign: TextAlign.center,
              style: style.copyWith(
                color: scheme.onSurfaceVariant.withValues(alpha: _hintOpacity),
              ),
            ),
          ),
          filled: true,
          fillColor: scheme.surfaceContainerHigh,
          contentPadding: EdgeInsets.zero,
          border: border(BorderSide.none),
          enabledBorder: border(BorderSide.none),
          disabledBorder: border(BorderSide.none),
          focusedBorder: border(BorderSide(color: scheme.primary, width: 2)),
        ),
      ),
    );
  }
}
