import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../create_group_sheet.dart';
import '../find_group_sheet.dart';
import '../group_button.dart';
import '../groups_page.dart';

// the ways to one more group, for whoever has one already
class OtherGroupActions extends StatelessWidget {
  const OtherGroupActions({super.key, required this.isOff});

  final bool isOff;

  // the new group is on the tab under this page
  Future<void> _open(
    BuildContext context,
    Future<bool> Function(BuildContext) show,
  ) async {
    // a second tap while the sheet comes up
    if (isOff || ModalRoute.isCurrentOf(context) == false) return;
    final hasNewGroup = await show(context);
    if (hasNewGroup && context.mounted) closeGroupsPage(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      // far enough that leaving is not hit by accident
      padding: const EdgeInsets.only(top: NumerSpace.xxxl),
      child: Column(
        children: [
          GroupTextButton(
            label: l10n.findPublicGroupHint,
            onTap: () => _open(context, showFindGroupSheet),
          ),
          GroupTextButton(
            label: l10n.createGroupTitle,
            onTap: () => _open(context, showCreateGroupSheet),
          ),
        ],
      ),
    );
  }
}
