import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

const _channel = OptionalMethodChannel('numer/phone_settings');

// the page of the phone where notifications of the app are allowed
Future<void> openNotificationSettings() =>
    defaultTargetPlatform == TargetPlatform.android
    ? _channel.invokeMethod<bool>('notifications')
    : launchUrl(Uri.parse('app-settings:'));
