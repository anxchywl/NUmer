import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

const _maxNameLength = 32;
const _maxDescriptionLength = 64;

// what the server takes, an emoji can count for many there
const _maxStoredName = 60;
const _maxStoredDescription = 500;

// a text from a version with longer limits is not cut
int groupNameLimit([String stored = '']) =>
    max(_maxNameLength, stored.characters.length);

int groupDescriptionLimit([String stored = '']) =>
    max(_maxDescriptionLength, stored.characters.length);

List<TextInputFormatter> groupNameFormatters(int limit) => [
  LengthLimitingTextInputFormatter(limit),
  const _StoredLength(_maxStoredName),
];

List<TextInputFormatter> groupDescriptionFormatters(int limit) => [
  LengthLimitingTextInputFormatter(limit),
  const _StoredLength(_maxStoredDescription),
];

class _StoredLength extends TextInputFormatter {
  const _StoredLength(this.limit);

  final int limit;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.text.length > max(limit, oldValue.text.length)
      ? oldValue
      : newValue;
}
