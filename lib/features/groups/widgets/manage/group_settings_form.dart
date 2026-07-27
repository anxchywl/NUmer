import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';

import '../../data/group_service.dart';
import '../../models/group.dart';
import '../../models/join_code.dart';
import '../form/group_field.dart';
import '../form/visibility_switch.dart';
import '../group_button.dart';

// name, description, visibility and code, read only for plain members
class GroupSettingsForm extends StatefulWidget {
  const GroupSettingsForm({
    super.key,
    required this.group,
    required this.isAdmin,
  });

  final Group group;
  final bool isAdmin;

  @override
  State<GroupSettingsForm> createState() => _GroupSettingsFormState();
}

class _GroupSettingsFormState extends State<GroupSettingsForm> {
  late final _name = TextEditingController(text: widget.group.name);
  late final _description = TextEditingController(
    text: widget.group.description,
  );
  final _code = TextEditingController();
  late GroupVisibility _visibility = widget.group.visibility;

  // null while it is unknown, also when it could not be read
  String? _savedCode;
  bool _hasAskedCode = false;
  String? _nameError;
  String? _codeError;
  bool _isSaving = false;

  bool get _isPrivate => _visibility == GroupVisibility.private;

  bool get _isCodeChanged => _code.text != (_savedCode ?? '');

  bool get _isChanged =>
      _name.text.trim() != widget.group.name ||
      _description.text.trim() != widget.group.description ||
      _visibility != widget.group.visibility ||
      (_isPrivate && _isCodeChanged);

  @override
  void initState() {
    super.initState();
    _loadCode();
  }

  // what somebody else saved shows up, unless it was edited here
  @override
  void didUpdateWidget(GroupSettingsForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    final (old, group) = (oldWidget.group, widget.group);
    if (_name.text.trim() == old.name && old.name != group.name) {
      _name.text = group.name;
    }
    if (_description.text.trim() == old.description &&
        old.description != group.description) {
      _description.text = group.description;
    }
    if (_visibility == old.visibility) _visibility = group.visibility;
    _loadCode();
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _loadCode() async {
    if (_hasAskedCode || !widget.isAdmin || widget.group.isPublic) return;
    _hasAskedCode = true;
    String? code;
    try {
      code = await context.read<GroupService>().getGroupJoinCode(
        widget.group.id,
      );
    } on Object {
      // the field stays empty and the code as it is
      return;
    }
    if (!mounted || code == null || _savedCode != null) return;
    setState(() {
      if (!_isCodeChanged) _code.text = code!;
      _savedCode = code;
    });
  }

  String? _codeProblem(AppLocalizations l10n) {
    // older groups keep their short code until it is edited
    if (!_isPrivate || isJoinCodeLongEnough(_code.text)) return null;
    final isKept = !widget.group.isPublic && !_isCodeChanged;
    if (isKept) return null;
    return _code.text.isEmpty ? l10n.codeRequired : l10n.joinCodeTooShort;
  }

  void _clearErrors() {
    if (_nameError == null && _codeError == null) return;
    setState(() => _nameError = _codeError = null);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _nameError = _name.text.trim().isEmpty ? l10n.groupNameRequired : null;
      _codeError = _codeProblem(l10n);
    });
    if (_nameError != null || _codeError != null) return;
    FocusScope.of(context).unfocus();
    final code = _isPrivate && (_isCodeChanged || widget.group.isPublic)
        ? _code.text
        : null;
    setState(() => _isSaving = true);
    try {
      await context.read<GroupService>().updateGroup(
        groupId: widget.group.id,
        name: _name.text.trim(),
        description: _description.text.trim(),
        visibility: _visibility,
        joinCode: code,
      );
      if (!mounted) return;
      if (code != null) _savedCode = code;
      showAppMessage(context, l10n.groupUpdated);
    } on Object {
      if (!mounted) return;
      showAppMessage(context, l10n.failedToUpdateGroup, isError: true);
    }
    setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isAdmin = widget.isAdmin;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupTextField(
          label: l10n.groupName,
          controller: _name,
          hint: l10n.groupNameHint,
          formatters: groupNameFormatters,
          enabled: isAdmin && !_isSaving,
          maxLength: maxGroupNameLength,
          capitalization: TextCapitalization.words,
          error: _nameError,
          onChanged: _clearErrors,
        ),
        const SizedBox(height: NumerSpace.md),
        GroupTextField(
          label: l10n.description,
          controller: _description,
          hint: l10n.descriptionHint,
          formatters: groupDescriptionFormatters,
          enabled: isAdmin && !_isSaving,
          maxLength: maxGroupDescriptionLength,
          maxLines: 2,
          capitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: NumerSpace.md),
        GroupFormLabel(l10n.visibility),
        VisibilitySwitch(
          selected: _visibility,
          onSelect: isAdmin && !_isSaving
              ? (visibility) => setState(() => _visibility = visibility)
              : null,
        ),
        // nobody but an admin may read the code
        if (isAdmin)
          NumerFocusFold(hidden: !_isPrivate, child: _codeField(l10n))
        else
          Padding(
            padding: const EdgeInsets.only(top: NumerSpace.sm),
            child: Text(l10n.onlyAdminVisibility, style: context.text.label),
          ),
        const SizedBox(height: NumerSpace.lg),
        ListenableBuilder(
          listenable: Listenable.merge([_name, _description, _code]),
          builder: (context, _) => GroupButton(
            label: l10n.saveChanges,
            isLoading: _isSaving,
            onTap: isAdmin && _isChanged ? _save : null,
          ),
        ),
      ],
    );
  }

  Widget _codeField(AppLocalizations l10n) => Padding(
    padding: const EdgeInsets.only(top: NumerSpace.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupTextField(
          label: l10n.groupCodeLabel,
          controller: _code,
          hint: l10n.joinCodeHint,
          formatters: joinCodeInputFormatters,
          enabled: !_isSaving,
          error: _codeError,
          onChanged: _clearErrors,
        ),
        const SizedBox(height: NumerSpace.sm),
        Text(l10n.codeJoinPrompt, style: context.text.label),
        const SizedBox(height: NumerSpace.xs),
        Text(l10n.friendJoinPrompt, style: context.text.label),
      ],
    ),
  );
}
