import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/auth/auth.dart';

// what a tab root header reads from the app state
class FakeAppState extends ChangeNotifier implements AppState {
  @override
  int get streakCount => 0;

  @override
  bool get hasStudyToday => false;

  @override
  String? get profileName => null;

  @override
  int? get profileAvatarIndex => null;

  @override
  int? get profileAvatarColorValue => null;

  @override
  Uint8List? get profileAvatarImage => null;

  @override
  Map<String, bool> get timerRunning => const {};

  @override
  Map<String, bool> get stopwatchRunning => const {};

  @override
  Map<String, bool> get pomodoroRunning => const {};

  @override
  Map<String, bool> get pomodoroPaused => const {};

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUser implements User {
  @override
  String get uid => 'u1';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeAuthController extends ChangeNotifier implements AuthController {
  @override
  User? get currentUser => _FakeUser();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
