import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'icon_colors.dart';

const _key = 'app_icon_accent_v1';

const _channel = OptionalMethodChannel('numer/app_icon');

// whether the icon on the home screen takes the accent, one choice for the device
class AppIcon extends ChangeNotifier {
  AppIcon(this._prefs);

  final SharedPreferences _prefs;
  AppLifecycleListener? _hiding;
  Color? _waiting;

  bool get isOn => _prefs.getBool(_key) ?? false;

  Future<void> set(bool isOn) async {
    // what is remembered is there at once, the write may finish later
    final written = _prefs.setBool(_key, isOn);
    notifyListeners();
    await written;
  }

  // android can close the app over a new icon, so it changes out of sight.
  // ios shows a message about it and only allows it in sight
  Future<void> follow(Color accent) async {
    if (defaultTargetPlatform != TargetPlatform.android) return _wear(accent);
    _waiting = accent;
    _hiding ??= AppLifecycleListener(onHide: _wearWaiting);
  }

  void _wearWaiting() {
    final accent = _waiting;
    _waiting = null;
    if (accent != null) unawaited(_wear(accent));
  }

  // the phone knows what it wears and does nothing when it is the same
  Future<void> _wear(Color accent) => _channel.invokeMethod<void>(
    'wear',
    iconNameOf(isOn ? nearestIconColor(accent) : iconColors.first),
  );

  @override
  void dispose() {
    _hiding?.dispose();
    super.dispose();
  }
}
