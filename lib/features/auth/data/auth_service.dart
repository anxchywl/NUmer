import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'package:numer_app/core/notifications/notifications.dart';
import 'package:numer_app/core/notifications/push_taps.dart';
import 'package:numer_app/core/data/storage.dart';
import 'package:numer_app/core/data/sync_service.dart';
import 'package:numer_app/core/data/user_storage.dart';
import 'package:numer_app/core/data/local_database.dart';
import 'package:numer_app/core/observability/crash_reporter.dart';
import 'account_deletion.dart';
import 'auth_code_api.dart';
import 'auth_error_kind.dart';
import 'bootstrap_wait.dart';
import 'email_verification.dart';
import 'local_user_data.dart';
import 'nudge_title.dart';
import 'password_reset.dart';
import 'device_id.dart';
import 'profile_document.dart';
import 'pending_nudges.dart';
import 'push_token.dart';

export 'account_deletion.dart';
export 'auth_error_kind.dart';
export 'bootstrap_wait.dart' show AuthFailure;

class AuthController extends ChangeNotifier
    with EmailVerification, PasswordReset {
  AuthController({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
    AuthCodeApi? codeApi,
    CrashReporter? crashReporter,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance,
       _functionsOverride = functions,
       _crash = crashReporter ?? NoopCrashReporter(),
       codeApi = codeApi ?? FunctionsAuthCodeApi() {
    _subscription = _auth.authStateChanges().listen(_handleAuthState);
  }

  final FirebaseAuth _auth;
  final CrashReporter _crash;
  final FirebaseFirestore _firestore;
  final FirebaseFunctions? _functionsOverride;
  @override
  final AuthCodeApi codeApi;
  SyncService? _syncService;
  late final StreamSubscription<User?> _subscription;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _profileSub;
  StreamSubscription<String>? _fcmTokenSub;
  StreamSubscription<RemoteMessage>? _fcmMessageSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _nudgesSub;

  User? _currentUser;
  Map<String, dynamic>? _profileData;
  Map<String, dynamic>? _localProfile;
  SyncStatus? _lastSyncStatus;
  bool _profileReady = false;
  bool _isBusy = false;
  bool _initialized = false;
  Future<void>? _initializingUser;
  bool _syncReady = false;
  bool _forcedLoggedOut = false;
  bool _requiresEmailVerification = false;
  bool _pendingAccountDeletedMessage = false;
  bool _isBootstrapping = false;
  bool _isSigningOut = false;

  User? get currentUser => _currentUser;
  @override
  FirebaseAuth get firebaseAuth => _auth;
  Map<String, dynamic>? get profile => _localProfile == null
      ? _profileData
      : {...?_profileData, ..._localProfile!};
  bool get isProfileReady => _profileReady;
  bool get isBusy => _isBusy;
  bool get isInitialized => _initialized;
  bool get isSyncReady => _currentUser == null || _syncReady;
  bool get wasForcedLoggedOut => _forcedLoggedOut;
  bool get requiresEmailVerification => _requiresEmailVerification;
  bool get isBootstrapping => _isBootstrapping;
  bool get isSigningOut => _isSigningOut;

  bool consumeAccountDeletedMessage() {
    if (!_pendingAccountDeletedMessage) return false;
    _pendingAccountDeletedMessage = false;
    return true;
  }

  void attachSyncService(SyncService service) {
    _syncService?.removeListener(_retryWhenOnline);
    _syncService = service;
    service.addListener(_retryWhenOnline);
  }

  // a first sign-in that timed out offline prepares again once the device is back online
  void _retryWhenOnline() {
    final status = _syncService?.status;
    final cameOnline =
        _lastSyncStatus == SyncStatus.offline && status != SyncStatus.offline;
    _lastSyncStatus = status;
    if (cameOnline && preparationFailed) unawaited(retryPreparation());
  }

  // a failed preparation never becomes ready, a full cache lets the user in anyway
  bool get preparationFailed => lastPreparationError != null && !isSyncReady;

  Future<void> retryPreparation() async {
    final user = _currentUser;
    if (user == null || !user.emailVerified) return;
    lastPreparationError = null;
    notifyListeners();
    // a running sync ignores a second start, so the failed first pull runs again here
    final sync = _syncService;
    if (sync != null && sync.uid == user.uid && !sync.hasPulledUser) {
      await sync.syncNow(full: true, startup: true);
    }
    if (_currentUser?.uid != user.uid) return;
    _startPreparation(user);
    notifyListeners();
  }

  void clearForcedLogoutFlag() {
    if (!_forcedLoggedOut) return;
    _forcedLoggedOut = false;
    notifyListeners();
  }

  void _handleAuthState(User? user) {
    final previousUid = _currentUser?.uid;
    _currentUser = user;
    _initialized = true;
    // firebase can switch accounts without a null event in between
    if (user?.uid != previousUid) _localProfile = null;

    if (user == null) {
      _requiresEmailVerification = false;
      lastPreparationError = null;
      _syncReady = false;
      _initializingUser = null;
      _profileData = null;
      _profileReady = false;
      _isBootstrapping = false;
      _isSigningOut = false;
      _profileSub?.cancel();
      _profileSub = null;
      _localProfile = null;
      _fcmTokenSub?.cancel();
      _fcmMessageSub?.cancel();
      _nudgesSub?.cancel();
      UserStorage.setCurrentUser(null);
      _performSignOutCleanup(previousUid);
      notifyListeners();
      return;
    }

    if (!user.emailVerified) {
      _requiresEmailVerification = true;
      _syncService?.stop();
      _syncReady = false;
      _initializingUser = null;
      _profileData = null;
      _profileReady = false;
      _isBootstrapping = false;
      UserStorage.setCurrentUser(null);
      notifyListeners();
      return;
    }

    _requiresEmailVerification = false;
    _isSigningOut = false;
    // creating the profile writes fcmEnabled false, so the token must be saved after it
    unawaited(
      ensureProfileDocument(_firestore, user).whenComplete(() async {
        if (_currentUser?.uid != user.uid) return;
        await _registerPushToken(user);
      }),
    );
    _listenToProfile(user);
    _listenForPendingNudges(user.uid);
    lastPreparationError = null;
    _forcedLoggedOut = false;
    UserStorage.setCurrentUser(user.uid);
    _startPreparation(user);
    notifyListeners();
  }

  void _startPreparation(User user) {
    _syncReady = false;
    final future = _prepareUser(user);
    _initializingUser = future;
    unawaited(
      future
          .then((_) {
            if (identical(_initializingUser, future)) {
              _syncReady = true;
              _initializingUser = null;
              notifyListeners();
            }
          })
          .catchError((error, stack) {
            if (!identical(_initializingUser, future)) return;
            if (kDebugMode) {
              print('Failed to prepare user data: $error\n$stack');
            }
            lastPreparationError = AuthErrorKind.dataDownloadFailed;
            notifyListeners();
          }),
    );
  }

  AuthErrorKind? lastPreparationError;

  Future<void> _performSignOutCleanup(String? previousUid) async {
    if (previousUid == null) {
      await Storage.closeForSignOut();
      return;
    }
    final sync = _syncService;
    final closed = await closeSignedOutUser(
      previousUid,
      stopSync: sync?.uid == previousUid ? sync!.stop : null,
    );
    if (closed) await Notifs.cancelAll();
  }

  Future<void> _prepareUser(User user) async {
    // a direct switch stops the old account's sync before the next boxes open
    final previousSync = _syncService;
    if (previousSync?.uid != null && previousSync?.uid != user.uid) {
      await previousSync?.stop();
    }
    await Storage.configureForUser(user.uid);
    final deviceId = await ensureDeviceId();
    final hasLocalCache = LocalDatabase.instance.hasBootstrapCache();
    final needsBootstrap = !hasLocalCache;
    final existingBootstrapVersion = await Storage.getBootstrapVersionFlag();
    // a preparation that outlived its account must not seed the next one
    if (_currentUser?.uid != user.uid) return;
    final localProfile = LocalDatabase.instance.userDocOrNull;
    if (localProfile != null) {
      _profileData ??= {
        'profileName': localProfile.profileName,
        'displayName': localProfile.profileName,
        'profileComplete': localProfile.profileComplete,
        'onboardingCompleted': localProfile.onboardingCompleted,
      };
      // a profile completed offline stays complete when the cached server doc lacks it
      final localName = localProfile.profileName?.trim() ?? '';
      if (localProfile.profileComplete && localName.isNotEmpty) {
        _localProfile ??= completedProfile(localName);
      }
      _profileReady = true;
    }
    if (hasLocalCache) {
      _syncReady = true;
    }
    _isBootstrapping = needsBootstrap;
    notifyListeners();

    try {
      await _syncService?.start(
        uid: user.uid,
        deviceId: deviceId,
        onForcedLogout: _handleForcedLogout,
        bootstrap: needsBootstrap,
      );
      if (needsBootstrap) {
        await waitForBootstrapData(_syncService);
      }
      if (needsBootstrap || existingBootstrapVersion == null) {
        await Storage.setBootstrapVersionFlag(Storage.bootstrapVersion);
      }
    } finally {
      if (_isBootstrapping) {
        _isBootstrapping = false;
        notifyListeners();
      }
    }
  }

  Future<void> _registerPushToken(User user) async {
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.setAutoInitEnabled(true);
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        await saveFcmToken(_firestore, user.uid, token);
      }

      _fcmTokenSub?.cancel();
      _fcmTokenSub = messaging.onTokenRefresh.listen((newToken) async {
        if (newToken.isEmpty) return;
        await saveFcmToken(_firestore, user.uid, newToken);
      });

      _fcmMessageSub?.cancel();
      _fcmMessageSub = FirebaseMessaging.onMessage.listen(
        (message) =>
            showForegroundPush(message, fallbackTitle: fallbackNudgeTitle),
      );
    } catch (e) {
      if (kDebugMode) {
        print('Failed to register push notifications: $e');
      }
    }
  }

  Future<void> _handleForcedLogout() async {
    if (_forcedLoggedOut) return;
    _forcedLoggedOut = true;
    notifyListeners();
    await signOut();
  }

  Future<void> _clearLocalUserData(String uid, {required bool erase}) async {
    await closeLocalUserData(uid, erase: erase);
    await Notifs.cancelAll();
  }

  void _setBusy(bool value) {
    if (_isBusy == value) return;
    _isBusy = value;
    notifyListeners();
  }

  Future<AuthErrorKind?> register({
    required String email,
    required String displayName,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    final trimmedDisplayName = displayName.trim();

    if (trimmedEmail.isEmpty) {
      return AuthErrorKind.emailRequired;
    }
    if (!trimmedEmail.contains('@')) {
      return AuthErrorKind.invalidEmail;
    }
    if (trimmedDisplayName.isEmpty) {
      return AuthErrorKind.displayNameRequired;
    }
    if (password.length < 8) {
      return AuthErrorKind.weakPassword;
    }

    _setBusy(true);
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        return AuthErrorKind.accountCreationFailed;
      }

      if (user.displayName != trimmedDisplayName) {
        await user.updateDisplayName(trimmedDisplayName);
      }

      return null;
    } on FirebaseAuthException catch (e) {
      final kind = authErrorKindFor(e.code);
      return kind == AuthErrorKind.signInFailed
          ? AuthErrorKind.accountCreationFailed
          : kind;
    } catch (_) {
      return AuthErrorKind.accountCreationFailed;
    } finally {
      _setBusy(false);
    }
  }

  @override
  Future<AuthErrorKind?> checkEmailVerified() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return AuthErrorKind.notSignedIn;
      }

      await user.reload();
      final refreshed = _auth.currentUser;

      if (refreshed != null && refreshed.emailVerified) {
        _handleAuthState(refreshed);
        return null;
      }

      return AuthErrorKind.emailNotVerified;
    } on FirebaseAuthException catch (e) {
      return authErrorKindFor(e.code);
    } catch (e) {
      return AuthErrorKind.verificationCheckFailed;
    }
  }

  Future<AuthErrorKind?> signIn({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty) {
      return AuthErrorKind.emailRequired;
    }
    if (!trimmedEmail.contains('@')) {
      return AuthErrorKind.invalidEmail;
    }
    if (password.isEmpty) {
      return AuthErrorKind.passwordRequired;
    }

    _setBusy(true);
    try {
      await _auth.signInWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );

      return null;
    } on FirebaseAuthException catch (e) {
      return authErrorKindFor(e.code);
    } finally {
      _setBusy(false);
    }
  }

  Future<void> signOut() async {
    _isSigningOut = true;
    notifyListeners();
    _syncReady = false;
    _initializingUser = null;
    _requiresEmailVerification = false;
    _isBootstrapping = false;
    await _syncService?.stop();
    UserStorage.setCurrentUser(null);
    await _auth.signOut();
    notifyListeners();
  }

  // re-authentication comes first so a wrong password leaves sync and local data untouched
  Future<DeleteAccountFailure?> deleteAccount({
    required String password,
    Future<void> Function()? beforeDelete,
  }) async {
    final user = _currentUser;
    if (user == null) return DeleteAccountFailure.failed;

    _setBusy(true);
    try {
      final failure = await reauthenticateForDeletion(user, password);
      if (failure != null) return failure;

      await beforeDelete?.call();
      _syncReady = false;
      _initializingUser = null;
      await _syncService?.stop();

      if (!await requestServerDeletion(_functionsOverride)) {
        _startPreparation(user);
        return DeleteAccountFailure.failed;
      }

      _pendingAccountDeletedMessage = true;
      await _clearLocalUserData(user.uid, erase: true);
      _currentUser = null;
      _profileData = null;
      _profileReady = false;
      _requiresEmailVerification = false;
      await _auth.signOut();
      notifyListeners();
      return null;
    } finally {
      _setBusy(false);
    }
  }

  // offline the user doc reaches the server only after sync, the gate goes on now
  void applyLocalProfile(String name) {
    _localProfile = completedProfile(name);
    updateDisplayName(name);
    notifyListeners();
  }

  // the auth profile follows when the network allows, the user doc syncs from hive
  void updateDisplayName(String name) {
    final user = _currentUser;
    if (user == null || user.displayName == name) return;
    unawaited(
      user
          .updateDisplayName(name)
          .catchError(
            (Object error, StackTrace stack) =>
                _crash.recordError(error, stack),
            test: (e) => e is FirebaseAuthException,
          ),
    );
  }

  void _listenToProfile(User? user) {
    _profileSub?.cancel();
    _profileData = null;
    _localProfile = null;
    _profileReady = false;
    if (user == null) return;
    _profileSub = _firestore
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .listen(
          (snapshot) {
            _profileData = snapshot.data();
            if (_profileData?['profileComplete'] == true) _localProfile = null;
            _profileReady = true;
            notifyListeners();
          },
          onError: (error, stack) {
            if (kDebugMode) {
              print('Profile listener error: $error');
            }
            _profileData = null;
            _profileReady = true;
            notifyListeners();
          },
        );
  }

  void _listenForPendingNudges(String uid) {
    _nudgesSub?.cancel();
    _nudgesSub = listenForPendingNudges(_firestore, uid, _crash);
  }

  @override
  void dispose() {
    _subscription.cancel();
    _syncService?.removeListener(_retryWhenOnline);
    _profileSub?.cancel();
    _fcmTokenSub?.cancel();
    _fcmMessageSub?.cancel();
    super.dispose();
  }
}
