import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _key = 'avatar_motion_v1';

// whether the characters move, one choice for the device like the theme
class AvatarMotion extends ChangeNotifier {
  AvatarMotion(this._prefs);

  final SharedPreferences _prefs;

  bool get isOn => _prefs.getBool(_key) ?? true;

  Future<void> set(bool isOn) async {
    if (isOn == this.isOn) return;
    // what is remembered is there at once, the write may finish later
    final written = _prefs.setBool(_key, isOn);
    notifyListeners();
    await written;
  }
}
