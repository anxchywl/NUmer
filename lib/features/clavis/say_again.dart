import 'package:flutter/services.dart';
import 'package:piano_room_feature/piano_room_feature.dart';
import 'package:timezone/timezone.dart' as tz;

import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/core/notifications/campus_reminder_setting.dart';
import 'package:numer_app/core/notifications/notifications.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'clavis_booking_sync.dart';
import 'clavis_opening_reminder.dart';

// after a change of language, where the piano room need not be open
Future<void> sayPianoRemindersAgain(
  String uid, {
  required UpcomingStore store,
  required CampusReminderSetting setting,
  required ModuleSession session,
  required AppLocalizations l10n,
  required void Function(Object error, StackTrace stack) reportError,
}) async {
  bool isCurrent() => session.isCurrent(uid);
  await ClavisBookingSync(
    uid: uid,
    isAccountCurrent: isCurrent,
    remindersOn: () => setting.isOn(uid),
    store: store,
    title: l10n.moduleClavisTitle,
    reminderBody: l10n.clavisReminderBody,
    eveningBody: l10n.clavisReminderBodyTomorrow,
    localeName: l10n.localeName,
    reportError: reportError,
  ).sayAgain();
  if (!setting.isPianoOpeningOn(uid) || !isCurrent()) return;
  try {
    // the zone of the room comes with it
    await Notifs.init();
    final policy = PianoRoomPolicy(location: tz.getLocation('Asia/Almaty'));
    await scheduleOpening(
      uid: uid,
      title: l10n.moduleClavisTitle,
      body: l10n.clavisOpeningBody,
      first: nextOpeningRing(policy, policy.local(DateTime.now())),
    );
    if (!isCurrent() || !setting.isPianoOpeningOn(uid)) {
      await store.cancelReminder(pianoOpeningReminder);
    }
  } on PlatformException catch (error, stack) {
    reportError(error, stack);
  }
}
