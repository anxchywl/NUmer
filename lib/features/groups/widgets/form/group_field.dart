import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

const maxGroupNameLength = 32;
const maxGroupDescriptionLength = 64;

final groupNameFormatters = <TextInputFormatter>[
  FilteringTextInputFormatter.allow(RegExp(r'[\p{L}\p{N} ]', unicode: true)),
  LengthLimitingTextInputFormatter(maxGroupNameLength),
];

final groupDescriptionFormatters = <TextInputFormatter>[
  FilteringTextInputFormatter.allow(RegExp(r'[\p{L}\p{N}\s]', unicode: true)),
  LengthLimitingTextInputFormatter(maxGroupDescriptionLength),
];

// the filled field of the groups pages, one shade off the page
InputDecoration groupFieldDecoration(
  BuildContext context, {
  String? label,
  String? hint,
  String? error,
  String? helper,
  IconData? icon,
}) {
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;
  final fields = theme.inputDecorationTheme;
  InputBorder? rounded(InputBorder? border) => border is OutlineInputBorder
      ? border.copyWith(borderRadius: BorderRadius.circular(NumerRadius.lg))
      : border;
  return InputDecoration(
    labelText: label,
    hintText: hint,
    errorText: error,
    errorMaxLines: 3,
    helperText: helper,
    helperMaxLines: 3,
    alignLabelWithHint: true,
    floatingLabelBehavior: FloatingLabelBehavior.always,
    prefixIcon: icon == null ? null : Icon(icon),
    filled: true,
    fillColor: scheme.surfaceContainerLow,
    contentPadding: const EdgeInsets.symmetric(
      // the border adds the rest of 16
      horizontal: NumerSpace.md,
      vertical: 14,
    ),
    border: rounded(fields.border),
    enabledBorder: rounded(fields.enabledBorder),
    disabledBorder: rounded(fields.enabledBorder),
    focusedBorder: rounded(fields.focusedBorder),
    errorBorder: rounded(fields.errorBorder),
    focusedErrorBorder: rounded(fields.focusedErrorBorder),
  );
}

class GroupFormLabel extends StatelessWidget {
  const GroupFormLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: NumerSpace.sm),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: context.text.itemStrong.copyWith(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    ),
  );
}

// a label over the field and how much fits, under it
class GroupTextField extends StatelessWidget {
  const GroupTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.hint,
    required this.formatters,
    this.enabled = true,
    this.maxLength,
    this.maxLines = 1,
    this.capitalization = TextCapitalization.none,
    this.error,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final List<TextInputFormatter> formatters;
  final bool enabled;
  final int? maxLength;
  final int maxLines;
  final TextCapitalization capitalization;
  final String? error;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(child: GroupFormLabel(label)),
        Semantics(
          label: label,
          child: TextField(
            controller: controller,
            enabled: enabled,
            onChanged: (_) => onChanged?.call(),
            maxLength: maxLength,
            minLines: maxLines,
            maxLines: maxLines,
            textCapitalization: capitalization,
            inputFormatters: formatters,
            style: context.text.heading.copyWith(
              fontWeight: FontWeight.w400,
              color: enabled ? scheme.onSurface : scheme.onSurfaceVariant,
            ),
            decoration: groupFieldDecoration(
              context,
              hint: hint,
              error: error,
            ).copyWith(counterStyle: context.text.label),
          ),
        ),
      ],
    );
  }
}
