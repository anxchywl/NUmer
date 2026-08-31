import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/mode_switch.dart';

import '../../models/group.dart';
import '../form/group_field.dart';
import '../form/visibility_cards.dart';
import 'group_draft.dart';

// name, description and visibility, read only for plain members
class GroupSettingsForm extends StatelessWidget {
  const GroupSettingsForm({
    super.key,
    required this.draft,
    required this.isAdmin,
  });

  final GroupDraft draft;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: draft,
    builder: (context, _) => _fields(AppLocalizations.of(context)!),
  );

  Widget _fields(AppLocalizations l10n) {
    final isOpen = isAdmin && !draft.isSaving;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupTextField(
          label: l10n.groupName,
          controller: draft.name,
          hint: l10n.groupNameHint,
          formatters: groupNameFormatters,
          enabled: isOpen,
          maxLength: maxGroupNameLength,
          capitalization: TextCapitalization.words,
          error: isAdmin && draft.isNameMissing ? l10n.groupNameRequired : null,
        ),
        const SizedBox(height: NumerSpace.xl),
        GroupTextField(
          label: l10n.description,
          controller: draft.description,
          hint: l10n.descriptionHint,
          formatters: groupDescriptionFormatters,
          enabled: isOpen,
          maxLength: maxGroupDescriptionLength,
          maxLines: 2,
          capitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: NumerSpace.xl),
        GroupFormLabel(l10n.visibility),
        IgnorePointer(
          ignoring: !isOpen,
          child: ModeSwitch(
            labels: [
              for (final visibility in GroupVisibility.values)
                visibilityLook(l10n, visibility).$1,
            ],
            selected: draft.visibility.index,
            onSelect: (index) =>
                draft.visibility = GroupVisibility.values[index],
          ),
        ),
      ],
    );
  }
}
