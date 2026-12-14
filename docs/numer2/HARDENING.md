# NUmer 2.0 hardening

Written 2026-11-28 from four read-only audits (rules and functions, app data and sync, module
backends, release readiness). Every task here runs before the owner's front-end review round
and before any release. Severity is the worst finding a task closes. Task prompts are the
audit findings themselves, quoted in each executor's brief.

Status: ⏳ to do, 🔄 in progress, ✅ merged.

## App data and sync (NUmer)

| | Task | Closes | Sev | Size |
|---|---|---|---|---|
| ✅ | H-01 Sign-out keeps unsynced data | `AppState.reset()` wipes open boxes through `Storage.clearAll()`; the default user doc is created dirty and overwrites server settings on the next sign-in; late `_performSignOutCleanup` hits the next account; uid-free habit and group caches | critical | S |
| ✅ | H-02 Nothing hangs offline | timeouts on the sign-out push, `onBeforeStop` and awaited `set()` calls; remove the direct writes in `profile_setup_screen.dart:94` and `Storage.deleteSession` | high | M |
| ✅ | H-03 Session lifecycle | `ModuleSession._refresh` signs out only on terminal auth codes; bootstrap Retry re-runs preparation and the error screen wins over the loader; claim the device and push on reconnect; incremental pull on reconnect | high | S |
| ✅ | H-04 Tombstones | sessions deleted as `{uid, deleted, updatedAt}` only, with a rule and a one-off strip script; habits and goals deleted with `deleted: true` instead of a server delete | high | M |
| ✅ | H-05 Local days | `dailySeries` and `getDailyTotals` by local day; DST-safe day steps; time zone fallback | medium | S |
| ✅ | H-06 Sync robustness | one rejected record no longer blocks all collections (parked, retried after a day or an update); dirty wins over a pulled copy and a clean record always takes it (the server `updatedAt` is not read back); user doc pushes only changed fields and clears removed ones; `totalMinutes` no longer reset to 0 (still last writer wins, AGENTS known debt); timer state survives a remote reload; `pushInBatches` is the only place that clears `dirty` | medium | M |
| ✅ | H-07 Push token per account | delete the token document and call `deleteToken()` at sign-out; the server removes a token from other users when it is registered | medium | M |

## Rules and functions (NUmer)

| | Task | Closes | Sev | Size |
|---|---|---|---|---|
| ✅ | H-08 Deletion that cannot get stuck | the sweep re-runs `pending` markers; TTL only once `done`; alert and re-queue for failed account events; purge `invites`, `roleAudit` and the rest or list them in the policy | high | M |
| ✅ | H-09 Aggregate integrity | future sessions and days over 86,400 s ignored; `profileName` and time zone offset clamped; memberships read in the transaction; `failurePolicy` on the triggers; no per-event logs | high | M |
| ✅ | H-10 Rules batch | sign-in required for public group subcollections; public group joins limited per account per day (H-O3); session `startUtc` and `seconds` bounds; join code format; group name, description and visibility validation; drop unused `stats` and `leaderboard`; rule tests for `secrets`, `invites`, `habits`, `connections` | medium | M |
| ✅ | H-11 Callables and tests | client IP from the last proxy hop; sharded global send counter; idempotent announcements; `sendNudge` past 500 tokens; emulator suites isolated by project id and an injected clock | medium | M |

## Module backends

| | Task | Repo | Closes | Sev | Size |
|---|---|---|---|---|---|
| ✅ | H-12 Deleted users stay deleted | Clavis, Muto, Events | reject a `deleted_<uid>` subject at identity resolution; answer 503 for a deletion from another issuer so it stays queued | high | S each |
| ✅ | H-13 Muto images and limits | Muto | image processing off the event loop, a semaphore, about 24 MP; HTTPS-only CORS in production; a listing burst limit; rollback rule; private images retry once after a refresh (D-42) | high | S |
| ✅ | H-14 Gradus guards | Gradus | .docx size and ratio guard; `@nu.edu.kz` only; a daily global budget; production refuses the `host` adapter | high | S |
| ✅ | H-15 Clavis guards | Clavis | production refuses `host` (config, preflight, example env); `@nu.edu.kz` only; backup before deploy and `user_version` reset on rollback | high | S |
| ✅ | H-16 Events guards | EventsBot | explicit `APP_ENV`; no console mail or addresses in logs outside development; a verified email to write; streamed body cap on every path; Pillow upgrade; admin rechecks in the bot; backup before deploy and a working rollback; realtime retries once (D-42) | medium | M |

