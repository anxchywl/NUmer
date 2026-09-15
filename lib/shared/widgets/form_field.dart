import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

// the filled field of the forms, one shade off the page
InputDecoration formFieldDecoration(
  BuildContext context, {
  String? label,
  String? hint,
  String? error,
  String? helper,
  IconData? icon,
  bool isOnSheet = false,
}) {
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;
  final fields = theme.inputDecorationTheme;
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
    fillColor: isOnSheet ? scheme.surface : scheme.surfaceContainerLow,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: NumerSpace.lg,
      vertical: 14,
    ),
    border: fields.border,
    enabledBorder: fields.enabledBorder,
    disabledBorder: fields.enabledBorder,
    focusedBorder: fields.focusedBorder,
    errorBorder: fields.errorBorder,
    focusedErrorBorder: fields.focusedErrorBorder,
  );
}

class FormLabel extends StatelessWidget {
  const FormLabel(this.text, {super.key, this.count});

  final String text;

  // how many there are or how much is used, quiet beside the name
  final String? count;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: NumerSpace.sm),
    child: Semantics(
      header: true,
      child: Text.rich(
        TextSpan(
          text: text,
          children: [
            if (count case final count?)
              TextSpan(text: '  $count', style: context.text.label),
          ],
        ),
        style: context.text.itemStrong.copyWith(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    ),
  );
}

// over the field its label and how much of the room is used, or nothing without a label
class LabeledTextField extends StatelessWidget {
  const LabeledTextField({
    super.key,
    this.label,
    required this.controller,
    required this.hint,
    required this.formatters,
    this.enabled = true,
    required this.maxLength,
    this.maxLines = 1,
    this.capitalization = TextCapitalization.none,
    this.error,
    this.focusNode,
    this.onSubmitted,
    this.isOnSheet = false,
    this.validator,
    this.autofocus = false,
  });

  // without one the hint alone says what to enter
  final String? label;
  final TextEditingController controller;
  final String hint;
  final List<TextInputFormatter> formatters;
  final bool enabled;
  final int maxLength;
  final int maxLines;
  final TextCapitalization capitalization;
  final String? error;
  final FocusNode? focusNode;

  // the way on to the next field
  final VoidCallback? onSubmitted;
  final bool isOnSheet;
  final FormFieldValidator<String>? validator;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label case final label?)
          ExcludeSemantics(
            child: ListenableBuilder(
              listenable: controller,
              builder: (context, _) => FormLabel(
                label,
                count: '${controller.text.characters.length}/$maxLength',
              ),
            ),
          ),
        Semantics(
          label: label ?? hint,
          child: TextFormField(
            controller: controller,
            focusNode: focusNode,
            textInputAction: onSubmitted == null ? null : TextInputAction.next,
            onEditingComplete: onSubmitted,
            validator: validator,
            autofocus: autofocus,
            enabled: enabled,
            maxLength: maxLength,
            minLines: maxLines,
            maxLines: maxLines,
            textCapitalization: capitalization,
            inputFormatters: formatters,
            style: context.text.heading.copyWith(
              fontWeight: FontWeight.w400,
              color: enabled ? scheme.onSurface : scheme.onSurfaceVariant,
            ),
            decoration: formFieldDecoration(
              context,
              hint: hint,
              error: error,
              isOnSheet: isOnSheet,
            ).copyWith(counterText: ''),
          ),
        ),
      ],
    );
  }
}
