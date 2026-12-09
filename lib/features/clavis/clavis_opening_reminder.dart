import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:piano_room_feature/piano_room_feature.dart';

import 'package:numer_app/core/notifications/campus_reminder_setting.dart';
import 'package:numer_app/core/notifications/notification_payload.dart';
import 'package:numer_app/core/notifications/notifications.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';

const _lead = Duration(minutes: 5);

typedef ScheduleWeekly =
    Future<void> Function({
      required int id,
      required String title,
      required String body,
      required DateTime first,
      NotificationPayload? payload,
    });

// early enough to open the page before the booking starts
DateTime nextOpeningRing(PianoRoomPolicy policy, DateTime now) {
  DateTime ringOf(int days) => policy
      .opensAt(policy.shiftDays(policy.mondayOf(now), days))
      .subtract(_lead);
  final ring = ringOf(7);
  return ring.isAfter(now) ? ring : ringOf(14);
}

Future<void> scheduleOpening({
  required String uid,
  required String title,
  required String body,
  required DateTime first,
  ScheduleWeekly schedule = Notifs.scheduleWeekly,
}) => schedule(
  id: UpcomingStore.notificationIdOf(pianoOpeningReminder),
  title: title,
  body: body,
  first: first,
  payload: NotificationPayload(moduleRoute('clavis'), {'uid': uid}),
);

// the bell on the piano room page, it rings every week until it is turned off
class ClavisOpeningReminder extends ValueNotifier<bool> {
  ClavisOpeningReminder({
    required this.uid,
    required this.isAccountCurrent,
    required this.setting,
    required this.title,
    required this.body,
    required this.firstRing,
    required this.askPermission,
    required this.reportError,
    this.schedule = Notifs.scheduleWeekly,
  }) : super(setting.isPianoOpeningOn(uid)) {
    setting.addListener(_follow);
  }

  final String uid;
  final bool Function() isAccountCurrent;
  final CampusReminderSetting setting;
  String title;
  String body;
  final DateTime Function() firstRing;
  final Future<void> Function()? askPermission;
  final void Function(Object error, StackTrace stack) reportError;
  final ScheduleWeekly schedule;

  Future<void> _last = Future.value();
  int _changes = 0;
  bool _isDisposed = false;

  // one change after the other, so the last tap decides
  Future<void> set(bool isOn) {
    if (!isAccountCurrent()) return Future.value();
    value = isOn;
    _changes++;
    return _last = _last.then((_) => _apply(isOn)).whenComplete(() {
      _changes--;
      _follow();
    });
  }

  // campus reminders are switched off in the settings, the bell with them
  void _follow() {
    if (_isDisposed || _changes > 0 || !isAccountCurrent()) return;
    value = setting.isPianoOpeningOn(uid);
  }

  @override
  void dispose() {
    _isDisposed = true;
    setting.removeListener(_follow);
    super.dispose();
  }

  Future<void> _apply(bool isOn) async {
    if (!isAccountCurrent()) return;
    try {
      await setting.setPianoOpening(uid, isOn);
      if (isOn) await _ring();
    } on PlatformException catch (error, stack) {
      reportError(error, stack);
      if (isOn) await _silence();
    }
  }

  Future<void> _ring() async {
    await _ask();
    await scheduleOpening(
      uid: uid,
      title: title,
      body: body,
      first: firstRing(),
      schedule: schedule,
    );
    // a sign out or the campus switch can come before scheduling finishes
    if (!isAccountCurrent() || !setting.isPianoOpeningOn(uid)) {
      await setting.setPianoOpening(uid, false);
    }
  }

  // a bell that cannot ring does not stay on
  Future<void> _silence() async {
    if (!_isDisposed) value = false;
    try {
      await setting.setPianoOpening(uid, false);
    } on PlatformException catch (error, stack) {
      reportError(error, stack);
    }
  }

  Future<void> _ask() async {
    try {
      await askPermission?.call();
    } on FirebaseException catch (error, stack) {
      reportError(error, stack);
    } on PlatformException catch (error, stack) {
      reportError(error, stack);
    }
  }
}
