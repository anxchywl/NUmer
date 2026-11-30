# P5-04a: Per-course daily breakdown in the study aggregate

**Recommended model:** opus   **Effort:** high
**Risk:** high   **Est.:** 5 h
**Repo / working dir:** NUmer (`anxchywl/NUmer`) @ `main`, `functions/`   **Depends on:** P0-08

## Goal
The server-written aggregate that group peers already read gains what the member sheet
needs: seconds per course per day for the last 35 days and each course's name and colour,
with hidden and deleted courses left out. This lets P5-04b stop reading a peer's raw
sessions and courses, which today expose session notes and the names of hidden courses.

## Read first
- `AGENTS.md` ("Backend", "Firestore Security Rules Compliance"), `docs/INFRASTRUCTURE.md`
  "Cloud Functions" (the aggregate flag and shadow comparison)
- `docs/numer2/DECISIONS.md` D-13, D-14 (last paragraph), D-43 (Peer stats)
- `functions/src/aggregates/derive.ts` (148 lines), `ledger.ts` (82), `incremental.ts` (188),
  `update_user_aggregates.ts` (103), `handlers.ts` (77), `triggers.ts` (21)
- `functions/test/unit/derive.test.ts`, `functions/test/unit/ledger.test.ts`,
  `functions/test/emulator/incremental.test.ts`
- `lib/features/groups/data/group_service.dart:795-862` (`_calculateStatsFromSessions` and
  `_getStartDate`: what the sheet computes today)

## Context
- Line numbers are from `main` at `9eded3e`.
- Today's payload (`AggregatePayload`, `derive.ts:25-34`) has totals, `dailyBreakdown` (35
  days, all visible courses together) and `lastStudyDate`; it is written with `merge: true`
  to every `groups/<gid>/aggregates/<uid>` of the user's groups (`aggregateRefs`). The ledger
  already keeps the course of each contribution (`LedgerValue.c`) and its local day (`d`, the
  session's `startUtc` in the owner's `timezoneOffsetMinutes`).
- New payload fields (D-43):

  ```ts
  courses: { id: string; name: string; colorValue: number }[];         // visible courses that have seconds in the window, sorted by id
  courseDaily: { date: string; courseId: string; seconds: number }[];  // one entry per course and day with seconds > 0, sorted by date then courseId
  ```

  A course is visible when it exists, is not `deleted` and is not `hiddenFromLeaderboard`.
  Contributions of a course that is hidden, deleted or missing are left out of both fields.
  The existing fields keep their exact values (totals still count missing courses as today).
- The incremental path does not read courses on a session event. Its state (`AggState`,
  `incremental.ts:21-28`) gains `labels: Record<courseId, { n: string; k: number }>` for
  visible courses, and `STATE_VERSION` goes from 1 to 2, so every user's next event rebuilds
  once (`prepareRebuild` reads all courses, `update_user_aggregates.ts:34`). `applyCourseEvent`
  today returns early unless `hiddenFromLeaderboard` changed (`incremental.ts:175-180`); it now
  also runs when `name`, `colorValue` or `deleted` changed, and updates `labels` and
  `hidden`. The legacy full path (`updateUserAggregates`) produces the same fields.
- A course name is at most 100 characters in the payload (cut, not rejected).
- Document size: 35 days times the user's courses; at 30 courses that is at most 1,050
  entries, well under the 1 MiB limit. Do not add more days.
- The equivalence the member sheet relies on (tested here, used by P5-04b): for a history
  where every session starts and ends on the same local day and viewer and owner share a
  timezone, summing `courseDaily` from a period's start day equals the per-course seconds of
  `_calculateStatsFromSessions` for today, this week (from Monday) and this month.

## Steps
1. `derive.ts`: extend `DeriveInput` with `labels: ReadonlyMap<string, { name: string;
   colorValue: number }>` (visible courses only) and `AggregatePayload` with the two fields;
   build them in `derivePayload`. Keep `derivePayload` under about 60 lines by moving the new
   part into its own function.
2. `update_user_aggregates.ts` (`loadLegacyInputs`): return `labels` from the courses it
   already reads.
3. `incremental.ts`: state version 2 with `labels`; `prepareRebuild` fills it;
   `applyCourseEvent` per Context; `runEvent` passes `labels` to `derive`. Keep the file under
   400 lines; move helpers to a new `functions/src/aggregates/labels.ts` if needed.
4. Tests:
   - `functions/test/unit/derive.test.ts`: `courses` and `courseDaily` for two visible courses
     over three days; a hidden, a deleted and a missing course appear in neither; the existing
     fields are unchanged for the same input; names over 100 characters are cut.
   - `functions/test/unit/course_breakdown_equivalence.test.ts`: a generated history (seeded,
     at least 200 sessions over 40 days, 4 courses of which one hidden and one deleted, no
     session crossing midnight, timezone offset +300) fed to `derivePayload`, compared with a
     TypeScript port of `_calculateStatsFromSessions` for the three periods at three different
     `now` values; per-course seconds and totals of visible courses are equal.
   - `functions/test/emulator/incremental.test.ts`: a state of version 1 is rebuilt to version
     2 with labels; renaming a course updates `courses` in the published aggregate; changing a
     course's `deleted` removes it; a session event after the rebuild keeps `courseDaily`
     correct; the shadow comparison (legacy and incremental) still agrees on the new fields.
5. Run `cd functions && npm ci && npm test`, then `npm run test:emulator` (needs Java 21; if
   the sandbox has none, say so). Run `./scripts/verify.sh`.
6. `docs/INFRASTRUCTURE.md`: the aggregate document's fields, and that the version bump costs
   one rebuild per active user on the first event after the deploy (about the reads of one
   full recompute each).

## Non-goals
- No client change (P5-04b). No rules change (P5-04c).
- No change to totals, `dailyBreakdown` or the leaderboard.

## Constraints
- The aggregate stays server-written; no client writes it (rules unchanged).
- Never log course names or session notes; logs carry ids and counts only.
- Code conventions from `AGENTS.md`. Comments only for a non-obvious *why*: lowercase, no trailing punctuation, one line. No docstrings, no debug prints, no commented-out code, no emoji.
- Size (`AGENTS.md` "Size", D-33): every file you create or edit under `functions/src` stays under 400 lines, every function under about 60.
- Functions are tested against the emulator; no mocking package.
- Do not deploy, do not push, do not connect to any server or production project.
- If this change makes `AGENTS.md`, `README.md` or `docs/*` wrong, fix them in the same commit.

## Acceptance criteria
- [ ] `npm test` and `npm run test:emulator` pass in `functions/` (or the report says why the emulator could not run).
- [ ] `./scripts/verify.sh` exits 0.
- [ ] The equivalence test exists and passes for all three periods.
- [ ] The report gives the size of the largest aggregate document in the emulator test.
- [ ] No new comment breaks the comment rule (check the diff).

## User actions
- Deploy functions to staging, check one group's aggregate documents carry `courses` and
  `courseDaily`, then deploy to production. P5-04b's release waits for this deploy.

## Deliverable
Branch `numer2/p5-04a-course-breakdown-aggregate`, one commit, message `feat: add a per-course daily breakdown to study aggregates` (subject line only). Do not push.
Report: files changed, test output, the document size, user actions still pending.

## Stop and ask if
- The equivalence fails for a reason other than the timezone or midnight cases of Context.
- Bumping the state version would rebuild on every event instead of once.
