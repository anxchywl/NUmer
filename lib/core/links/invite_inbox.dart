import 'package:flutter/foundation.dart';

// holds the latest opened invite until somebody signed in can see it
class InviteInbox extends ChangeNotifier {
  static final instance = InviteInbox();

  String? _token;

  bool get hasPending => _token != null;

  void add(String token) {
    _token = token;
    notifyListeners();
  }

  String? take() {
    final token = _token;
    _token = null;
    return token;
  }

  void clear() => _token = null;
}
