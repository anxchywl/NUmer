import 'package:flutter/widgets.dart';

import 'package:numer_app/app/modules/open_module.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/core/upcoming/upcoming_item.dart';

bool openUpcomingItem(
  BuildContext context,
  UpcomingItem item,
  List<ModuleDescriptor> visible, {
  ModuleOpener open = openModule,
}) {
  for (final module in visible) {
    if (module.id != item.moduleId) continue;
    open(context, module, item: item.moduleItem);
    return true;
  }
  return false;
}
