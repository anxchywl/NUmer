import 'package:flutter/foundation.dart';

enum UpcomingKind {
  pianoBooking,
  eventReminder(isKeptWhenPast: true);

  const UpcomingKind({this.isKeptWhenPast = false});

  // events lists the past ones you went to
  final bool isKeptWhenPast;
}

@immutable
class UpcomingItem {
  const UpcomingItem({
    required this.id,
    required this.moduleId,
    required this.kind,
    required this.title,
    required this.startsAt,
    required this.route,
    this.isCancelled = false,
  });

  final String id;
  final String moduleId;
  final UpcomingKind kind;
  final String title;
  final DateTime startsAt;
  final String route;

  // stays in its place until the start, without reminders
  final bool isCancelled;

  UpcomingItem cancelled() => UpcomingItem(
    id: id,
    moduleId: moduleId,
    kind: kind,
    title: title,
    startsAt: startsAt,
    route: route,
    isCancelled: true,
  );

  // null for an entry this build cannot read
  static UpcomingItem? fromJson(Object? json) {
    if (json case {
      'id': final String id,
      'moduleId': final String moduleId,
      'kind': final String kindName,
      'title': final String title,
      'startsAt': final int startsAt,
      'route': final String route,
    }) {
      final kind = UpcomingKind.values.asNameMap()[kindName];
      if (kind == null) return null;
      return UpcomingItem(
        id: id,
        moduleId: moduleId,
        kind: kind,
        title: title,
        startsAt: DateTime.fromMillisecondsSinceEpoch(startsAt, isUtc: true),
        route: route,
        isCancelled: json['isCancelled'] == true,
      );
    }
    return null;
  }

  Map<String, Object> toJson() => {
    'id': id,
    'moduleId': moduleId,
    'kind': kind.name,
    'title': title,
    'startsAt': startsAt.millisecondsSinceEpoch,
    'route': route,
    if (isCancelled) 'isCancelled': true,
  };
}
