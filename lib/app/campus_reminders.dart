import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/core/notifications/campus_reminder_setting.dart';
import 'package:numer_app/core/observability/crash_reporter.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/clavis/clavis.dart';
import 'package:numer_app/features/events/events.dart';
import 'package:numer_app/l10n/app_localizations.dart';

CampusReminderSetting campusReminderSetting(
  BuildContext context,
  SharedPreferences prefs,
) {
  final store = context.read<UpcomingStore>();
  late final CampusReminderSetting setting;
  return setting = CampusReminderSetting(
    prefs,
    upcoming: store,
    remindAgain: (uid, isOn) => remindOfEventsAgain(
      uid,
      store: store,
      session: context.read<ModuleSession>(),
      isOn: isOn,
      locale: context.read<AppState>().locale,
    ),
    sayAgain: (uid, language) => sayPianoRemindersAgain(
      uid,
      store: store,
      setting: setting,
      session: context.read<ModuleSession>(),
      l10n: lookupAppLocalizations(Locale(language)),
      reportError: context.read<CrashReporter>().recordError,
    ),
  );
}
