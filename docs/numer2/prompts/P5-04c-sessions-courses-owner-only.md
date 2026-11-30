# P5-04c: Sessions and courses readable by their owner only

**Recommended model:** opus   **Effort:** medium
**Risk:** high   **Est.:** 2 h
**Repo / working dir:** NUmer (`anxchywl/NUmer`) @ `main`   **Depends on:** P5-04b; the owner's adoption check (`USER_ACTIONS.md` G-4)

## Goal
Close the last peer read of private study data: `users/<uid>/sessions` and
`users/<uid>/courses` become readable by their owner only, so a group co-member can no
longer read another member's session notes or hidden courses.

## Read first
- `AGENTS.md` ("Firestore Security Rules Compliance"), `docs/INFRASTRUCTURE.md` (rules and their tests)
- `docs/numer2/DECISIONS.md` D-14 (stage 2 and its adoption gate), D-43 (Peer stats)
- `firestore/firestore.rules:226-243` (aggregates, sessions, courses) and the
  `hasSharedGroup` function it uses
- `functions/test/rules/stage1.test.ts` (how the peer reads of sessions and courses are tested
  today), `functions/test/rules/smoke.test.ts`
- `docs/numer2/USER_ACTIONS.md` C-7 (the adoption check precedent)

## Context
- Line numbers are from `main` at `9eded3e`.
- Today: `allow read: if isOwner(userId) || hasSharedGroup(userId);` on both
  `users/{userId}/sessions/{sessionId}` (line 233) and `users/{userId}/courses/{courseId}`
  (line 241). After: `allow read: if isOwner(userId);` on both; writes unchanged.
- Versions before P5-04b read these for the member sheet. After this deploy their sheet shows
  zero per course; the leaderboard and everything else keep working. That is why the deploy
  waits for the owner's adoption check (D-14 pattern), and why this task only changes the
  file and its tests: merging it to `main` does not deploy it, but the next rules deploy
  will, so the owner merges it only after the check passes.
- `users/{userId}/aggregates/{document=**}` (lines 226-230) keeps `hasSharedGroup`.
- `hasSharedGroup` (line 32) stays: the aggregates rule (227) and `publicProfiles` (339) use it.

## Steps
1. `firestore/firestore.rules`: the two read rules per Context; remove the comment at line
   240 that says peers read courses.
2. Rules tests: change the cases in `functions/test/rules/stage1.test.ts` (or move them to a
   new `functions/test/rules/peer_privacy.test.ts`) so that: the owner reads own sessions and
   courses; a co-member is denied both; a stranger is denied both; a co-member still reads
   `users/<uid>/aggregates/...` and `groups/<gid>/aggregates/<uid>`; owner writes are
   unchanged (one create and one update each).
3. Run `cd functions && npm run test:emulator` (rules tests; needs Java 21, or say so) and
   `./scripts/verify.sh`.
4. `docs/INFRASTRUCTURE.md` and `AGENTS.md` rule 4: say sessions and courses are owner-only.
   `docs/numer2/USER_ACTIONS.md` G-4: replace "waits for P5-04c" with the exact deploy step.

## Non-goals
- No other rule change, including stage 2 items (P1-08).
- No client change.

## Constraints
- The rules file is the source of truth for access; every change has a rules test.
- Code conventions from `AGENTS.md`. Comments only for a non-obvious *why*: lowercase, no trailing punctuation, one line.
- Do not deploy, do not push, do not connect to any server or production project.
- If this change makes `AGENTS.md`, `README.md` or `docs/*` wrong, fix them in the same commit.

## Acceptance criteria
- [ ] The rules tests pass (or the report says why the emulator could not run).
- [ ] `./scripts/verify.sh` exits 0.
- [ ] The diff of `firestore/firestore.rules` changes only the two read lines and the comment.

## User actions
- `USER_ACTIONS.md` G-4: confirm at least 90% of weekly active devices run the version with
  P5-04b, then `firebase deploy --only firestore:rules` on staging, check a member sheet, then
  production.

## Deliverable
Branch `numer2/p5-04c-sessions-courses-owner-only`, one commit, message `fix: make sessions and courses owner-only` (subject line only). Do not push.
Report: files changed, rules test output, user actions still pending.

## Stop and ask if
- Any code in `lib/` or `functions/src` still reads another user's sessions or courses.
- P1-08 (rules stage 2) has changed the same lines in the meantime.
