import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

// for somebody who is alone in a group, null when they may not invite
class InviteTile extends StatelessWidget {
  const InviteTile({super.key, required this.onInvite});

  final VoidCallback? onInvite;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return NumerPressable(
      style: NumerPressStyle.tile,
      onTap: onInvite,
      child: Container(
        constraints: const BoxConstraints(minHeight: 72),
        padding: const EdgeInsets.symmetric(
          horizontal: NumerSpace.lg,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(NumerRadius.tile),
        ),
        child: Row(
          spacing: NumerSpace.md,
          children: [
            Expanded(
              child: Text(l10n.groupAlone, style: context.text.itemStrong),
            ),
            if (onInvite != null)
              Text(
                l10n.inviteAction,
                style: context.text.itemStrong.copyWith(color: scheme.primary),
              ),
          ],
        ),
      ),
    );
  }
}
