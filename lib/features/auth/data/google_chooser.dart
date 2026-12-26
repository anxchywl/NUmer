import 'dart:convert';

import 'package:google_sign_in/google_sign_in.dart';

const universityDomain = 'nu.edu.kz';

bool isUniversityEmail(String email) =>
    email.trim().toLowerCase().endsWith('@$universityDomain');

typedef GoogleAccount = ({String email, String idToken});

abstract class GoogleChooser {
  // null when the person closed google's page
  Future<GoogleAccount?> choose();
}

// the client ids come from the native firebase config of the environment
class PluginGoogleChooser implements GoogleChooser {
  Future<void>? _ready;

  Future<void> _start(GoogleSignIn google) async {
    try {
      await google.initialize(hostedDomain: universityDomain);
    } on Object {
      _ready = null;
      rethrow;
    }
  }

  @override
  Future<GoogleAccount?> choose() async {
    final google = GoogleSignIn.instance;
    try {
      await (_ready ??= _start(google));
      final account = await google.authenticate();
      final idToken = account.authentication.idToken;
      // firebase keeps the session, the next sign-in asks for the account again
      await google.signOut();
      if (idToken == null) {
        throw const GoogleSignInException(
          code: GoogleSignInExceptionCode.unknownError,
        );
      }
      return (email: account.email, idToken: idToken);
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }
}

// the auth emulator takes an unsigned token, the real server refuses it
class EmulatorGoogleChooser implements GoogleChooser {
  const EmulatorGoogleChooser(this.email);

  final String email;

  @override
  Future<GoogleAccount?> choose() async => (
    email: email,
    idToken: jsonEncode({'sub': email, 'email': email, 'email_verified': true}),
  );
}
