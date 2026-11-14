import 'package:flutter/foundation.dart';

import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/upcoming/upcoming_item.dart';

const _soon = Duration(hours: 1);

@immutable
class UpcomingFaceData {
  const UpcomingFaceData({
    required this.items,
    required this.now,
    this.openable = const {},
  });

  // the earliest first, none has started
  final List<UpcomingItem> items;
  final DateTime now;

  // modules that can be opened at all
  final Set<String> openable;

  UpcomingItem? get next => items.firstOrNull;

  bool canOpen(UpcomingItem item) => openable.contains(item.moduleId);

  // minutes to the next one within its last hour, null before that or when it is cancelled
  int? get minutesLeft {
    if (next?.isCancelled ?? true) return null;
    final left = next?.startsAt.difference(now);
    if (left == null || left > _soon) return null;
    return (left.inSeconds / 60).ceil().clamp(1, 60);
  }

  int daysUntil(UpcomingItem item) =>
      item.startsAt.toLocal().calendarDaysSince(now);

  // how long the tile stays right without a change of the store
  Duration? get validFor {
    final left = next?.startsAt.difference(now);
    if (left == null) return null;
    if (left > _soon) return left - _soon;
    final untilNextMinute =
        left.inMicroseconds % Duration.microsecondsPerMinute;
    return Duration(
      microseconds: untilNextMinute == 0 && left > Duration.zero
          ? Duration.microsecondsPerMinute
          : untilNextMinute,
    );
  }
}
