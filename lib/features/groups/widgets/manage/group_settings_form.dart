import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';

import '../../data/group_service.dart';
import '../../models/group.dart';
import '../form/group_field.dart';
import '../form/visibility_cards.dart';
import '../form/visibility_switch.dart';
import '../group_button.dart';

// name, description and visibility, read only for plain members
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
  late GroupVisibility _visibility = widget.group.visibility;

  String? _nameError;
  bool _isSaving = false;

  bool get _isChanged =>
      _name.text.trim() != widget.group.name ||
      _description.text.trim() != widget.group.description ||
      _visibility != widget.group.visibility;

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
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  void _clearErrors() {
    if (_nameError == null) return;
    setState(() => _nameError = null);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _nameError = _name.text.trim().isEmpty ? l10n.groupNameRequired : null;
    });
    if (_nameError != null) return;
    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);
    try {
      await context.read<GroupService>().updateGroup(
        groupId: widget.group.id,
        name: _name.text.trim(),
        description: _description.text.trim(),
        visibility: _visibility,
      );
      if (!mounted) return;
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
        const SizedBox(height: NumerSpace.sm),
        if (isAdmin)
          VisibilityNote(_visibility)
        else
          Text(l10n.onlyAdminVisibility, style: context.text.label),
        const SizedBox(height: NumerSpace.lg),
        ListenableBuilder(
          listenable: Listenable.merge([_name, _description]),
          builder: (context, _) => GroupButton(
            label: l10n.saveChanges,
            isLoading: _isSaving,
            onTap: isAdmin && _isChanged ? _save : null,
          ),
        ),
      ],
    );
  }
}
