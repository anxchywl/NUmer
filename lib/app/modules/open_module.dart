import 'package:flutter/material.dart';

import 'package:numer_app/core/modules/module_camera.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/features/events/events.dart';

// how a part of the app opens a module, the shell shows it in its tab when it has one
typedef ModuleOpener =
    void Function(
      BuildContext context,
      ModuleDescriptor module, {
      String? eventToken,
    });

Future<void> openModule(
  BuildContext context,
  ModuleDescriptor descriptor, {
  String? eventToken,
}) => Navigator.of(context, rootNavigator: true).push(
  MaterialPageRoute<void>(
    settings: RouteSettings(
      name: '/module/${descriptor.id}',
      arguments: eventToken,
    ),
    builder: (context) => ModuleCamera(
      id: descriptor.id,
      child: buildModule(context, descriptor, eventToken: eventToken),
    ),
  ),
);

Widget buildModule(
  BuildContext context,
  ModuleDescriptor descriptor, {
  String? eventToken,
}) => eventToken != null && descriptor.id == eventsModule.id
    ? buildEventsModule(context, initialEventToken: eventToken)
    : descriptor.builder(context);
