import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:numer_app/core/data/entities.dart';
import 'package:numer_app/core/data/local_database.dart';
import 'package:numer_app/core/data/study_sync.dart';

// set when the user picks an avatar index, cleared once that push is acknowledged
const avatarReplacesImageMetaKey = 'avatar_replaces_image_v1';
// set by a new terms acceptance, cleared once that push is acknowledged
const termsStampPendingMetaKey = 'terms_stamp_pending_v1';

// one-off parts of the next user push
typedef UserPushFlags = ({bool replacesImage, bool stampsTerms});

const UserPushFlags noUserPushFlags = (
  replacesImage: false,
  stampsTerms: false,
);

UserPushFlags userPushFlags(LocalDatabase db) => (
  replacesImage: db.getMeta(avatarReplacesImageMetaKey) == true,
  stampsTerms: db.getMeta(termsStampPendingMetaKey) == true,
);

Future<void> clearUserPushFlags(LocalDatabase db, UserPushFlags sent) async {
  if (sent.replacesImage) await db.clearMetaKey(avatarReplacesImageMetaKey);
  if (sent.stampsTerms) await db.clearMetaKey(termsStampPendingMetaKey);
}

Map<String, dynamic> userToRemote(
  LocalUserDoc doc, {
  UserPushFlags flags = noUserPushFlags,
}) {
  final avatarBase64 = (doc.avatarImage != null && doc.avatarImage!.isNotEmpty)
      ? base64Encode(doc.avatarImage!)
      : null;
  final hasCustomAvatar = avatarBase64 != null;
  final avatarIndex = hasCustomAvatar ? null : doc.avatarIndex;
  final payload = <String, dynamic>{
    'uid': doc.uid,
    'displayName': doc.profileName,
    'profileName': doc.profileName,
    'profileGoal': doc.profileGoal,
    'major': doc.major,
    'profileContact': doc.profileContact,
    'avatarIndex': avatarIndex,
    'profileAvatarIndex': avatarIndex,
    'avatarImageBase64': hasCustomAvatar ? avatarBase64 : null,
    'profileAvatarImageBase64': hasCustomAvatar ? avatarBase64 : null,
    'pendingCoursePrompt': doc.pendingCoursePrompt,
    'avatarColorValue': doc.avatarColorValue,
    'profileAvatarColorValue': doc.avatarColorValue,
    'profileComplete': doc.profileComplete,
    'onboardingCompleted': doc.onboardingCompleted,
    'bootstrapVersion': doc.bootstrapVersion,
    'allowNudges': doc.allowNudges,
    'termsVersion': doc.termsVersion,
    'termsAcceptedAt': _timestampOrNull(doc.termsAcceptedAtMs),
    // the device clock is not proof, the server records when the acceptance arrived
    'termsAcceptedServerAt': flags.stampsTerms
        ? FieldValue.serverTimestamp()
        : null,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  // dont overwrite remote fields with nulls when the local cache is empty
  payload.removeWhere((_, value) => value == null);
  // a newly chosen avatar replaces an image left by an older version
  if (flags.replacesImage && !hasCustomAvatar && avatarIndex != null) {
    payload['avatarImageBase64'] = FieldValue.delete();
    payload['profileAvatarImageBase64'] = FieldValue.delete();
  }
  return payload;
}

Timestamp? _timestampOrNull(int? ms) =>
    ms == null ? null : Timestamp.fromMillisecondsSinceEpoch(ms);

// an acceptance is never taken back by an older or missing remote value
void _applyRemoteTerms(LocalUserDoc local, Map<String, dynamic> data) {
  final version = (data['termsVersion'] as num?)?.toInt();
  if (version == null || version < (local.termsVersion ?? 0)) return;
  local.termsVersion = version;
  final acceptedAt = timestampToMs(data['termsAcceptedAt']);
  if (acceptedAt > 0) local.termsAcceptedAtMs = acceptedAt;
}

Uint8List? decodeAvatar(String? base64Str) {
  if (base64Str == null || base64Str.isEmpty) return null;
  try {
    return Uint8List.fromList(base64Decode(base64Str));
  } on FormatException {
    return null;
  }
}

String? normalizeThemeMode(String? value) {
  switch (value) {
    case 'light':
    case 'dark':
    case 'system':
      return value;
    default:
      return null;
  }
}

String? normalizeWeekStart(String? value) {
  if (value == 'sunday') return 'sunday';
  if (value == 'monday') return 'monday';
  return null;
}

String? normalizeProgressView(String? value) {
  if (value == 'week' || value == 'day' || value == 'off') return value;
  return null;
}

String? normalizeHomeSummaryRange(String? value) {
  const allowed = {'today', 'week', 'month', 'year', 'allTime', 'off'};
  if (value != null && allowed.contains(value)) {
    return value;
  }
  return null;
}

// remote settings fill the local meta once, or always during a first bootstrap
Future<void> seedUserMeta(
  LocalDatabase db,
  Map<String, dynamic> data, {
  required bool overwrite,
}) async {
  final values = <String, Object?>{
    'theme_mode_v2': normalizeThemeMode(data['themeMode'] as String?),
    'week_start_v2': normalizeWeekStart(data['weekStart'] as String?),
    'progress_view_v2': normalizeProgressView(data['progressView'] as String?),
    'home_summary_range_v2': normalizeHomeSummaryRange(
      data['homeSummaryRange'] as String?,
    ),
    'quick_notes_enabled_v2': data['quickNotesEnabled'] as bool?,
    'allow_nudges_v2': data['allowNudges'] as bool?,
    'eisenhower_matrix_enabled_v2': data['eisenhowerMatrixEnabled'] as bool?,
  };
  for (final MapEntry(:key, :value) in values.entries) {
    if (value == null) continue;
    if (!overwrite && db.getMeta(key) != null) continue;
    await db.putMeta(key, value);
  }
}

void applyRemoteUserFields(
  LocalUserDoc local,
  Map<String, dynamic> data, {
  required int updatedAtMs,
}) {
  _applyRemoteTerms(local, data);
  final remoteAvatarIndex =
      (data['avatarIndex'] as num?)?.toInt() ??
      (data['profileAvatarIndex'] as num?)?.toInt();
  final remoteAvatarBase64 =
      data['avatarImageBase64'] as String? ??
      data['profileAvatarImageBase64'] as String?;
  local
    ..profileName = data['profileName'] as String?
    ..profileGoal = data['profileGoal'] as String?
    ..major = data['major'] as String?
    ..profileContact = data['profileContact'] as String?
    ..avatarIndex = remoteAvatarIndex
    ..avatarImage = decodeAvatar(remoteAvatarBase64)
    ..themeMode = data['themeMode'] as String?
    ..weekStart = (data['weekStart'] as String?) ?? local.weekStart
    ..progressView = (data['progressView'] as String?) ?? local.progressView
    ..homeSummaryRange =
        (data['homeSummaryRange'] as String?) ?? local.homeSummaryRange
    ..pendingCoursePrompt =
        (data['pendingCoursePrompt'] as bool?) ?? local.pendingCoursePrompt
    ..avatarColorValue =
        (data['avatarColorValue'] as num?)?.toInt() ??
        (data['profileAvatarColorValue'] as num?)?.toInt()
    ..profileComplete =
        (data['profileComplete'] as bool?) ?? local.profileComplete
    ..onboardingCompleted =
        data['onboardingCompleted'] == true ||
        data['profileComplete'] == true ||
        local.onboardingCompleted
    ..allowNudges = (data['allowNudges'] as bool?) ?? local.allowNudges
    ..quickNotesEnabled =
        (data['quickNotesEnabled'] as bool?) ?? local.quickNotesEnabled
    ..eisenhowerMatrixEnabled =
        (data['eisenhowerMatrixEnabled'] as bool?) ??
        local.eisenhowerMatrixEnabled
    ..dirty = false
    ..updatedAtMs = updatedAtMs;
}
