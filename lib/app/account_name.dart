import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// the sign-in account and the old display name field follow the name of the profile
Future<void> alignAccountName(String name, String? remoteDisplayName) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;
  if (user.displayName != name) {
    try {
      await user.updateDisplayName(name);
    } on FirebaseException {
      // tried again with the next copy of the profile
    }
  }
  if (remoteDisplayName?.trim() == name) return;
  try {
    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'displayName': name,
      'profileName': name,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  } on FirebaseException {
    // tried again with the next copy of the profile
  }
}
