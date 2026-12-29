import 'package:flutter/foundation.dart';

// a link opened while signed out belongs to whoever signs in next
class LinkInbox extends ChangeNotifier {
  String? _pending;
  String? _owner;

  bool get hasPending => _pending != null;

  void add(String value) {
    _pending = value;
    _owner = null;
    notifyListeners();
  }

  void accountChanged(String? previous, String? uid) {
    if (!hasPending) return;
    _owner ??= previous;
    if (uid != null && _owner != null && uid != _owner) clear();
  }

  String? take() {
    final pending = _pending;
    clear();
    return pending;
  }

  void clear() {
    _pending = null;
    _owner = null;
  }
}
