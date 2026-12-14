import 'package:firebase_auth/firebase_auth.dart';

import 'package:numer_app/core/data/storage/user_storage.dart';

// the account signs out whatever the cleanup throws, the error still reaches the caller
Future<void> signOutAfter(
  FirebaseAuth auth,
  List<Future<void>> cleanUp, {
  required void Function() onFailure,
}) async {
  try {
    await Future.wait(cleanUp);
  } finally {
    var signedOut = false;
    try {
      UserStorage.setCurrentUser(null);
      await auth.signOut();
      signedOut = true;
    } finally {
      if (!signedOut) onFailure();
    }
  }
}
