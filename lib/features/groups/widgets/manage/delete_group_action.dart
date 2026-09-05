import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

const _size = 48.0;

// for an owner with others in the group, alone the page ends with it instead
class DeleteGroupAction extends StatelessWidget {
  const DeleteGroupAction({
    super.key,
    required this.isDeleting,
    required this.onDelete,
  });

  final bool isDeleting;

  // null while the group is going away
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (isDeleting) {
      return SizedBox.square(
        dimension: _size,
        child: Center(
          child: NumerButtonChild(
            label: '',
            loading: true,
            loadingHint: '${l10n.deleteGroup}, ${l10n.loadingHint}',
          ),
        ),
      );
    }
    return NumerIconAction(
      tooltip: l10n.deleteGroup,
      onPressed: onDelete,
      icon: Icon(
        Icons.delete_outline_rounded,
        color: Theme.of(context).colorScheme.error,
      ),
    );
  }
}
