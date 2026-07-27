import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

// an owner deletes the group, anybody else leaves it
class EndGroupAction extends StatelessWidget {
  const EndGroupAction({
    super.key,
    required this.isOwner,
    required this.isEnding,
    required this.onTap,
  });

  final bool isOwner;
  final bool isEnding;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final label = isOwner ? l10n.deleteGroup : l10n.leaveGroup;
    if (isEnding) {
      return SizedBox.square(
        dimension: 48,
        child: Center(
          child: NumerButtonChild(
            label: '',
            loading: true,
            loadingHint: '$label, ${l10n.loadingHint}',
          ),
        ),
      );
    }
    return NumerIconAction(
      tooltip: label,
      onPressed: onTap,
      icon: Icon(
        isOwner ? Icons.delete_outline : Icons.logout,
        color: isOwner ? scheme.onSurface : scheme.error,
      ),
    );
  }
}
