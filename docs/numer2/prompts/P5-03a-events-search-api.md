# P5-03a: Events package: a search function for the host

**Recommended model:** sonnet   **Effort:** medium
**Risk:** low   **Est.:** 2 h
**Repo / working dir:** EventsBot (`anxchywl/EventsBot`) @ `main`, package `flutter_events`   **Depends on:** P4-17; owner's answer to O-9

## Goal
Let NUmer's Campus search ask Events for approved events whose title matches a query,
without mounting the module and without touching the package's global session state.

## Read first
- `AGENTS.md` of this repository (layering, comments, tests, commits)
- `flutter_events/lib/events_host.dart` (the host surface: Telegram link functions)
- `flutter_events/lib/core/host_session.dart` (`EventsHostSession`: `idToken`, `accountId`,
  `onSessionExpired`)
- `flutter_events/lib/core/api_client.dart:150-200` (`fetchApprovedEvents`,
  `_fetchEventPages`, `_uri`) and the request helpers it uses for auth headers and 401
- `flutter_events/lib/models/event_model.dart:1-40`
- NUmer `docs/numer2/DECISIONS.md` D-42 (token contract), D-43 (Campus search)

## Context
- Line numbers are from EventsBot `main` at `d78d3d7` (tag `v1.1.0` is the last package tag).
- `GET /api/flutter/events?search=<q>&limit=<n>&offset=0` returns approved events matching
  `search`; the package reads it through `_fetchEventPages`, which depends on `AuthStore` and
  the base URL set by a mounted `EventsFeature`. The host function must not use either: it
  builds its own request from the arguments.
- `api_client.dart` is 530 lines; new logic goes in a new file (D-42 "Module repos").
- Token contract (D-42): call `session.idToken()` before the request, never store it; on a
  401 call `session.onSessionExpired()` once; on true send once more with a new token; on
  false or a second 401 throw `EventsSessionExpired` (new, exported).
- Result type, exported:
  `@immutable class EventSearchHit { final String publicToken; final String title; final
  DateTime startsAt; }`, `startsAt` read from `eventDate` and `eventTime` the way the package
  already does for reminders (`eventReminderOf` in `core/event_reminders.dart`).

## Steps
1. `flutter_events/lib/core/host_search.dart`: `Future<List<EventSearchHit>>
   searchEvents({required EventsHostSession session, required Uri baseUrl, required String
   query, int limit = 5, http.Client? client})`. Trimmed query shorter than 2 characters
   returns `[]` without a request; longer than 100 is cut to 100. Uses `baseUrl.resolve`,
   `limit` and `offset=0`, the token contract of Context, a 10 s timeout, and throws the
   package's existing exception types for other failures.
2. Export `searchEvents`, `EventSearchHit` and `EventsSessionExpired` from
   `flutter_events/lib/events_host.dart`.
3. Tests in `flutter_events/test/core/host_search_test.dart` with a hand-written
   `http.Client` fake: a short query sends nothing; the request carries `search`, `limit`,
   the bearer token and no `AuthStore` state (`AuthStore.host` stays null); a 401 then 200
   after `onSessionExpired` true returns hits and asks for a token twice; a 401 with
   `onSessionExpired` false throws `EventsSessionExpired`; a second 401 throws; the hits map
   title, token and start.
4. Run the Flutter checks of `.github/workflows/ci.yml` for the package (`flutter pub get`,
   `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze --no-pub`,
   `flutter test --no-pub`) in `flutter_events`.

## Non-goals
- No backend change. No UI in the package. No change to `fetchApprovedEvents`.

## Constraints
- Code conventions of this repository's `AGENTS.md` and NUmer's `DECISIONS.md` section F. Comments only for a non-obvious *why*: lowercase, no trailing punctuation, one line. No docstrings, no debug prints, no commented-out code, no emoji.
- A file you create stays under 400 lines (D-42 "Module repos").
- Tests use `flutter_test` and hand-written fakes. No mocking package.
- No server address in any file; tests use `https://events.test`.
- Do not deploy, do not push, do not tag, do not connect to any server.

## Acceptance criteria
- [ ] The four commands of step 4 pass in `flutter_events`.
- [ ] The tests of step 3 exist and pass.
- [ ] No new comment breaks the comment rule (check the diff).

## User actions
- `USER_ACTIONS.md` F-1: after review, tag EventsBot `v1.2.0` and push the tag.

## Deliverable
Branch `numer2/p5-03a-events-search-api`, one commit, message `feat: add a host search for events` (subject line only). Do not push.
Report: files changed, command output, user actions still pending.

## Stop and ask if
- `/api/flutter/events` does not accept `search` or requires something other than a bearer token.
- The package has no way to read `startsAt` from an event without `AuthStore`.
