import 'package:numer_app/core/data/entities/entities.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/sync/user_sync.dart';

String? _textOf(LocalUserDoc doc, String key) => switch (key) {
  'profileName' => doc.profileName,
  'major' => doc.major,
  'profileContact' => doc.profileContact,
  _ => doc.profileGoal,
};

void _put(LocalUserDoc doc, String key, String value) {
  switch (key) {
    case 'profileName':
      doc.profileName = value;
    case 'major':
      doc.major = value;
    case 'profileContact':
      doc.profileContact = value;
    default:
      doc.profileGoal = value;
  }
}

String? _fingerprintOf(String key, String? value) =>
    userFingerprints({key: value})[key];

// changed or cleared here and not acknowledged by the server yet
bool _isUnsent(LocalUserDoc doc, String key, Map<String, String>? base) {
  if (!doc.dirty) return false;
  final own = _textOf(doc, key);
  return base == null ? own != null : base[key] != _fingerprintOf(key, own);
}

// takes the texts of a server copy, except those that still wait to be sent
Future<bool> takeRemoteProfileTexts(
  LocalDatabase db,
  Map<String, dynamic> remote,
) async {
  final doc = db.ensureUserDoc();
  final base = readUserBase(db);
  final taken = <String, String>{};
  for (final key in const [
    'profileName',
    'major',
    'profileContact',
    'profileGoal',
  ]) {
    final value = (remote[key] as String?)?.trim() ?? '';
    if (value.isEmpty || value == _textOf(doc, key)?.trim()) continue;
    if (_isUnsent(doc, key, base)) continue;
    _put(doc, key, value);
    taken[key] = _fingerprintOf(key, value)!;
  }
  if (taken.isEmpty) return false;
  await db.putUser(doc);
  // otherwise what came from the server would count as an edit made here
  if (base != null) await saveUserBase(db, {...base, ...taken});
  return true;
}
