import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

Future<String> ensureDeviceId() async {
  final prefs = await SharedPreferences.getInstance();
  const key = 'device_id';
  final existing = prefs.getString(key);
  if (existing != null && existing.isNotEmpty) {
    return existing;
  }

  List<int> bytes;
  try {
    final rand = Random.secure();
    bytes = List<int>.generate(16, (_) => rand.nextInt(256));
  } on UnsupportedError {
    final rand = Random();
    bytes = List<int>.generate(16, (_) => rand.nextInt(256));
  }
  final generated = base64UrlEncode(bytes).replaceAll('=', '');
  await prefs.setString(key, generated);
  return generated;
}