Small follow-ups from the H-14 and H-15 reviews, to run with the next module round:
- Gradus: the per-account daily cap still answers `rate_limited`, and the client says "try again shortly" for a wait of up to 24 hours. Give it its own code and a "try again tomorrow" string.
- Clavis: an unverified email still gets 401 `token_invalid` instead of the campus 403. Check `email_verified` in the campus check, as Gradus does.
- Both: the new 403 message reaches NUmer only after a new module tag and a pin bump in `pubspec.yaml`.
- ✅ Sync (from the last H-06 review): resend a refused device claim only once its previous retry is answered, retry a claim that fails with a code other than `permission-denied`, check the generation on a late claim answer, treat `TimeoutException` and `aborted` as transient so the pull still runs, give `ParkedWrites` the injected clock, and add tests for the claim ordering and a 24 h expiry followed by a re-park. Closed 2026-11-30, see the H-06 notes.
- Clavis off-site (H-21 review): print a line when pruning is skipped, document deleting future-dated keys, catch `ValueError` in `backup.py`, reuse the shared-host detection in `restore_offsite.sh`, keep a redacted `aws` stderr tail in `prepare`, and clean up `.offsite-*` folders left by a killed run.
- Events off-site (H-21 review): add tests for the age cutoff beyond keep-N and for the `check_dump_revisions` call in `restore()`, decrypt-check the snapshot before `prepare` stops the writers, print `ERROR` when pruning is skipped, give the restart command after `install`, prune old per-commit images, and load recovery credentials without shell history.
- Muto: one H-24 test proves nothing (it uses a listing without an email), sample mode still shows emails without the opt-in, and an image older than H-24 sends the email without consent on rollback.
- ✅ NUmer monitor: add the `clavis-offsite` line to `infra/monitor/monitor.env.example` once H-21 lands. Closed 2026-11-30; the Events `events-offsite` line its own docs ask for is not in the example yet.
- Muto: cap queued uploads (each waiting request holds up to 5 MB for 5 s), delete a staged file when an upload is cancelled between write and commit, add `Retry-After` to the 503 `busy`, and a race test for two uploads to one slot.

## Release and stores

| | Task | Closes | Sev | Size |
|---|---|---|---|---|
| ✅ | H-17 Release plan you can follow | `RELEASE.md` §3 in the documented order; create `functions/.env.numer-60744`; `predeploy` build hook; a rollback per step; one version history (2.0.0+33); `--project` everywhere and scripts that print their target; tags in §0; staging checks that can pass | critical | M |
| ✅ | H-18 Store builds | iOS `PrivacyInfo.xcprivacy`; extension version from the app; release builds refuse an empty Firebase key; remove unused foreground service permissions; stale entitlement and display name | critical | S |
| ✅ | H-19 Store compliance steps | publish the policy, App Privacy and Data safety, a deletion link outside the app, App Review notes and modules disclosed with 2.0.0, a production App Check and bundle id gate | high | M |
| ✅ | H-20 Missing owner scripts | `send_update_reminder.js` and `delete_email_index.js`, which C-7 refers to | medium | M |
| ✅ | H-21 Backups off the host | Clavis and Events copy backups off the server; restore replays newer account events | medium | M |

Notes on H-04:

- A session tombstone is a merge that deletes the other session fields, so a stray field of an
  old layout stays and the current rules accept it; the strip script removes the same seven
  fields from tombstones already stored (owner step B-12).
- Habits and goals deleted before 2.0.0 are gone from the server, so devices that still hold
  them keep them until they are deleted there again.

Notes on H-06:

- The server `updatedAt` is not stored after a push: a batch commit does not return it and a
  read per record would double the cost. A record keeps the time of its edit instead, and a
  clean record always takes the pulled copy (habits and history now too).
- Every refused record is parked, under the version that was sent, and retried when it
  changes, after an app update or after 24 hours; a refusal never stops the push by itself,
  and a record parked before is parked again rather than counted as a probe. An accepted
  device claim marks the push as accepted. A refused account is detected explicitly: a
  `permission-denied` on the device claim or the user document, a push while signed out, or
  three single writes refused before anything (claim included) went through. Then nothing is
  parked, the push stops, it is reported once, and the pull still runs; a refused claim is sent
  again after 1 to 30 minutes. A push that failed with `unavailable` or `deadline-exceeded`
  also still pulls. A pulled copy heals a parked record (courses, sessions, goals, grades,
  semesters, habits, history) only when it was written after the server time seen at parking
  and the parked version is still the local one. The push at sign-out skips refused records and
  does not wait for the claim.
- Users without a recorded base for their user document (the first sync after the update)
  send it whole once, as before.
- A stop writes the session, adds to the course and day totals only the time not yet recorded
  for that run, and clears the saved active session last. Session ids already come from the
  start and the course, so a stop repeated after a kill rewrites the same sessions; timer,
  stopwatch and pomodoro work phases share the guard (`recordedRun` in `session_sync.dart`).
  A kill between the session write and the totals leaves the totals short by that run.
  A rewritten session keeps its notes and creation time. While a pomodoro is paused its phase
  start holds the pause, so a paused work phase saved twice gets the same start and id.
