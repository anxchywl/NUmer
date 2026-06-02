# P5-03c: Campus search across module content

**Recommended model:** sonnet   **Effort:** medium
**Risk:** low   **Est.:** 4 h
**Repo / working dir:** NUmer (`anxchywl/NUmer`) @ `main`   **Depends on:** P5-03a, P5-03b, P4-14; owner's answer to O-9

## Goal
A search field on the Campus root that finds modules by name and, for modules that can
search their content, events and listings by title, each module answering in its own
section of the results. There is no global index: each query goes to the module's own
backend only while the user types.

## Read first
- `AGENTS.md` ("Adding a module"), `docs/DESIGN.md` sections 4.4, 5.1 to 5.3, 5.5, 6, 8, 10 and 12
- `docs/numer2/DECISIONS.md` D-42 (token contract, base URLs), D-43 (Campus search)
- `lib/features/campus/campus_screen.dart` (117 lines, the hidden name search at lines
  9, 33-35, 63-100)
- `lib/core/modules/module_descriptor.dart`, `lib/app/modules/module_registry.dart`,
  `lib/app/shell/shell_tabs.dart:91-101`
- `lib/features/events/events_module_body.dart:28-45` and
  `lib/features/muto/muto_module_body.dart:20-40` (how each builds its host session and base URL)
- `lib/features/events/events_feed_link.dart`, `lib/features/muto/muto_module.dart`
- `test/features/campus/` and the four `*_lazy_start_test.dart`
- In EventsBot at `v1.2.0`: `searchEvents` (P5-03a); in Muto at `v0.3.0`:
  `searchMutoListings`, `MutoFeature.initialListingId` (P5-03b)

## Context
- Line numbers are from `main` at `9eded3e`.
- `DESIGN.md` 4.4 today says the search field appears only above eight rows. O-9 (owner)
  decides this task; the answer this prompt assumes: the field shows whenever at least one
  visible campus module can search, and `DESIGN.md` 4.4 is changed to say so in this commit.
  With no searchable module the field keeps today's rule.
- Contract in `core` (no feature types):

  ```dart
  @immutable
  class ModuleSearchHit {
    const ModuleSearchHit({required this.title, this.subtitle, required this.open});
    final String title;
    final String? subtitle;
    final void Function(BuildContext context) open;
  }
  typedef ModuleSearch = Future<List<ModuleSearchHit>> Function(BuildContext context, String query);
  ```

  `ModuleDescriptor` gains `final ModuleSearch? search;` (default null). A search function
  reads `ModuleSession`, the uid and `AppConfigService.moduleBaseUrl(<id>)` from the context
  when it runs, builds the package's host session exactly as the module body does, and calls
  the package function with `limit: 5`. It creates no controller and keeps nothing.
- Behaviour on the Campus root:
  - Module names match locally as today (title or subtitle, case-insensitive).
  - Content search starts 300 ms after the last keystroke, for a trimmed query of at least 2
    characters, one request per searchable visible module, in parallel; a newer query cancels
    the use of older results (compare a query counter, do not show stale hits).
  - Results: first the matching module rows (one `NumerBlock`), then one `NumerSection` per
    searchable module with hits, titled with the module title, in registry order, each a
    `NumerBlock` of `NumerRow` (title, subtitle, chevron). A module with no hits shows no
    section. A module whose search failed shows one `meta` line in its section,
    `campusSearchFailed`; a session-expired error from a package is treated as a failure.
  - While a module is searching and has no previous hits for this query, its section shows
    `NumerSkeleton` rows after 300 ms (`DESIGN.md` 6).
  - Nothing matches anywhere: `NumerEmptyState(message: l10n.campusNoMatch)` (exists).
  - Clearing the field shows the module list as today.
- Opening a hit: an event pushes the Events module with `initialEventToken` (reuse
  `openEventByToken` from P5-01a if merged, else the push of `events_feed_link.dart:23-29`);
  a listing pushes the Muto module with `initialListingId`, the route named `/module/muto`.
- Startup (`DESIGN.md` 10): nothing runs until the user types; the lazy-start tests stay green.
- Strings:

  | Key | EN | RU | KK |
  |---|---|---|---|
  | `campusSearchFailed` | Could not search here. | Не удалось выполнить поиск. | Мұнда іздеу мүмкін болмады. |

## Steps
1. `pubspec.yaml`: `events_feature` to `ref: v1.2.0`, `muto_feature` to `ref: v0.3.0`;
   `flutter pub get`.
2. `lib/core/modules/module_search.dart` with the types of Context; add `search` to
   `ModuleDescriptor`.
