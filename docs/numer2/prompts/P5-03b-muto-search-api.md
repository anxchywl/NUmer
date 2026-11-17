# P5-03b: Muto package: a search function and an initial listing

**Recommended model:** sonnet   **Effort:** medium
**Risk:** low   **Est.:** 3 h
**Repo / working dir:** Muto (`anxchywl/Muto`) @ `main`, package `muto_feature`   **Depends on:** P4-20; owner's answer to O-9

## Goal
Let NUmer's Campus search ask the marketplace for listings whose title matches a query, and
open the module directly on one listing when the user taps a result.

## Read first
- `AGENTS.md` of this repository (packages, layers, tests, commits)
- `muto_feature/lib/muto_feature.dart` (the whole public surface)
- `muto_feature/lib/src/domain/host_session.dart`
- `muto_feature/lib/src/data/remote/remote_dependencies.dart` and the `RemoteApiClient` it
  builds (auth headers, the 401 path), `RemoteListingRepository.browse`
- `muto_feature/lib/src/domain/repositories/listing_repository.dart:100-136`
- `muto_feature/lib/src/presentation/muto_feature_widget.dart:17-130` and
  `muto_feature/lib/src/presentation/shell/muto_shell.dart` (how a listing detail is pushed)
- `backend/app/api/listings.py:50-68` and `backend/app/api/schemas.py:237-257`
  (`GET /api/v1/listings?q=&limit=`)
- NUmer `docs/numer2/DECISIONS.md` D-42 (token contract, host hooks, blocked sellers), D-43

## Context
- Line numbers are from Muto `main` at `fc6e350` (tag `v0.2.0`).
- The host function builds its own `RemoteApiClient` for the given base URI and session; it
  creates no `MutoScope` and keeps nothing after it returns.
- Results must match what browse shows the same user: listings hidden by moderation and
  listings of sellers the user blocked are not returned. Check whether
  `GET /api/v1/listings` already excludes them for the caller; if only the client filters
  blocked sellers, the host function applies the same filter with the same repository.
- Token contract (D-42): `idToken()` before each request, never stored; one
  `onSessionExpired()` on a 401; on true one retry, on false or a second 401 throw
  `MutoSessionExpired` (new, exported).
- Result type, exported: `@immutable class MutoListingHit { final String id; final String
  title; final String? priceLabel; }`, `priceLabel` formatted as the listing card formats it.
- `MutoFeature` gains `String? initialListingId`: once the session is ready it pushes that
  listing's detail on the feature's own navigator above browse, once per widget (a rebuild or
  an account switch does not push it again), as `EventsFeature.initialEventToken` does in
  EventsBot.

## Steps
1. `muto_feature/lib/src/application/host_search.dart`: `Future<List<MutoListingHit>>
   searchMutoListings({required MutoHostSession session, required Uri baseUri, required
   String query, int limit = 5, http.Client? client})`. A trimmed query shorter than 2
   characters returns `[]` without a request; longer than 80 is cut to 80.
2. `MutoFeature.initialListingId` per Context; a listing that fails to load shows the detail
   screen's existing error state.
3. Export `searchMutoListings`, `MutoListingHit` and `MutoSessionExpired` from
   `muto_feature.dart`.
4. Tests in `muto_feature/test/` mirroring the source paths, with hand-written fakes: short
   query sends nothing; the request carries `q`, `limit` and the bearer token; 401 then
   success after a true refresh; 401 with false throws; blocked sellers excluded (if the
   client filters); `initialListingId` pushes the detail once and not again after a rebuild.
5. Run `./scripts/verify.sh` in this repository.

## Non-goals
- No backend change. No change to the browse screen or search controller.

## Constraints
- Code conventions of this repository's `AGENTS.md` and NUmer's `DECISIONS.md` section F. Comments only for a non-obvious *why*: lowercase, no trailing punctuation, one line. No docstrings in new code, no debug prints, no commented-out code, no emoji.
- A file you create stays under 400 lines; new logic for a file already over 400 lines goes into a new file (D-42 "Module repos").
- Tests use `flutter_test` and hand-written fakes. No mocking package. Keep the coverage floor.
- No server address in any file; tests use `https://muto.test`.
- Do not deploy, do not push, do not tag, do not connect to any server.

## Acceptance criteria
- [ ] `./scripts/verify.sh` exits 0.
- [ ] The tests of step 4 exist and pass.
- [ ] No new comment breaks the comment rule (check the diff).

## User actions
- `USER_ACTIONS.md` F-1: after review, tag Muto `v0.3.0` and push the tag.

## Deliverable
Branch `numer2/p5-03b-muto-search-api`, one commit, message `feat: add a host search and an initial listing` (subject line only). Do not push.
Report: files changed, verify output, whether the backend or the client hides blocked sellers, user actions still pending.

## Stop and ask if
- The backend returns moderation-hidden listings to a non-operator.
- A listing detail cannot be pushed without the shell's tab state.
