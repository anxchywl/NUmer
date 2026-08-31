import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../group_button.dart';

enum GroupEnd { leave, delete }

// everybody can leave, an owner can also delete, and alone in the group only that
class EndGroupActions extends StatelessWidget {
  const EndGroupActions({
    super.key,
    required this.isOwner,
    required this.isAlone,
    required this.ending,
    required this.onEnd,
  });

  final bool isOwner;
  final bool isAlone;

  // on its way right now
  final GroupEnd? ending;
  final ValueChanged<GroupEnd> onEnd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(top: NumerSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NumerSpace.md,
        children: [
          if (!isOwner || !isAlone) _button(GroupEnd.leave, l10n.leaveGroup),
          if (isOwner) _button(GroupEnd.delete, l10n.deleteGroup),
        ],
      ),
    );
  }

  Widget _button(GroupEnd end, String label) => GroupButton(
    label: label,
    isDestructive: end == GroupEnd.delete || !isOwner,
    isLoading: ending == end,
    onTap: ending == null ? () => onEnd(end) : null,
  );
}
