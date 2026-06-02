import 'package:flutter/material.dart';

import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/features/news/news.dart';

import 'events_module.dart';

const _eventPrefix = 'event_';

bool openEventFromFeed(
  BuildContext context,
  FeedItem item,
  List<ModuleDescriptor> visible,
) {
  if (item.kind != FeedKind.event || !item.id.startsWith(_eventPrefix)) {
    return false;
  }
  final token = item.id.substring(_eventPrefix.length);
  if (token.isEmpty || !visible.any((module) => module.id == eventsModule.id)) {
    return false;
  }

  openEventByToken(context, token);
  return true;
}

void openEventByToken(BuildContext context, String token) {
  Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      settings: RouteSettings(name: '/module/events', arguments: token),
      builder: (context) =>
          buildEventsModule(context, initialEventToken: token),
    ),
  );
}
