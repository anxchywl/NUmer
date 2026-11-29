import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/features/clavis/clavis.dart';
import 'package:numer_app/features/events/events.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/muto/muto.dart';

// order is the row order of the study and campus roots
const List<ModuleDescriptor> moduleRegistry = [
  gradusModule,
  eventsModule,
  mutoModule,
  clavisModule,
];

List<ModuleDescriptor> visibleModules(
  ModuleSection section,
  AppConfigService config,
  String uid, {
  List<ModuleDescriptor> registry = moduleRegistry,
}) => [
  for (final descriptor in registry)
    if (descriptor.section == section &&
        config.isModuleVisible(descriptor.flagId, uid) &&
        (!descriptor.needsBaseUrl ||
            config.moduleBaseUrl(descriptor.flagId) != null))
      descriptor,
];
