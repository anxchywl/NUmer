import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _soundsKey = 'touch_sounds_v1';
const _vibrationKey = 'touch_vibration_v1';

// a phone without it stays silent
const _sounds = OptionalMethodChannel('numer/touch_sounds');

// how a touch answers, one choice for the device like the theme
class TouchFeedback extends ChangeNotifier {
  TouchFeedback(this._prefs) {
    NumerFeedback.player = _play;
  }

  final SharedPreferences _prefs;

  bool get hasSounds => _prefs.getBool(_soundsKey) ?? true;
  bool get hasVibration => _prefs.getBool(_vibrationKey) ?? true;

  Future<void> setSounds(bool isOn) => _set(_soundsKey, isOn);
  Future<void> setVibration(bool isOn) => _set(_vibrationKey, isOn);

  Future<void> _set(String key, bool isOn) async {
    // what is remembered is there at once, the write may finish later
    final written = _prefs.setBool(key, isOn);
    notifyListeners();
    await written;
  }

  void _play(NumerTouch touch) {
    if (hasVibration) NumerFeedback.vibrate(touch);
    if (hasSounds) unawaited(_sounds.invokeMethod<void>('play', touch.name));
  }
}
