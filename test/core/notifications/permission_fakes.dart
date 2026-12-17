import 'package:firebase_messaging/firebase_messaging.dart';

class _Settings implements NotificationSettings {
  _Settings(this.authorizationStatus);

  @override
  final AuthorizationStatus authorizationStatus;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class PermissionMessaging implements FirebaseMessaging {
  PermissionMessaging(this.status);

  AuthorizationStatus status;
  bool grants = true;
  var requests = 0;

  @override
  Future<NotificationSettings> getNotificationSettings() async =>
      _Settings(status);

  @override
  Future<NotificationSettings> requestPermission({
    bool alert = true,
    bool announcement = false,
    bool badge = true,
    bool carPlay = false,
    bool criticalAlert = false,
    bool provisional = false,
    bool sound = true,
    bool providesAppNotificationSettings = false,
  }) async {
    requests++;
    status = grants
        ? AuthorizationStatus.authorized
        : AuthorizationStatus.denied;
    return _Settings(status);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
