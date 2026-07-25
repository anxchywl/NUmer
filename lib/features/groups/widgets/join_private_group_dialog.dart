import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/centred_box.dart';
import 'package:numer_app/shared/widgets/sheet_focus.dart';

import '../models/join_code.dart';
import 'form/group_field.dart';
import 'group_button.dart';

const _width = 320.0;

// the code that was typed, or null when the box was closed
Future<String?> askJoinCode(BuildContext context, String groupName) =>
    showCentredBox<String>(
      context,
      builder: (_) => JoinPrivateGroupDialog(groupName: groupName),
    );

class JoinPrivateGroupDialog extends StatefulWidget {
  const JoinPrivateGroupDialog({super.key, required this.groupName});

  final String groupName;

  @override
  State<JoinPrivateGroupDialog> createState() => _JoinPrivateGroupDialogState();
}

class _JoinPrivateGroupDialogState extends State<JoinPrivateGroupDialog> {
  final _code = TextEditingController();
  final _focus = NumerSheetFocusMode();

  @override
  void dispose() {
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _join() {
    if (_code.text.isEmpty) return;
    Navigator.of(context).pop(_code.text);
  }

  @override
  Widget build(BuildContext context) =>
      SheetFocusBuilder(focus: _focus, builder: _box);

  Widget _box(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final isTyping = _focus.hidesChrome;
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: l10n.joinGroupDialogTitle(widget.groupName),
      child: Material(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(NumerRadius.tile),
        child: SizedBox(
          width: _width,
          child: Padding(
            padding: const EdgeInsets.all(NumerSpace.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NumerFocusFold(hidden: isTyping, child: _head(l10n)),
                Text(l10n.groupCodeLabel, style: context.text.label),
                const SizedBox(height: NumerSpace.sm),
                _field(l10n),
                const SizedBox(height: 20),
                _actions(l10n, isTyping),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _head(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        l10n.joinGroupDialogTitle(widget.groupName),
        style: context.text.figureSmall,
      ),
      const SizedBox(height: NumerSpace.sm),
      Text(
        l10n.joinGroupDialogMessage,
        style: context.text.item.copyWith(
          fontWeight: FontWeight.w400,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: NumerSpace.lg),
    ],
  );

  Widget _field(AppLocalizations l10n) => Semantics(
    label: l10n.groupCodeLabel,
    child: TextField(
      controller: _code,
      focusNode: _focus.nodeFor('code'),
      autocorrect: false,
      enableSuggestions: false,
      style: context.text.heading.copyWith(fontWeight: FontWeight.w400),
      decoration: groupFieldDecoration(context, hint: l10n.joinCodeHint),
      inputFormatters: joinCodeInputFormatters,
      onSubmitted: (_) => _join(),
    ),
  );

  Widget _actions(AppLocalizations l10n, bool isTyping) => Wrap(
    alignment: WrapAlignment.end,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: NumerSpace.sm,
    children: [
      if (!isTyping)
        NumerPressable(
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: NumerSpace.md),
            child: Center(
              widthFactor: 1,
              child: Text(
                l10n.cancel,
                style: context.text.itemStrong.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ),
        ),
      ValueListenableBuilder(
        valueListenable: _code,
        builder: (context, value, _) => GroupButton.small(
          label: l10n.joinGroup,
          onTap: value.text.isEmpty ? null : _join,
        ),
      ),
    ],
  );
}