3. `lib/features/events/events_search.dart`: top-level `searchEventsModule` (a `ModuleSearch`)
   mapping `EventSearchHit` to `ModuleSearchHit` (subtitle: the start formatted with
   `DateFormat.MMMd(locale).add_Hm()`); set `search: searchEventsModule` on `eventsModule`.
4. `lib/features/muto/muto_search.dart`: `searchMutoModule`, subtitle `priceLabel`; the Muto
   module builder accepts an initial listing id; set `search: searchMutoModule` on
   `mutoModule`.
5. Campus: move the search UI out of `campus_screen.dart` into
   `lib/features/campus/campus_search_results.dart` (results per Context) and a small
   controller `lib/features/campus/campus_search_controller.dart` (`ChangeNotifier` with the
   debounce, the query counter and per-module state `idle | loading | hits | failed`, with an
   injectable clock for tests). `campus_screen.dart` decides when the field shows.
6. Strings: add the key; `flutter gen-l10n`. Update `DESIGN.md` 4.4 per Context and
   `AGENTS.md` "Adding a module" (optional `search`).
7. Tests:
   - `test/features/campus/campus_search_controller_test.dart` with fake `ModuleSearch`
     functions and a fake clock: a 1-character query calls nothing; typing three characters
     quickly calls each search once after 300 ms; a slower old answer does not replace a newer
     one; one module failing leaves the other's hits.
   - `test/features/campus/campus_search_results_test.dart`: module rows first, then sections
     in registry order; a failed module shows `campusSearchFailed`; nothing anywhere shows
     `campusNoMatch`; a skeleton after 300 ms, none before.
   - `test/features/campus/campus_screen_test.dart`: the field shows with one searchable
     module and not with none (the eight-row rule still applies then); tapping an event hit
     pushes `/module/events`, a listing hit pushes `/module/muto`.
   - The four lazy-start tests pass unchanged.
8. Run `./scripts/verify.sh`. Size: `scripts/measure_size.sh` before and after if the
   sandbox can build a release; otherwise say so.
9. Screenshots with the staging backends (or fakes when staging is unreachable, say which):
   Campus with the field, results with both sections, loading, a failed section, no match;
   light and dark, EN and RU; one at text scale 1.3.

## Non-goals
- No search for Clavis (no content to search) or Gradus (Study tab).
- No search history, suggestions or global index. No change to the packages.

## Constraints
- Offline-first contract: UI never writes Firestore. Search needs a connection; offline, each section shows `campusSearchFailed`.
- Every user-facing string goes in `lib/l10n/app_en.arb`, `app_ru.arb` and `app_kk.arb`, following the copy rules in `docs/DESIGN.md` section 8. Run `flutter gen-l10n`; never hand-edit `lib/l10n/app_localizations*.dart`.
- Import a feature only through its barrel. Direction is `features -> core -> shared`. `campus` imports no other feature except `account` (as today); it sees modules only through descriptors.
- Tokens only through `ModuleSession.idTokenFor(uid)` and `renewFor(uid)` (`AGENTS.md` "Adding a module" step 6).
- Tests use `flutter_test` and hand-written fakes. No mocking package.
- UI: only the tokens and components of `docs/DESIGN.md`. No new colour, radius, text style, icon package or font. Every icon-only control has a tooltip.
- Code conventions from `AGENTS.md`. Comments only for a non-obvious *why*: lowercase, no trailing punctuation, one line. No docstrings, no debug prints, no commented-out code, no emoji.
- Size (`AGENTS.md` "Size", D-33): every file you create or edit under `lib/` stays under 400 lines, every function under about 60. Never add a new path to the baseline.
- Catch only the specific failure you handle. Never catch broadly or swallow an error.
- Do not deploy, do not push, do not connect to any production project.
- If this change makes `AGENTS.md`, `README.md` or `docs/*` wrong, fix them in the same commit (`docs/PRODUCT.md` Campus).

## Acceptance criteria
- [ ] `./scripts/verify.sh` exits 0.
- [ ] The tests of step 7 exist and pass.
- [ ] Screenshots of step 9 are attached, and the report answers each review item of `DESIGN.md` section 11 with yes or no.
- [ ] No new comment breaks the comment rule; no debug prints or commented-out code (check the diff).

## User actions
- O-9 answered before this task starts. EventsBot `v1.2.0` and Muto `v0.3.0` tagged (F-1).

## Deliverable
Branch `numer2/p5-03c-campus-search`, one commit, message `feat: search campus modules and their content` (subject line only). Do not push.
Report: files changed, test output, size numbers or why not, screenshots, the section 11 answers.

## Stop and ask if
- The tags `v1.2.0` (EventsBot) or `v0.3.0` (Muto) do not exist or lack the functions of P5-03a and P5-03b.
- O-9 is answered differently from the assumption in Context.
