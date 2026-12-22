import 'dart:async';

import 'package:flutter/foundation.dart';

// closed until home knows there is no tour or the tour is over, prompts wait for it
class HomeTourGate extends ChangeNotifier {
  final _opened = Completer<void>();

  bool get isOpen => _opened.isCompleted;
  Future<void> get opened => _opened.future;

  void open() {
    if (isOpen) return;
    _opened.complete();
    notifyListeners();
  }
}
