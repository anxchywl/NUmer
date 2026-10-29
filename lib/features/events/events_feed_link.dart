import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/features/news/news.dart';

import 'events_module.dart';

const _eventPrefix = 'event_';

bool openEventFromFeed(
  FeedItem item,
  List<ModuleDescriptor> visible, {
  required void Function(ModuleDescriptor events, String token) open,
}) {
  if (item.kind != FeedKind.event || !item.id.startsWith(_eventPrefix)) {
    return false;
  }
  final token = item.id.substring(_eventPrefix.length);
  final events = visible
      .where((module) => module.id == eventsModule.id)
      .firstOrNull;
  if (token.isEmpty || events == null) return false;

  open(events, token);
  return true;
}
