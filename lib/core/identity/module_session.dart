import 'package:firebase_auth/firebase_auth.dart';

import 'package:numer_app/core/identity/id_token_provider.dart';

class ModuleSession {
  ModuleSession({
    required IdTokenProvider idToken,
    required String? Function() currentUid,
    required Future<void> Function() signOut,
  }) : _idToken = idToken,
       _currentUid = currentUid,
       _signOut = signOut;

  final IdTokenProvider _idToken;
  final String? Function() _currentUid;
  final Future<void> Function() _signOut;

  Future<String?>? _inFlight;

  static const _terminalCodes = {
    'user-token-expired',
    'user-disabled',
    'user-not-found',
    'invalid-user-token',
  };

  // firebase switches users before a module is torn down, so its tokens are
  // tied to the account it was opened for
  IdTokenProvider idTokenFor(String accountId) {
    return ({bool forceRefresh = false}) async {
      _requireAccount(accountId);
      final token = await _idToken(forceRefresh: forceRefresh);
      _requireAccount(accountId);
      return token;
    };
  }

  String? get currentUid => _currentUid();

  bool isCurrent(String accountId) => currentUid == accountId;

  // true means the account has a fresh token and the request is worth repeating
  Future<bool> renewFor(String accountId) async {
    if (!isCurrent(accountId)) return false;
    // modules that hit a 401 together share one refresh
    final token = await (_inFlight ??= _refresh().whenComplete(
      () => _inFlight = null,
    ));
    return token != null && isCurrent(accountId);
  }

  void _requireAccount(String accountId) {
    if (!isCurrent(accountId)) throw const SignedOutException();
  }

  Future<String?> _refresh() async {
    try {
      return await _idToken(forceRefresh: true);
    } on FirebaseAuthException catch (e) {
      // a network or rate limit failure is passing, the account itself is fine
      if (_terminalCodes.contains(e.code)) await _signOut();
      return null;
    } on SignedOutException {
      await _signOut();
      return null;
    }
  }
}
