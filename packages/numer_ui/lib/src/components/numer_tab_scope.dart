import 'package:flutter/widgets.dart';

// says that the page under it is a tab, so it lines up with the other tabs and has no way back
class NumerTabScope extends InheritedWidget {
  const NumerTabScope({
    super.key,
    required this.trailing,
    required super.child,
  });

  // stands last in the header, the avatar in the app
  final Widget trailing;

  static NumerTabScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NumerTabScope>();

  @override
  bool updateShouldNotify(NumerTabScope old) => old.trailing != trailing;
}
