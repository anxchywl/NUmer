import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../group_button.dart';

enum GroupEnd { leave, delete }

// everybody leaves here, an owner who is alone can only delete
class EndGroupAction extends StatelessWidget {
  const EndGroupAction({
    super.key,
    required this.end,
    required this.isLoading,
    required this.onEnd,
  });

  final GroupEnd end;
  final bool isLoading;

  // null while the group is going away
  final VoidCallback? onEnd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(top: NumerSpace.xl),
      child: GroupButton(
        label: end == GroupEnd.delete ? l10n.deleteGroup : l10n.leaveGroup,
        isDestructive: true,
        isLoading: isLoading,
        onTap: onEnd,
      ),
    );
  }
}
