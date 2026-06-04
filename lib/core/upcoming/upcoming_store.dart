import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:numer_app/core/config/app_config.dart';

import 'upcoming_item.dart';

// personal items modules put on home, kept per user on this device and never synced
class UpcomingStore extends ChangeNotifier {
  UpcomingStore(
    this._prefs, {
    required Future<void> Function(int id) cancelNotification,
    DateTime Function() now = DateTime.now,
  }) : _cancelNotification = cancelNotification,
       _now = now;

  final SharedPreferences _prefs;
  final Future<void> Function(int id) _cancelNotification;
  final DateTime Function() _now;

  static String _key(String uid) => 'upcoming_v1_$uid';

  // a reminder for an item uses this id, so the item can take it down
  static int notificationIdOf(String itemId) => stableHash(itemId) & 0x7FFFFFFF;

  List<UpcomingItem> upcoming(String uid) {
    final now = _now();
    return _read(uid).where((item) => !item.startsAt.isBefore(now)).toList()
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
  }

  Future<void> put(String uid, UpcomingItem item) {
    final now = _now();
    final all = [..._read(uid).where((other) => other.id != item.id), item];
    final kept = all.where((other) => !other.startsAt.isBefore(now)).toList();
    final dropped = all.where((other) => other.startsAt.isBefore(now));
    return _write(uid, kept, dropped: dropped.map((other) => other.id));
  }

  // cancels even when nothing is stored, the reminder may still be pending
  Future<void> remove(String uid, String id) =>
      _write(uid, _read(uid).where((item) => item.id != id), dropped: [id]);

  Future<void> cancelReminder(String id) =>
      _cancelNotification(notificationIdOf(id));

  Future<void> cancelRemindersForModules(String uid, Set<String> moduleIds) =>
      _cancelReminders(
        _read(
          uid,
        ).where((item) => moduleIds.contains(item.moduleId)).map((i) => i.id),
      );

  Future<void> clear(String uid) async {
    final dropped = _read(uid);
    await _prefs.remove(_key(uid));
    notifyListeners();
    await _cancelReminders(dropped.map((item) => item.id));
  }

  List<UpcomingItem> _read(String uid) {
    final raw = _prefs.getString(_key(uid));
    if (raw == null) return const [];
    final entries = jsonDecode(raw) as List<dynamic>;
    return entries.map(UpcomingItem.fromJson).nonNulls.toList();
  }

  Future<void> _write(
    String uid,
    Iterable<UpcomingItem> items, {
    required Iterable<String> dropped,
  }) async {
    final ids = dropped.toList();
    final encoded = jsonEncode([for (final item in items) item.toJson()]);
    await _prefs.setString(_key(uid), encoded);
    notifyListeners();
    await _cancelReminders(ids);
  }

  Future<void> _cancelReminders(Iterable<String> itemIds) async {
    for (final id in itemIds) {
      await cancelReminder(id);
    }
  }
}
