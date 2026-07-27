import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../models/group.dart';
import 'group_button.dart';

class PublicGroupCard extends StatelessWidget {
  const PublicGroupCard({
    super.key,
    required this.group,
    required this.isJoining,
    required this.onJoin,
  });

  final Group group;
  final bool isJoining;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(NumerSpace.lg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(NumerRadius.tile),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: NumerSpace.md,
            children: [
              Expanded(child: Text(group.name, style: context.text.heading)),
              Icon(
                group.isPublic ? Icons.public : Icons.lock_outline,
                semanticLabel: group.isPublic ? l10n.public : l10n.private,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: NumerSpace.xs),
          Text(
            group.description.isEmpty ? l10n.noDescription : group.description,
            style: context.text.label,
          ),
          const SizedBox(height: NumerSpace.sm),
          Row(
            spacing: NumerSpace.md,
            children: [
              Expanded(
                child: Text(
                  l10n.membersCount(group.memberCount),
                  style: context.text.label,
                ),
              ),
              Flexible(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: GroupButton.small(
                    label: l10n.joinGroup,
                    semanticLabel: '${l10n.joinGroup}, ${group.name}',
                    isTonal: true,
                    isLoading: isJoining,
                    onTap: onJoin,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
