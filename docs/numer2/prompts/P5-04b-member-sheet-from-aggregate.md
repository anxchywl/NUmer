# P5-04b: Member sheet reads the aggregate, not a peer's sessions

**Recommended model:** opus   **Effort:** high
**Risk:** high   **Est.:** 5 h
**Repo / working dir:** NUmer (`anxchywl/NUmer`) @ `main`   **Depends on:** P5-04a (deployed to production)

## Goal
The group member sheet shows a peer's per-course study time from the server aggregate, and
the app stops downloading and storing peers' raw sessions and courses. Afterwards no current
client needs those reads, so P5-04c can close them in the rules.

## Read first
- `AGENTS.md` ("Offline-First Contract", "Modifying Data Models", Hive gotchas), `docs/DESIGN.md` sections 5.11, 6 and 12
- `docs/numer2/DECISIONS.md` D-14, D-15, D-43 (Peer stats)
- `lib/features/groups/data/group_service.dart` (1356 lines, baseline): `watchMemberStats`
  (552-620), `_emitCachedStats` (622-648), `_syncPeerCourses` (650-702), `_syncPeerSessions`
  (713-793), `_calculateStatsFromSessions` and `_getStartDate` (795-862), the subject stats
  cache (around 372 and 510), and how the leaderboard reads `groups/<gid>/aggregates`
- `lib/features/groups/widgets/user_subjects_bottom_sheet.dart` (441, baseline)
- `lib/core/data/storage.dart:850-900` (peer session and course storage, baseline 1370) and
  `lib/core/data/local_database.dart` (the peer boxes)
- P5-04a: `functions/src/aggregates/derive.ts` (`courses`, `courseDaily`, `splitPayload`) and
  `docs/INFRASTRUCTURE.md` (the `courseBreakdown` document)
- `firestore/firestore.rules`: `users/{userId}/aggregates/{document=**}` (owner or a shared
  group) and `groups/{groupId}/aggregates/{memberId}` (readable by anyone when the group is public)

## Context
- Line numbers are from `main` at `9eded3e`.
- Today the sheet syncs `users/<peer>/sessions` and `users/<peer>/courses` into local Hive
  peer boxes and sums seconds per visible course for today, this week (Monday start) and this
  month (`_getStartDate`, 847-862), skipping courses that are missing or hidden.
- After this task the sheet reads `users/<peerUid>/aggregates/courseBreakdown`, which holds
  `timezoneOffsetMinutes`, `courses` and `courseDaily` (P5-04a). Only the owner and users who
  share a group with them may read it. The per-course fields are deliberately not in
  `groups/<groupId>/aggregates/<peerUid>`: that document is readable by anyone, signed in or
  not, when the group is public, so it must never carry course names. The sheet computes per
  course: sum `courseDaily[].seconds` where `date >= start key` of the period, the start key
  computed from the document's `timezoneOffsetMinutes` and the current time exactly as
  `localDays` in `derive.ts` does (port it to Dart in
  `lib/features/groups/data/aggregate_periods.dart`). It filters by date itself and does not
  assume the list starts at the window. Names and colours come from `courses`; an entry whose
  course is missing from `courses` is skipped. Total is the sum of the per-course values.
