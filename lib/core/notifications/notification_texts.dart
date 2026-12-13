import 'package:flutter/widgets.dart';

import 'package:numer_app/l10n/app_localizations.dart';

// a notification has no widget context, null follows the phone
AppLocalizations notificationTexts(Locale? chosen) => lookupAppLocalizations(
  chosen ??
      basicLocaleListResolution(
        WidgetsBinding.instance.platformDispatcher.locales,
        AppLocalizations.supportedLocales,
      ),
);
