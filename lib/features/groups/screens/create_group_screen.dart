import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';

import '../data/group_service.dart';
import '../models/group.dart';
import '../models/join_code.dart';
import '../widgets/form/group_field.dart';
import '../widgets/form/visibility_cards.dart';
import '../widgets/group_button.dart';
import '../widgets/groups_page.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _code = TextEditingController();
  GroupVisibility _visibility = GroupVisibility.public;
  String? _nameError;
  String? _codeError;
  bool _isSaving = false;

  bool get _isPrivate => _visibility == GroupVisibility.private;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _code.dispose();
    super.dispose();
  }

  bool _check(AppLocalizations l10n) {
    final code = _code.text;
    setState(() {
      _nameError = _name.text.trim().isEmpty ? l10n.groupNameRequired : null;
      _codeError = !_isPrivate || isJoinCodeLongEnough(code)
          ? null
          : code.isEmpty
          ? l10n.codeRequired
          : l10n.joinCodeTooShort;
    });
    return _nameError == null && _codeError == null;
  }

  Future<void> _create() async {
    final l10n = AppLocalizations.of(context)!;
    if (_isSaving || !_check(l10n)) return;
    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);
    try {
      await context.read<GroupService>().createGroup(
        name: _name.text.trim(),
        description: _description.text.trim(),
        visibility: _visibility,
        joinCode: _isPrivate ? _code.text : null,
      );
      if (!mounted) return;
      showAppMessage(context, l10n.createGroupDone);
      closeGroupsPage(context);
    } on Object {
      if (!mounted) return;
      showAppMessage(context, l10n.createGroupFailed, isError: true);
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return GroupsPage(
      title: l10n.createGroupTitle,
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.createGroupHeading, style: context.text.figure),
              const SizedBox(height: NumerSpace.sm),
              Text(
                l10n.createGroupNote,
                style: context.text.item.copyWith(
                  fontWeight: FontWeight.w400,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: NumerSpace.xxl),
              GroupFormLabel(l10n.createGroupDetails),
              ..._details(l10n),
              const SizedBox(height: NumerSpace.xxl),
              GroupFormLabel(l10n.createGroupPrivacy),
              VisibilityCards(
                selected: _visibility,
                onSelect: (visibility) =>
                    setState(() => _visibility = visibility),
              ),
              NumerFocusFold(hidden: !_isPrivate, child: _codeField(l10n)),
              const SizedBox(height: 40),
              GroupButton(
                label: l10n.createGroupAction,
                isLoading: _isSaving,
                onTap: _create,
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _details(AppLocalizations l10n) {
    final style = context.text.heading.copyWith(fontWeight: FontWeight.w400);
    return [
      TextField(
        controller: _name,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.next,
        inputFormatters: groupNameFormatters,
        style: style,
        decoration: groupFieldDecoration(
          context,
          label: l10n.groupName,
          hint: l10n.groupNameHint,
          error: _nameError,
          icon: Icons.group_outlined,
        ),
        onChanged: (_) {
          if (_nameError != null) setState(() => _nameError = null);
        },
      ),
      const SizedBox(height: 14),
      TextField(
        controller: _description,
        minLines: 3,
        maxLines: 3,
        textCapitalization: TextCapitalization.sentences,
        inputFormatters: groupDescriptionFormatters,
        style: style,
        decoration: groupFieldDecoration(
          context,
          label: l10n.description,
          hint: l10n.createGroupAbout,
        ),
      ),
    ];
  }

  Widget _codeField(AppLocalizations l10n) => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: TextField(
      controller: _code,
      autocorrect: false,
      enableSuggestions: false,
      inputFormatters: joinCodeInputFormatters,
      style: context.text.heading.copyWith(fontWeight: FontWeight.w400),
      decoration: groupFieldDecoration(
        context,
        label: l10n.createGroupCode,
        hint: l10n.joinCodeHint,
        helper: l10n.createGroupCodeNote,
        error: _codeError,
        icon: Icons.key,
      ),
      onChanged: (_) {
        if (_codeError != null) setState(() => _codeError = null);
      },
    ),
  );
}
