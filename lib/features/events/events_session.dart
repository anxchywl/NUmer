import 'package:events_feature/events_host.dart';

import 'package:numer_app/core/identity/module_session.dart';

EventsHostSession eventsSession(ModuleSession session, String uid) =>
    EventsHostSession(
      idToken: session.idTokenFor(uid),
      accountId: uid,
      onSessionExpired: () => session.renewFor(uid),
    );
