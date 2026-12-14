import 'dart:math';

import 'package:numer_app/core/data/storage/terms_storage.dart';

// raise only when docs/TERMS.md changes enough that everyone must accept again
const currentTermsVersion = 1;

// either copy counts, the server one covers an acceptance made on another device
bool hasAcceptedTerms(String uid, Map<String, dynamic>? profile) {
  final remote = (profile?['termsVersion'] as num?)?.toInt() ?? 0;
  return max(remote, localTermsVersion(uid)) >= currentTermsVersion;
}

Future<void> acceptCurrentTerms(String uid) =>
    saveTermsAcceptance(uid, currentTermsVersion);
