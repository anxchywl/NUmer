import 'package:flutter/material.dart';

// a line instead of the filled box, for a sheet with a single field
InputDecoration underlinedField(
  BuildContext context, {
  String? label,
  String? hint,
}) {
  final colors = Theme.of(context).colorScheme;
  UnderlineInputBorder line(Color color) =>
      UnderlineInputBorder(borderSide: BorderSide(color: color, width: 1.5));
  return InputDecoration(
    labelText: label,
    hintText: hint,
    filled: false,
    contentPadding: const EdgeInsets.symmetric(vertical: 12),
    enabledBorder: line(colors.outlineVariant),
    focusedBorder: line(colors.primary),
  );
}
