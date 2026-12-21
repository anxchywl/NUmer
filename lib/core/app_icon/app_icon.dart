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
  Color? Function()? _readAccent;
  Color? _waiting;
  int? _applied;

  bool get isOn => _prefs.getBool(_key) ?? false;

  Future<void> set(bool isOn) async {
    // what is remembered is there at once, the write may finish later
    final written = _prefs.setBool(_key, isOn);
    notifyListeners();
    await written;
  }

  // android may close the app, and a previous change may have died halfway
  void reconcileOnHide(Color? Function() readAccent) {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    _readAccent = readAccent;
    _hiding ??= AppLifecycleListener(onHide: _wearWaiting);
  }

  Future<void> follow(Color accent) async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return _wear(isOn ? nearestIconColor(accent) : iconColors.first);
    }
    _waiting = accent;
    _hiding ??= AppLifecycleListener(onHide: _wearWaiting);
  }

  Future<void> _wearWaiting() async {
    final accent = _readAccent?.call() ?? _waiting;
    _waiting = null;
    var wanted = iconColors.first;
    if (isOn) {
      if (accent == null) return;
      wanted = nearestIconColor(accent);
    }
    if (_applied == wanted) return;
    await _wear(wanted);
    _applied = wanted;
  }

  Future<void> _wear(int color) =>
      _channel.invokeMethod<void>('wear', iconNameOf(color));

  @override
  void dispose() {
    _hiding?.dispose();
    super.dispose();
  }
}