- Days are the peer's local days and are bucketed by session start (D-43); the sheet used the
  viewer's local day of the session end. This is the intended change; numbers agree for
  sessions that do not cross midnight when both are in one timezone (P5-04a's equivalence).
- A missing `courseBreakdown` document, or one without `courses` or `courseDaily`, counts as
  empty: the sheet then shows the totals of `groups/<groupId>/aggregates/<peerUid>` (the
  document the leaderboard already reads) with no per-course rows and one `meta` line
  `memberStatsUpdating`. It never falls back to reading sessions.
- Offline: the sheet shows the last aggregate Firestore's cache has, as the leaderboard does.
- Removing the peer sync: delete `_syncPeerSessions`, `_syncPeerCourses`,
  `_calculateStatsFromSessions` and their callers; the Storage peer methods and the peer Hive
  boxes go too, and when `LocalDatabase` opens a user's boxes it deletes that user's
  `<uid>_peer_sessions` and `<uid>_peer_courses` boxes from disk instead of opening them
  (`local_database.dart:30-31, 59-60, 74-75`; they hold other users' notes). The Hive typeIds of `LocalSession` and `LocalCourse` are unchanged (the boxes
  hold existing types).
- Every baseline file you edit shrinks; lower its entry.
- Strings:

  | Key | EN | RU | KK |
  |---|---|---|---|
  | `memberStatsUpdating` | Course details appear after this member's next session. | Подробности по курсам появятся после следующей сессии участника. | Курстар бойынша мәліметтер мүшенің келесі сессиясынан кейін шығады. |

## Steps
1. `lib/features/groups/data/aggregate_periods.dart`: the port of `localDays` (today, Monday
   and month start keys) and `MemberSubjectStats memberStatsFromAggregate(Map<String, dynamic>
   data, StatisticsPeriod period, DateTime now)`.
2. `GroupService.watchMemberStats`: stream `users/<peerUid>/aggregates/courseBreakdown`
   (snapshots, cache first) and map it with step 1, using the group aggregate's totals only
   for the empty case; keep its signature so the sheet's call does not change, or change
   both in this commit. Remove the subject stats cache if nothing else uses it.
3. Remove the peer sync and storage per Context; replace the opening of the two peer boxes
   with `Hive.deleteBoxFromDisk` for the same names (`local_database.dart` is near the limit,
   so this must shrink it).
4. Sheet: when the breakdown is empty per Context, show totals and `memberStatsUpdating`.
5. Strings: add the key; `flutter gen-l10n`.
6. Tests:
   - `test/features/groups/aggregate_periods_test.dart`: start keys for offsets -300, 0 and
     +300 around midnight, on a Monday and on the first of a month, equal to the TypeScript
     `localDays` values (hard-code a few from `functions/test/unit/derive.test.ts`).
   - `test/features/groups/member_stats_from_aggregate_test.dart`: per-course sums for the
     three periods; a course missing from `courses` is skipped; entries before the period are
     ignored; a missing document, or no `courses` or `courseDaily` field, gives totals only.
   - `test/features/groups/member_stats_equivalence_test.dart`: the same seeded history as
     P5-04a's equivalence test turned into an aggregate document (copy its expected numbers as
     a fixture) gives the same per-course seconds.
   - a test that `GroupService` issues no read under `users/<peer>/sessions` or
     `users/<peer>/courses` (fake Firestore wrapper or by checking no such code path remains:
     `grep -rn "collection('sessions')" lib/features/groups` returns nothing).
7. Run `./scripts/verify.sh`.
8. Screenshots of the member sheet for each period, with per-course rows and in the
   "updating" state: light and dark, EN and RU.

## Non-goals
- No rules change (P5-04c). No change to the leaderboard or to the user's own statistics.
- No new period.

## Constraints
- Offline-first contract: UI never writes Firestore.
- Never renumber Hive typeIds or reorder fields; deleting a box is allowed, changing an adapter is not.
- Every user-facing string goes in `lib/l10n/app_en.arb`, `app_ru.arb` and `app_kk.arb`, following the copy rules in `docs/DESIGN.md` section 8. Run `flutter gen-l10n`.
- Import a feature only through its barrel. Direction is `features -> core -> shared`.
- Tests use `flutter_test` and hand-written fakes. No mocking package.
- UI: only the tokens and components of `docs/DESIGN.md`.
- Code conventions from `AGENTS.md`. Comments only for a non-obvious *why*: lowercase, no trailing punctuation, one line. No docstrings, no debug prints, no commented-out code, no emoji.
- Size (`AGENTS.md` "Size", D-33): every file you create or edit under `lib/` stays under 400 lines, every function under about 60. A file listed in `scripts/file_size_baseline.txt` may only shrink. Never add a new path to the baseline.
- Catch only the specific failure you handle.
- Do not deploy, do not push, do not connect to any server or production project.
- If this change makes `AGENTS.md`, `README.md` or `docs/*` wrong, fix them in the same commit (`docs/PRODUCT.md` "who can see what", `docs/INFRASTRUCTURE.md` data flow).

## Acceptance criteria
- [ ] `./scripts/verify.sh` exits 0.
- [ ] The tests of step 6 exist and pass.
- [ ] No code under `lib/` reads another user's `sessions` or `courses` (`grep` output in the report).
- [ ] Baseline entries lowered for every edited baseline file.
- [ ] Screenshots of step 8 are attached, and the report answers each review item of `DESIGN.md` section 11 with yes or no.
- [ ] No new comment breaks the comment rule (check the diff).

## User actions
- Release this version. P5-04c waits for the adoption check on it (`USER_ACTIONS.md` G-4).

## Deliverable
Branch `numer2/p5-04b-member-sheet-from-aggregate`, one commit, message `feat: show peer course stats from aggregates` (subject line only). Do not push.
Report: files changed, test output, the grep output, baseline entries before and after, screenshots, the section 11 answers.

## Stop and ask if
- P5-04a is not merged, or its fields or the `courseBreakdown` path differ from Context.
- Something other than the member sheet reads the peer boxes.
