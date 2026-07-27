import 'package:flutter/widgets.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/centred_box.dart';

// asks in the middle of the screen, close to the tile it is about
Future<bool> showHomeRemoveDialog(BuildContext context, String name) {
  final l10n = AppLocalizations.of(context)!;
  return showConfirmBox(
    context,
    title: l10n.homeRemoveTitle(name),
    body: l10n.homeRemoveBody,
    verb: l10n.homeWidgetRemove,
    width: 270,
    scrim: 0.2,
  );
}
