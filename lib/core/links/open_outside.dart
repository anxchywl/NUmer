import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

Future<bool> openOutside(Uri url) async {
  try {
    return await launchUrl(url, mode: LaunchMode.externalApplication);
  } on PlatformException {
    return false;
  }
}
