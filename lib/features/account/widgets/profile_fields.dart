import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/form_field.dart';

const _maxName = 30;
const _maxMajor = 32;
const _maxContact = 32;
const _maxGoal = 88;

class ProfileFields extends StatefulWidget {
  const ProfileFields({
    super.key,
    required this.name,
    required this.major,
    required this.contact,
    required this.goal,
    required this.autofocusName,
    this.focus,
    this.animateSize = true,
  });

  final TextEditingController name;
  final TextEditingController major;
  final TextEditingController contact;
  final TextEditingController goal;
  final bool autofocusName;
  final NumerSheetFocusMode? focus;

  // false in a sheet that animates its own height
  final bool animateSize;

  @override
  State<ProfileFields> createState() => _ProfileFieldsState();
}

class _ProfileFieldsState extends State<ProfileFields> {
  @override
  void initState() {
    super.initState();
    final focus = widget.focus;
    if (focus == null || !widget.autofocusName) return;
    // asked once, since autofocus would fire again each time the fold rebuilds the field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) focus.nodeFor('name').requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _folded('name', _nameField(context)),
        _gap(),
        _folded('major', _majorField(context)),
        _gap(),
        _folded('contact', _contactField(context)),
        _gap(),
        _folded('goal', _goalField(context)),
      ],
    );
  }

  Widget _folded(String id, Widget field) {
    final focus = widget.focus;
    if (focus == null) return field;
    return NumerFocusFold(
      hidden: focus.hides(id),
      animateSize: widget.animateSize,
      child: field,
    );
  }

  Widget _gap() => NumerFocusGap(
    hidden: widget.focus?.hidesChrome ?? false,
    animateSize: widget.animateSize,
  );

  // only a form with a focus mode moves between fields from the keyboard
  VoidCallback? _moveTo(String id) {
    final focus = widget.focus;
    return focus == null ? null : () => focus.moveTo(id);
  }

  Widget _nameField(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LabeledTextField(
      label: l10n.nameLabel,
      hint: l10n.nameHint,
      controller: widget.name,
      focusNode: widget.focus?.nodeFor('name'),
      onSubmitted: _moveTo('major'),
      autofocus: widget.focus == null && widget.autofocusName,
      isOnSheet: true,
      maxLength: _maxName,
      formatters: [
        LengthLimitingTextInputFormatter(_maxName),
        FilteringTextInputFormatter.allow(
          RegExp(r'[\p{L}\p{N} ]', unicode: true),
        ),
        TextInputFormatter.withFunction(
          (old, typed) => typed.text.startsWith(' ') ? old : typed,
        ),
      ],
      validator: (value) => _validateName(l10n, value),
    );
  }

  String? _validateName(AppLocalizations l10n, String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return l10n.nameRequired;
    if (trimmed.length < 2) return l10n.displayNameLength;
    if (!RegExp(r'^[\p{L}\p{N} ]+$', unicode: true).hasMatch(trimmed)) {
      return l10n.displayNameInvalidChars;
    }
    return null;
  }

  Widget _majorField(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LabeledTextField(
      label: l10n.majorLabel,
      hint: l10n.majorHint,
      controller: widget.major,
      focusNode: widget.focus?.nodeFor('major'),
      onSubmitted: _moveTo('contact'),
      isOnSheet: true,
      maxLength: _maxMajor,
      capitalization: TextCapitalization.words,
      formatters: [
        LengthLimitingTextInputFormatter(_maxMajor),
        FilteringTextInputFormatter.allow(
          RegExp(r'[\p{L}\p{N} ]', unicode: true),
        ),
      ],
    );
  }

  Widget _contactField(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LabeledTextField(
      label: l10n.contactLabel,
      hint: l10n.contactHint,
      controller: widget.contact,
      focusNode: widget.focus?.nodeFor('contact'),
      onSubmitted: _moveTo('goal'),
      isOnSheet: true,
      maxLength: _maxContact,
      formatters: [
        LengthLimitingTextInputFormatter(_maxContact),
        FilteringTextInputFormatter.allow(
          RegExp(r'[\p{L}\p{N}_@ ]', unicode: true),
        ),
      ],
    );
  }

  Widget _goalField(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LabeledTextField(
      label: l10n.personalGoalLabel,
      hint: l10n.personalGoalHint,
      controller: widget.goal,
      focusNode: widget.focus?.nodeFor('goal'),
      isOnSheet: true,
      maxLength: _maxGoal,
      capitalization: TextCapitalization.sentences,
      formatters: [
        LengthLimitingTextInputFormatter(_maxGoal),
        FilteringTextInputFormatter.allow(
          RegExp(r'[\p{L}\p{N}\s,.]', unicode: true),
        ),
      ],
    );
  }
}
