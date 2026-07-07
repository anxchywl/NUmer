import 'dart:async';

// closed until home knows there is no tour or the tour is over, prompts wait for it
class HomeTourGate {
  final _opened = Completer<void>();

  bool get isOpen => _opened.isCompleted;
  Future<void> get opened => _opened.future;

  void open() {
    if (!isOpen) _opened.complete();
  }
}
