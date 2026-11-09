import 'package:flutter/widgets.dart';

import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'events_reminders.dart';

// from the settings, where events need not be open
Future<void> remindOfEventsAgain(
  String uid, {
  required UpcomingStore store,
  required ModuleSession session,
  required bool Function() isOn,
  required Locale? locale,
}) => UpcomingEventsReminders(
  uid: uid,
  isAccountCurrent: () => session.isCurrent(uid),
  remindersOn: isOn,
  store: store,
  l10n: lookupAppLocalizations(
    locale ??
        basicLocaleListResolution(
          WidgetsBinding.instance.platformDispatcher.locales,
          AppLocalizations.supportedLocales,
        ),
  ),
).remindAgain();
