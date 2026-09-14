import 'package:flutter/material.dart';

import 'package:numer_app/app/shell/shell_tabs.dart';

// a tab that has no place in the bar opens as a page with a way back
void openTabPage(BuildContext context, ShellTab tab) {
  Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      settings: RouteSettings(name: '/tab/${tab.destination.name}'),
      builder: (context) => Scaffold(body: tab.builder(context)),
    ),
  );
}
