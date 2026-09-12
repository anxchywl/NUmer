import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/form_field.dart';
import 'package:numer_app/shared/widgets/mode_switch.dart';
import 'package:numer_app/shared/widgets/sheet_focus.dart';

import '../../models/group.dart';
import '../form/group_limits.dart';
import '../form/visibility_label.dart';
import 'group_draft.dart';

const _nameId = 'name';
const _descriptionId = 'description';

// name, description and visibility, read only for plain members
class GroupSettingsForm extends StatelessWidget {
  const GroupSettingsForm({
    super.key,
    required this.draft,
    required this.isAdmin,
    required this.focus,
  });

  final GroupDraft draft;
  final bool isAdmin;
  final NumerSheetFocusMode focus;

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
        _folded(_nameId, _nameField(l10n, isOpen)),
        NumerFocusGap(hidden: focus.hidesChrome, height: NumerSpace.xl),
        _folded(_descriptionId, _descriptionField(l10n, isOpen)),
        if (focus.isTyping) const SizedBox(height: NumerSpace.lg),
        SheetDoneActions(focus: focus, actions: _visibility(l10n, isOpen)),
      ],
    );
  }

  Widget _folded(String id, Widget field) =>
      NumerFocusFold(hidden: focus.hides(id), child: field);

  Widget _nameField(AppLocalizations l10n, bool isOpen) => LabeledTextField(
    label: l10n.groupName,
    controller: draft.name,
    hint: l10n.groupNameHint,
    formatters: groupNameFormatters,
    enabled: isOpen,
    maxLength: maxGroupNameLength,
    capitalization: TextCapitalization.words,
    error: isAdmin && draft.isNameMissing ? l10n.groupNameRequired : null,
    focusNode: focus.nodeFor(_nameId),
    onSubmitted: () => focus.moveTo(_descriptionId),
  );

  Widget _descriptionField(AppLocalizations l10n, bool isOpen) =>
      LabeledTextField(
        label: l10n.description,
        controller: draft.description,
        hint: l10n.descriptionHint,
        formatters: groupDescriptionFormatters,
        enabled: isOpen,
        maxLength: maxGroupDescriptionLength,
        maxLines: 2,
        capitalization: TextCapitalization.sentences,
        focusNode: focus.nodeFor(_descriptionId),
      );

  Widget _visibility(AppLocalizations l10n, bool isOpen) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: NumerSpace.xl),
      FormLabel(l10n.visibility),
      IgnorePointer(
        ignoring: !isOpen,
        child: ModeSwitch(
          labels: [
            for (final visibility in GroupVisibility.values)
              visibilityLabel(l10n, visibility),
          ],
          selected: draft.visibility.index,
          onSelect: (index) => draft.visibility = GroupVisibility.values[index],
        ),
      ),
    ],
  );
}
