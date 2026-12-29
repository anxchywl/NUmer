import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:numer_app/app/launch/launch_timeline.dart';

const _accentKey = 'launch_accent_v1';
const _waitKey = 'launch_wait_v1';

// what earlier launches leave for the picture of the next one
class LaunchMemory {
  const LaunchMemory(this._prefs);

  final SharedPreferences _prefs;

  Color? get accent {
    final saved = _prefs.getInt(_accentKey);
    return saved == null ? null : Color(saved);
  }

  double get expectedWait => _prefs.getDouble(_waitKey) ?? homeAt;

  void keepAccent(Color accent) {
    final value = accent.toARGB32();
    if (_prefs.getInt(_accentKey) == value) return;
    unawaited(_prefs.setInt(_accentKey, value));
  }

  // halfway to the new wait, so one odd launch does not set the pace
  void keepWait(double seconds) {
    final wait = seconds.clamp(0.0, longestRise);
    unawaited(_prefs.setDouble(_waitKey, (expectedWait + wait) / 2));
  }
}
