import 'package:flutter/widgets.dart';

import 'package:numer_app/app/modules/open_module.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/core/upcoming/upcoming_item.dart';

bool openUpcomingItem(
  BuildContext context,
  UpcomingItem item,
  List<ModuleDescriptor> visible,
) {
  for (final module in visible) {
    if (module.id != item.moduleId) continue;
    openModule(context, module);
    return true;
  }
  return false;
}
