import 'package:flutter/services.dart';

import 'package:numer_app/l10n/app_localizations.dart';

const maxProfileName = 30;

final _allowed = RegExp(r"[\p{L}\p{N} '’\-]", unicode: true);
final _whole = RegExp(r"^[\p{L}\p{N} '’\-]+$", unicode: true);
final _letterOrNumber = RegExp(r'[\p{L}\p{N}]', unicode: true);

// one rule for the name, at registration and in the profile
List<TextInputFormatter> get profileNameFormatters => [
  LengthLimitingTextInputFormatter(maxProfileName),
  FilteringTextInputFormatter.allow(_allowed),
  TextInputFormatter.withFunction(
    (old, typed) => typed.text.startsWith(' ') ? old : typed,
  ),
];

String? profileNameError(AppLocalizations l10n, String? value) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) return l10n.nameRequired;
  if (name.length < 2) return l10n.displayNameLength;
  if (!_whole.hasMatch(name) || !_letterOrNumber.hasMatch(name)) {
    return l10n.displayNameInvalidChars;
  }
  return null;
}
