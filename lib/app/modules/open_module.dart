import 'package:flutter/material.dart';

import 'package:numer_app/core/modules/module_camera.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/features/events/events.dart';
import 'package:numer_app/features/muto/muto.dart';

// how a part of the app opens a module, the shell shows it in its tab when it has one;
// item is what to show inside it: the token of an event or the id of a listing
typedef ModuleOpener =
    void Function(
      BuildContext context,
      ModuleDescriptor module, {
      String? item,
    });

Future<void> openModule(
  BuildContext context,
  ModuleDescriptor descriptor, {
  String? item,
}) => Navigator.of(context, rootNavigator: true).push(
  MaterialPageRoute<void>(
    settings: RouteSettings(name: '/module/${descriptor.id}', arguments: item),
    builder: (context) => ModuleCamera(
      id: descriptor.id,
      child: buildModule(context, descriptor, item: item),
    ),
  ),
);

Widget buildModule(
  BuildContext context,
  ModuleDescriptor descriptor, {
  String? item,
}) {
  if (item != null) {
    if (descriptor.id == eventsModule.id) {
      return buildEventsModule(context, initialEventToken: item);
    }
    if (descriptor.id == mutoModule.id) {
      return buildMutoModule(context, initialListingId: item);
    }
  }
  return descriptor.builder(context);
}
