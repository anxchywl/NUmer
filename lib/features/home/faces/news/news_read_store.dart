import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// which news each account has seen on home, on this device only
class NewsReadStore extends ChangeNotifier {
  NewsReadStore(this._prefs);

  final SharedPreferences _prefs;

  String _key(String uid) => 'home_news_read_v1_$uid';

  Set<String> read(String uid) =>
      _prefs.getStringList(_key(uid))?.toSet() ?? const {};

  // forgets what left the feed, so the list never grows past it
  Future<void> markRead(
    String uid,
    String id, {
    required Iterable<String> feedIds,
  }) async {
    final before = read(uid);
    if (before.contains(id)) return;
    final written = _prefs.setStringList(_key(uid), [
      for (final known in feedIds)
        if (known == id || before.contains(known)) known,
    ]);
    notifyListeners();
    await written;
  }
}
