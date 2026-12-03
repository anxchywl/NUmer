import 'dart:async';

import 'package:events_feature/events_host.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import 'package:numer_app/core/notifications/notification_payload.dart';
import 'package:numer_app/core/notifications/notifications.dart';
import 'package:numer_app/core/upcoming/upcoming_item.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/l10n/app_localizations.dart';

const _reminderLead = Duration(minutes: 60);

class UpcomingEventsReminders implements EventsReminders, Listenable {
  UpcomingEventsReminders({
    required this.uid,
    required this.isAccountCurrent,
    required this.remindersOn,
    required this.store,
    required this.l10n,
    this.scheduleReminder = Notifs.scheduleOnce,
    this.now = DateTime.now,
  });

  final String uid;
  final bool Function() isAccountCurrent;
  final bool Function() remindersOn;
  final UpcomingStore store;
  AppLocalizations l10n;
  final DateTime Function() now;
  final Future<void> Function({
    required int id,
    required String title,
    required String body,
    required DateTime whenLocal,
    NotificationPayload? payload,
  })
  scheduleReminder;

  final _pending = <int, Future<void>>{};

  static String _itemId(int eventId) => 'events:$eventId';

  @override
  void addListener(VoidCallback listener) => store.addListener(listener);

  @override
  void removeListener(VoidCallback listener) => store.removeListener(listener);

  @override
  bool isSet(int eventId) =>
      isAccountCurrent() &&
      store.upcoming(uid).any((item) => item.id == _itemId(eventId));

  @override
  Future<void> set(EventReminder reminder) =>
      _change(reminder.eventId, () => _keep(reminder));

  @override
  Future<void> clear(int eventId) =>
      _change(eventId, () => store.remove(uid, _itemId(eventId)));

  // an event refresh and a tap can change the same platform notification
  Future<void> _change(int eventId, Future<void> Function() change) async {
    final previous = _pending[eventId];
    final done = Completer<void>();
    _pending[eventId] = done.future;
    try {
      if (previous != null) await previous;
      if (isAccountCurrent()) await change();
    } finally {
      if (identical(_pending[eventId], done.future)) _pending.remove(eventId);
      done.complete();
    }
  }

  Future<void> _keep(EventReminder reminder) async {
    final id = _itemId(reminder.eventId);
    final start = reminder.startsAt.toLocal();
    final wasSet = isSet(reminder.eventId);
    await store.put(
      uid,
      UpcomingItem(
        id: id,
        moduleId: 'events',
        kind: UpcomingKind.eventReminder,
        title: reminder.title,
        startsAt: start,
        route: '/module/events',
      ),
    );
    if (!isSet(reminder.eventId) || !remindersOn()) return;

    final remindAt = start.subtract(_reminderLead);
    if (!remindAt.isAfter(now())) {
      if (wasSet) await store.cancelReminder(id);
      return;
    }

    final time = DateFormat.Hm(l10n.localeName).format(start);
    try {
      await scheduleReminder(
        id: UpcomingStore.notificationIdOf(id),
        title: reminder.title,
        body: l10n.eventsReminderBody(reminder.title, time),
        whenLocal: remindAt,
        payload: NotificationPayload(moduleRoute('events'), {
          'eventToken': reminder.publicToken,
          'uid': uid,
        }),
      );
    } finally {
      // sign out or a settings change can cancel before scheduling finishes
      if (!isSet(reminder.eventId) || !remindersOn()) {
        await store.cancelReminder(id);
      }
    }
  }
}
