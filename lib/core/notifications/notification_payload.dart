import 'dart:convert';

import 'package:flutter/foundation.dart';

const routeTabHome = '/tab/home';
const routeTabHabits = '/tab/habits';
const routeTabStudy = '/tab/study';
const routeTabGroups = '/tab/groups';
const routeTabCampus = '/tab/campus';

String moduleRoute(String id) => '/module/$id';

// the screen a notification is about, carried by local and push notifications
@immutable
class NotificationPayload {
  const NotificationPayload(this.route, [this.args = const {}]);

  final String route;
  final Map<String, String> args;

  String encode() =>
      jsonEncode({'route': route, if (args.isNotEmpty) 'args': args});

  static NotificationPayload? decode(String? raw) {
    final json = _parse(raw);
    if (json is! Map<String, dynamic>) return null;
    return _build(json['route'], json['args']);
  }

  // push data values are strings, so the arguments arrive as json text
  static NotificationPayload? fromPushData(Map<String, dynamic> data) {
    final raw = data['args'];
    if (raw == null) return _build(data['route'], null);
    final args = raw is String ? _parse(raw) : null;
    if (args == null) return null;
    return _build(data['route'], args);
  }

  // anything another sender or an older build wrote may not be json
  static Object? _parse(String? raw) {
    if (raw == null) return null;
    try {
      return jsonDecode(raw);
    } on FormatException {
      return null;
    }
  }

  static NotificationPayload? _build(Object? route, Object? args) {
    if (route is! String || !route.startsWith('/')) return null;
    if (args == null) return NotificationPayload(route);
    if (args is! Map<String, dynamic>) return null;
    if (args.values.any((value) => value is! String)) return null;
    return NotificationPayload(route, args.cast<String, String>());
  }

  @override
  bool operator ==(Object other) =>
      other is NotificationPayload &&
      other.route == route &&
      mapEquals(other.args, args);

  @override
  int get hashCode => Object.hash(
    route,
    Object.hashAllUnordered(
      args.entries.map((entry) => Object.hash(entry.key, entry.value)),
    ),
  );
}
