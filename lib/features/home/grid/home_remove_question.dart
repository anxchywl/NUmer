import 'package:flutter/widgets.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

Future<bool> askToRemoveHomeWidget(BuildContext context, String name) {
  final l10n = AppLocalizations.of(context)!;
  return showNumerConfirm(
    context,
    title: l10n.homeRemoveTitle(name),
    body: l10n.homeRemoveBody,
    confirmLabel: l10n.homeWidgetRemove,
    destructive: true,
  );
}