- The per-field user push tracks the H-22 terms fields: `termsVersion` and `termsAcceptedAt`
  (compared by milliseconds), and `termsAcceptedServerAt`, sent as a server timestamp while
  the terms stamp flag is pending and cleared with the other push flags once acknowledged.
- Coming back online after an offline launch already pulls incrementally (H-03), so item 7
  needed only the habit history note in INFRASTRUCTURE.
- Follow-ups closed 2026-11-30: a failed claim (any code) is sent again after its backoff and
  only once the one before it was answered; an answer that arrives after a stop or restart is
  ignored (`DeviceClaim` keeps an epoch, and the claim sent at the start checks the sync
  generation); an unanswered claim holds up pushes for one 30 s wait, not one per push;
  `TimeoutException` and `aborted` count as transient, so the pull still runs; `ParkedWrites`
  uses the service's injected clock. Tests in `test/core/data/sync/device_claim_test.dart` and
  `test/core/data/sync_robustness_test.dart` (day expiry and re-park, timed out and aborted
  pushes). The collection pull moved to `lib/core/data/sync/pull_collection.dart`.
- Staging walkthrough bug B1 (2026-11-30): the first sign-in of a new account failed after 15 s
  with "bootstrap timed out", and Retry failed the same way. In code, the first pull waited
  behind the push, and the push waits up to 30 s for the device claim's answer, longer than the
  15 s the sign-in waits for that pull; every later push waited 30 s again on the same unanswered
  claim; Retry only queued another sync behind the waiting one, or did nothing when the service
  had started offline, since `syncNow` is a no-op while it believes it is offline. A bootstrap now
  pulls before it pushes and `start` no longer awaits that sync, while the sign-in still waits
  for the whole pull (the user document alone after 15 s); Retry stops the sync, which can take
  up to 5 s for the save at stop, and starts it again, which checks the network again. An
  `AuthController` test signs in with a claim that is never answered and finds the courses in
  Hive once it is ready. Reproduced on staging the same day (simulator, fresh install, existing
  account): the SDK's first connection took over 10 s, it switched to offline mode, the claim
  stayed unanswered and the single server read of the user document failed with
  `unavailable` at 30 s; Retry did not recover, a relaunch did. The bootstrap pull now
  reconnects Firestore (`disableNetwork` then `enableNetwork`, what a relaunch does) and tries
  again on `unavailable` or `deadline-exceeded`, with a short backoff, for up to 15 s
  (`lib/core/data/sync/bootstrap_pull.dart`); Retry restarts the sync, so it goes through the same
  reads from the server. A test fails the first read of the user document with `unavailable`
  and sees the sign-in complete. Check it on staging again.

Notes on H-20:

- The last seen build is `users/{uid}.appBuild`, written by 2.0.0 and later at each signed-in
  start.
- P1-08 no longer has to write the two scripts. It still ships the stage 2 rules and removes
  `functions/scripts/backfill_email_index.js`, which C-7 uses to undo the deletion until then.

## From the owner decisions

| | Task | Closes | Sev | Size |
|---|---|---|---|---|
| ✅ | H-22 Terms at sign-up | a short terms of use with zero tolerance for objectionable content, accepted once at sign-up and stored per account (H-O1) | high | M |
| ✅ | H-23 Group content filter | group names and descriptions checked against the word list on the server; support email shown for complaints about a group (H-O2) | medium | S |
| ✅ | H-24 Muto email opt-in | the seller's email is shown to buyers only when the seller turns it on (H-O4) | low | S |
| ✅ | H-25 Audit retention | `expiresAt` and TTL policies: `accountEvents` 90 days after delivery, `roleAudit` one year (H-O5) | low | S |

The public group join limit (H-O3) is part of H-10.

## Owner decisions

Answered 2026-11-28: all five as recommended.

| # | Question | Recommendation |
|---|---|---|
| H-O1 | Terms of use with zero tolerance for objectionable content, accepted once at sign-up (App Store 1.2)? | yes, a short screen at sign-up |
| H-O2 | Group names, descriptions and nudges are user content with no report button. Add reporting now? | filter names and descriptions with the word list and point to support email for 2.0.0; a report button later |
| H-O3 | Anyone can join any public group and see every member's public profile and study status. Keep it? | keep for 2.0.0, limit joins per day per account in H-10 |
| H-O4 | Marketplace shows the seller's university email to verified buyers by default. Keep it? | make it opt-in |
| H-O5 | How long to keep `accountEvents` and `roleAudit`? | 90 days after delivery; one year for `roleAudit` |
