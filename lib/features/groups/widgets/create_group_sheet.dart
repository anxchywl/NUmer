import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../data/group_service.dart';
import '../invites/invite_sheet.dart';
import '../models/group.dart';
import 'form/group_limits.dart';
import 'form/visibility_label.dart';

const _nameId = 'name';
const _descriptionId = 'description';

// true when there is a new group, however the sheet was closed
Future<bool> showCreateGroupSheet(BuildContext context) async {
  var isCreated = false;
  await showNumerFormSheet<void>(
    context,
    builder: (_) => CreateGroupSheet(onCreated: () => isCreated = true),
  );
  return isCreated;
}

// turns into the invite of the new group, a group starts with the people you bring
class CreateGroupSheet extends StatefulWidget {
  const CreateGroupSheet({super.key, this.onCreated});

  final VoidCallback? onCreated;

  @override
  State<CreateGroupSheet> createState() => _CreateGroupSheetState();
}

class _CreateGroupSheetState extends State<CreateGroupSheet> {
  final _focus = NumerSheetFocusMode();
  final _name = TextEditingController();
  final _description = TextEditingController();
  GroupVisibility _visibility = GroupVisibility.public;
  bool _isSaving = false;
  bool _failed = false;

  // kept for the next try, the first may have arrived without its answer
  String? _id;
  bool _isCreated = false;

  @override
  void initState() {
    super.initState();
    // the check follows it
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    _focus.release();
    setState(() {
      _isSaving = true;
      _failed = false;
    });
    try {
      final service = context.read<GroupService>();
      await service.createGroup(
        id: _id ??= service.newGroupId(),
        name: _name.text.trim(),
        description: _description.text.trim(),
        visibility: _visibility,
      );
      widget.onCreated?.call();
      if (mounted) setState(() => _isCreated = true);
    } on Object {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return NumerStepMorph(
      child: !_isCreated
          ? NumerSheetFrame(key: const ValueKey('form'), child: _form(l10n))
          : NumerSheetFrame(
              key: const ValueKey('invite'),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  NumerSheetBar(title: l10n.inviteFriends, hasBack: false),
                  const SizedBox(height: NumerSpace.md),
                  InviteSheet(
                    groupId: _id!,
                    canChange: _visibility == GroupVisibility.private,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _form(AppLocalizations l10n) => NumerFocusForm(
    focus: _focus,
    doneLabel: l10n.focusDone,
    bar: Padding(
      padding: const EdgeInsets.only(bottom: NumerSpace.md),
      child: NumerSheetBar(
        title: l10n.createGroupTitle,
        hasBack: false,
        actions: [
          NumerSheetBarAction(
            icon: Icons.check_rounded,
            tooltip: l10n.createGroup,
            isLoading: _isSaving,
            loadingHint: l10n.loadingHint,
            onPressed: _name.text.trim().isEmpty ? null : _create,
          ),
        ],
      ),
    ),
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _folded(_nameId, _nameField(l10n)),
        NumerFocusGap(hidden: _focus.hidesChrome, animateSize: false),
        _folded(_descriptionId, _descriptionField(l10n)),
        NumerFocusFold(
          hidden: _focus.hidesChrome,
          animateSize: false,
          child: _rest(l10n),
        ),
      ],
    ),
  );

  Widget _folded(String id, Widget field) => NumerFocusFold(
    hidden: _focus.hides(id),
    animateSize: false,
    child: field,
  );

  Widget _nameField(AppLocalizations l10n) => NumerFormField(
    label: l10n.groupName,
    controller: _name,
    focusNode: _focus.nodeFor(_nameId),
    onSubmitted: () => _focus.moveTo(_descriptionId),
    isOnSheet: true,
    hint: l10n.groupNameHint,
    formatters: groupNameFormatters(groupNameLimit()),
    enabled: !_isSaving,
    maxLength: groupNameLimit(),
    capitalization: TextCapitalization.words,
  );

  Widget _descriptionField(AppLocalizations l10n) => NumerFormField(
    label: l10n.description,
    controller: _description,
    focusNode: _focus.nodeFor(_descriptionId),
    isOnSheet: true,
    hint: l10n.descriptionHint,
    formatters: groupDescriptionFormatters(groupDescriptionLimit()),
    enabled: !_isSaving,
    maxLength: groupDescriptionLimit(),
    maxLines: 2,
    capitalization: TextCapitalization.sentences,
  );

  Widget _rest(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: NumerSpace.lg),
      NumerFormLabel(l10n.visibility),
      IgnorePointer(
        ignoring: _isSaving,
        child: NumerModeSwitch(
          labels: [
            for (final visibility in GroupVisibility.values)
              visibilityLabel(l10n, visibility),
          ],
          selected: _visibility.index,
          onSelect: (index) =>
              setState(() => _visibility = GroupVisibility.values[index]),
        ),
      ),
      if (_failed)
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.createGroupFailed,
            textAlign: TextAlign.center,
            style: context.text.label.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ),
    ],
  );
}
