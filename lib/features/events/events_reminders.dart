import 'dart:async';

import 'package:events_feature/events_host.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import 'package:numer_app/core/notifications/notification_payload.dart';
import 'package:numer_app/core/notifications/notifications.dart';
import 'package:numer_app/core/upcoming/upcoming_item.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/l10n/app_localizations.dart';

const _moduleId = 'events';
const _eveningHour = 18;
const _morningHour = 9;
const _lead = Duration(hours: 1);

// a morning reminder closer to the start would only double the last one
const _morningGap = Duration(hours: 2);

class UpcomingEventsReminders implements EventsReminders, Listenable {
  UpcomingEventsReminders({
    required this.uid,
    required this.isAccountCurrent,
    required this.remindersOn,
    required this.store,
    required this.l10n,
    this.onTelegramReminding,
    this.scheduleReminder = Notifs.scheduleOnce,
    this.now = DateTime.now,
  });

  final String uid;
  final bool Function() isAccountCurrent;
  final bool Function() remindersOn;
  final Future<void> Function(bool isOn)? onTelegramReminding;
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

  // shared, the settings remind again while events stands open
  static final _pending = <int, Future<void>>{};

  static String _itemId(int eventId) => '$_moduleId:$eventId';

  static int? _eventId(UpcomingItem item) =>
      int.tryParse(item.id.split(':').last);

  @override
  void addListener(VoidCallback listener) => store.addListener(listener);

  @override
  void removeListener(VoidCallback listener) => store.removeListener(listener);

  @override
  bool isSet(int eventId) =>
      isAccountCurrent() && store.contains(uid, _itemId(eventId));

  @override
  Map<int, KeptEvent> get kept => {
    if (isAccountCurrent())
      for (final item in store.itemsOf(uid, _moduleId))
        ?_eventId(item): KeptEvent(
          title: item.title,
          startsAt: item.startsAt,
          publicToken: item.moduleItem,
          isCancelled: item.isCancelled,
        ),
  };

  @override
  Future<void> markCancelled(int eventId) =>
      _change(eventId, () => _cancel(eventId));

  @override
  Future<void> set(EventReminder reminder) =>
      _change(reminder.eventId, () => _keep(reminder));

  @override
  Future<void> clear(int eventId) =>
      _change(eventId, () => store.remove(uid, _itemId(eventId)));

  @override
  Future<void> leaveToTelegram(bool isTelegramReminding) async {
    if (!isAccountCurrent()) return;
    await onTelegramReminding?.call(isTelegramReminding);
  }

  // for events set earlier, whose reminders were switched off since
  Future<void> remindAgain() async {
    for (final eventId in kept.keys) {
      await _change(eventId, () async {
        final item = _stored(eventId);
        if (item == null || item.isCancelled || !remindersOn()) {
          return;
        }
        await _remind(item);
      });
    }
  }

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

  UpcomingItem? _stored(int eventId) => store
      .itemsOf(uid, _moduleId)
      .where((item) => item.id == _itemId(eventId))
      .firstOrNull;

  Future<void> _cancel(int eventId) async {
    final item = _stored(eventId);
    if (item == null) return;
    await store.put(uid, item.cancelled());
    await store.cancelReminder(item.id);
  }

  Future<void> _keep(EventReminder reminder) async {
    final wasSet = isSet(reminder.eventId);
    final item = UpcomingItem(
      id: _itemId(reminder.eventId),
      moduleId: _moduleId,
      kind: UpcomingKind.eventReminder,
      title: reminder.title,
      startsAt: reminder.startsAt.toLocal(),
      route: '/module/events',
      moduleItem: reminder.publicToken,
    );
    await store.put(uid, item);
    if (!_isWanted(item) || !remindersOn()) return;

    // an earlier start may have left some that no longer fit
    if (wasSet) await store.cancelReminder(item.id);
    await _remind(item);
  }

  bool _isWanted(UpcomingItem item) =>
      isAccountCurrent() && store.contains(uid, item.id);

  Future<void> _remind(UpcomingItem item) async {
    final start = item.startsAt.toLocal();
    try {
      for (final (slot, at) in _times(start).indexed) {
        if (at.isAfter(now())) await _schedule(item, start, slot, at);
      }
    } finally {
      // sign out or a settings change can cancel before scheduling finishes
      if (!_isWanted(item) || !remindersOn()) {
        await store.cancelReminder(item.id);
      }
    }
  }

  // an hour before, the evening before and that morning, all in local time
  List<DateTime> _times(DateTime start) {
    final morning = DateTime(start.year, start.month, start.day, _morningHour);
    return [
      start.subtract(_lead),
      DateTime(start.year, start.month, start.day - 1, _eveningHour),
      if (start.difference(morning) >= _morningGap) morning,
    ];
  }

  Future<void> _schedule(
    UpcomingItem item,
    DateTime start,
    int slot,
    DateTime at,
  ) {
    final time = DateFormat.Hm(l10n.localeName).format(start);
    return scheduleReminder(
      id: UpcomingStore.notificationIdOf(item.id, slot),
      title: item.title,
      body: at.day == start.day
          ? l10n.eventsReminderBody(item.title, time)
          : l10n.eventsReminderBodyTomorrow(item.title, time),
      whenLocal: at,
      payload: NotificationPayload(moduleRoute(_moduleId), {
        'eventToken': ?item.moduleItem,
        'uid': uid,
      }),
    );
  }
}
