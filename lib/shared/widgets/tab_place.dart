import 'package:flutter/widgets.dart';

// the number of a tab in the pager, it changes with the order of the tabs
class TabPlace extends InheritedWidget {
  const TabPlace({super.key, required this.index, required super.child});

  final int index;

  static int? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TabPlace>()?.index;

  @override
  bool updateShouldNotify(TabPlace old) => old.index != index;
}
