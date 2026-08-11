import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

// the name of a group, your role in it and the way to its settings
class GroupTile extends StatelessWidget {
  const GroupTile({
    super.key,
    required this.name,
    required this.role,
    required this.onManage,
    this.onInvite,
  });

  final String name;
  final String role;
  final VoidCallback onManage;

  // null where you may not invite
  final VoidCallback? onInvite;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 72),
      padding: const EdgeInsets.fromLTRB(NumerSpace.lg, 12, NumerSpace.xs, 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(NumerRadius.tile),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(name, style: context.text.heading),
                ),
                const SizedBox(height: 2),
                Text(role, style: context.text.label),
              ],
            ),
          ),
          if (onInvite case final onInvite?)
            NumerIconAction(
              tooltip: AppLocalizations.of(context)!.inviteFriends,
              onPressed: onInvite,
              icon: Icon(
                Icons.person_add_alt_outlined,
                color: scheme.onSurfaceVariant,
              ),
            ),
          NumerIconAction(
            tooltip: AppLocalizations.of(context)!.groupSettings,
            onPressed: onManage,
            icon: Icon(Icons.settings_outlined, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
