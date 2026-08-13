// the same address is in Runner.entitlements, AndroidManifest.xml and firebase.json
const inviteHost = 'numer.web.app';

final _link = RegExp(
  r'(?:^|\s|https?://)numer\.web\.app/g/([A-Za-z0-9]{8})(?![A-Za-z0-9])',
  caseSensitive: false,
);

// the page behind the link opens the app this way where the system did not
final _appLink = RegExp(r'^numer://g/([A-Za-z0-9]{8})/?$');

Uri inviteUri(String token) => Uri.https(inviteHost, '/g/$token');

String inviteText(String token) => '$inviteHost/g/$token';

// null for any other link or text
String? inviteTokenIn(String text) =>
    (_link.firstMatch(text) ?? _appLink.firstMatch(text.trim()))?.group(1);
