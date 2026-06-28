import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

// a tab holds this while its own sideways drag runs, so the shell does not turn the page
class TabSwipeLock extends ChangeNotifier {
  final Set<Object> _holders = {};

  bool get isLocked => _holders.isNotEmpty;

  // null when the page is shown outside the shell
  static TabSwipeLock? maybeOf(BuildContext context) =>
      context.read<TabSwipeLock?>();

  void hold(Object holder) {
    final wasLocked = isLocked;
    _holders.add(holder);
    if (!wasLocked) notifyListeners();
  }

  void release(Object holder) {
    if (_holders.remove(holder) && !isLocked) notifyListeners();
  }
}
