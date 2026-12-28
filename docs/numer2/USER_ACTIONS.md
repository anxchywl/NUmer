# What only the owner can do

Everything in the plan that needs an account, a console, a device, a decision or the server.
Grouped by phase. Each item says what, why, the exact steps, and the task that waits on it.

No server address, key or secret belongs in this file or in any committed file. Server
details are in the private capacity file outside version control.

Executors never deploy, never push and never connect to the server. Wherever a step says
"deploy", it is yours.

## Before anything starts

### A-1 Answer the open questions
**Why:** eight decisions are yours (`DECISIONS.md` section G). **Waits:** the tasks named.

| # | Question | Default if you say nothing | Waits |
|---|---|---|---|
| O-1 | Tab layout: Home, Habits, Study, Groups, Campus, with Settings behind the avatar? | the layout in D-20 | P3-05 |
| O-2 | Email provider and sending domain | see B-1 | P1-01 |
| O-3 | Legal advice on data localization in Kazakhstan | nothing changes; the risk stays open | nothing |
| O-4 | Is the Events bot process meant to be running in production? | assumed yes | P2-06, P4-09 |
| O-5 | Did Gradus ship standalone with real user data? Does Clavis hold bookings under old student ids? | assumed no to both | P2-04, P4-05 |
| O-6 | Replace users' avatar glyphs with Material icons? | no | P5-05 |
| O-7 | Add crash reporting (a new SDK and one line in the privacy policy)? | yes | P0-14 |
| O-8 | Which Android device is the performance reference? | the oldest mid-range phone you own | P0-14 |
| O-9 | Campus search across module content now (three tasks; the field shows with three modules, below the eight-row rule), or drop it until Campus is bigger? | drop until Campus has more modules | P5-03a to P5-03c |
| O-10 | Provider and model for course analysis | the Gemini API with a current Flash model | P5-07a |

**Answers (2026-11-27):** O-1 yes, the D-20 layout. O-4 yes, the Events bot runs in production.
O-5 no: Gradus, Clavis and the Events bot hold no real user data yet. O-7 yes, add crash
reporting. Sign-in stays email and password with 6-digit codes for verification and reset
(Microsoft sign-in was considered and dropped: NU IT approval is uncertain). Answered since:
O-2 (Resend, with the sender in `functions/.env.example`), O-6 (keep the glyphs) and O-8 (the
reference device in `docs/PERFORMANCE.md`). Still open: O-3.

**Changed (2026-12-29):** sign-in is one Google button with an @nu.edu.kz account. The email
form, the codes and the password reset are gone from the app; their functions stay for 1.0.3.

### A-1a Switch on Google sign-in
**Waits:** every sign-in of 2.0.0. Do it in `lendings-killer` first, in `numer-60744` before
[section 4 of the release](RELEASE.md#4-release-200).
1. Firebase console, Authentication, Sign-in method: add Google and choose a support email.
   Leave Email/Password on for 1.0.3. In Project settings the public-facing name must be
   "NUmer": Google shows it on its sign-in page.
2. Project settings, the Android app: the SHA-1 and SHA-256 of the key that signs the build
   must be there. For the store build that is the Play App Signing key.
3. Download `google-services.json` and `GoogleService-Info.plist` again, save them as the
   `*.staging.*` or `*.production.*` copies and run `./scripts/use_firebase_env.sh` with the name.
4. On a phone sign in with a real NU account, then with one that had a password in NUmer
   before: it must keep its courses. NU may block apps it does not know; then ask NU IT.
5. Create or ask for an NU Google account without a second step for App Review.

### A-2 See the real Firebase numbers
**Why:** the cost model rests on an assumed usage pattern. **Waits:** nothing blocks, but it
tells you whether P0-08 worked.
1. Firebase console, project `numer-60744`, Firestore, Usage tab.
2. Note reads, writes and deletes per day for the last 7 days.
3. Functions, each function: invocations per day.
4. Repeat one week after P0-08 and P0-09 are live.

**Baseline (2026-11-27, Nov 21 to 27):** 4.4K reads, 873 writes, 12 deletes in total; peak day about 1.3K reads. About 1% of the free daily quota, far below the R 4 model, so the cost work is not urgent.

**A-3 done (2026-11-27):** an existing $5 monthly budget with alerts at 50% and 100% covers it.

### A-3 Set a billing alert
**Why:** an unmetered callable was open. **Waits:** P0-14 lists it.
1. Google Cloud console, Billing, Budgets and alerts.
2. Create a budget for project `numer-60744`: 10 USD per month, alerts at 50%, 90%, 100%.

---

## Phase 0: Foundation

### B-0 Remove the broken AI callable (P0-01). **Done** 2026-11-27
**Why:** the AI analysis feature has been calling a shut-down model since 2026-06-01. It is
paused behind a coming-soon screen until P5-07.
1. Done: `firebase functions:delete analyzeCourseAi --project numer-60744`.
2. Optional: `firebase functions:secrets:destroy GEMINI_API_KEY --project numer-60744`, then
   revoke the key in Google AI Studio.
3. The coming-soon screen ships with release 2.0.0+33.

### B-1 Review added translations (P0-02)
**Why:** RU was 15 keys short of EN and KK one short; the task adds them.
1. Read the list of added keys in the task's report.
2. Correct any that read unnaturally, in `lib/l10n/app_ru.arb` and `app_kk.arb`.

### B-2 Device smoke test (P0-03, P0-12, later P3-04)
**Why:** nothing in the repo exercises Hive, Firebase or the Android toolchain.
1. `flutter run --release --dart-define=FIREBASE_ANDROID_API_KEY=<key> --dart-define=FIREBASE_IOS_API_KEY=<key>`
   on one Android and one iOS device (a release build without its key refuses to start).
2. Go through the smoke list:
   - Cold start reaches Home.
   - Start a timer on a course, stop it, see the session in History.
   - Check a habit; it stays checked after restarting the app.
   - Open the leaderboard of a group; names and avatars show.
   - Change the accent colour; the theme follows.
   - Switch language to RU and KK.
   - Turn on airplane mode, add a session, turn it off, and see it on a second device.
   - Sign out and sign in.
3. Report any step that fails before the next task starts.

### B-3 Deploy the membership index and profiles, then backfill (P0-05)
**Why:** the stage 1 rules read these collections; they must be full before the rules change.
1. `firebase deploy --only functions:onGroupMemberWrite,functions:onUserProfileWrite --project numer-60744`
   Both retry failed events, so answer yes when the CLI asks to confirm that.
2. `cd functions && npm ci && npm run build`, then
   `GCLOUD_PROJECT=numer-60744 FORCE_BACKFILL=1 node scripts/backfill_group_index.js --dry-run`,
   then without `--dry-run`.
3. `GCLOUD_PROJECT=numer-60744 FORCE_BACKFILL=1 node scripts/backfill_public_profiles.js --dry-run`,
   then without.
4. In the console, check that `groupIndex` has one document per user who is in a group
   (a user who left every group may keep one with an empty list) and `publicProfiles` one
   per user. Both scripts are safe to run again.
The scripts need a service account key on your machine
(`GOOGLE_APPLICATION_CREDENTIALS`). Do not commit it.

### B-4 Deploy rules stage 1 (P0-06)
**Why:** closes the critical findings. **Waits on:** B-3.
1. Save the current rules: Firestore, Rules, copy the text to a local file.
2. `firebase deploy --only firestore:rules --project numer-60744`
3. For the next 24 hours watch Firestore, Usage, "Denied" requests. A jump means an
   installed version is being refused something.
4. Rollback: paste the saved rules back in the console and publish.

### B-5 Deploy callable hardening and delete two functions (P0-07)
1. `firebase deploy --only functions --project numer-60744`
2. When the CLI asks about deleting `getMemberSubjectStats` and `deleteGroup`, answer yes.
3. Firestore console, TTL: add policies on `nudgeLimits.expiresAt`,
   `joinAttempts.expiresAt` and `groupInvites.expiresAt`, so they clean themselves up.

### B-5b Group invite links
**Why:** 2.0.0 invites by link. **Waits on:** B-4 and B-5; do it before the app release.
1. Firebase console, `numer-60744`, Hosting: add a site named `numer`, which gives
   `numer.web.app`. If the name is taken, tell the developer before the release: the address is
   built into the app.
2. Play Console, App integrity, App signing: copy the SHA-256 of the app signing key into
   `hosting/public/.well-known/assetlinks.json` in place of `PLAY_APP_SIGNING_SHA256`.
3. Apple Developer, Identifiers, `com.maxim.numer`: turn on Associated Domains, or the store build
   does not sign.
4. `firebase deploy --only hosting --project numer-60744`
5. Send yourself a link and tap it on an iPhone and on an Android phone with the store build.

### B-5a Group word list (H-23)
**Why:** group names and descriptions are user content without a report button.
1. In `functions/.env.numer-60744` set `GROUP_BLOCKED_WORDS`: single words, comma-separated,
   each form listed ([group text filter](../INFRASTRUCTURE.md#group-text-filter)). An entry
   with a space or punctuation fails the deploy. Keep the list out of the repository.
2. It takes effect with the next deploy of `onGroupWrite` (B-5, or
   `firebase deploy --only functions:onGroupWrite --project numer-60744`), answering yes to the
   retry policy question.
3. Create a test group named with a listed word: within a minute it is renamed to `Group`.
4. Check that the support address is monitored: the Groups tab shows it for complaints.
5. Rollback: empty the value and run the same command. Replaced text is not restored.

### B-6 Roll out incremental aggregates (P0-08)
**Why:** the new path must be proven equal to the old one on real data.
1. Deploy with `AGG_INCREMENTAL=off` and `AGG_SHADOW_PERCENT=5` (set in
   `functions/.env.numer-60744`): `firebase deploy --only functions --project numer-60744`.
2. For 3 days, search the function logs for `aggregate_shadow_mismatch`. There should be
   none.
3. Set `AGG_INCREMENTAL=on`, deploy again:
   `firebase deploy --only functions:onStudySessionWrite,functions:onCourseWrite --project numer-60744`.
4. Rollback: set it back to `off` and run the same command.

### B-7 Two-device sync check (P0-09)
1. Sign in to the same account on two devices.
2. Add a session on device A. On device B tap "Sync now" in Settings. The session appears.
3. Edit a course name on B. Leave A in the background for more than 10 minutes, then bring
   it to the foreground. The name changes without a manual sync.

### B-8 Create the flags document (P0-13)
1. Firestore console, create collection `config`, document `app`:
   `minSupportedBuild: 0` (number), `modules: {}` (map).
2. To test a module later, add under `modules`:
   `gradus: {enabled: true, rollout: 0, allow: ["<your uid>"], minBuild: 0}`.

### B-9 Crash reporting and baselines (P0-14)
1. If O-7 is yes: Firebase console, Crashlytics, enable for the Android and iOS apps.
2. On the reference device: `./scripts/measure_startup.sh` three times, take the median.
3. `./scripts/measure_size.sh`.
4. Write both numbers into `docs/PERFORMANCE.md`.

### B-10 Create the staging Firebase project (P0-15)
**Why:** auth, rules and email work must be tested somewhere that is not production.
Done 2026-11-27 except step 4 and the debug token in step 5. The project is on the Blaze plan
(staging functions were deployed that day); confirm that a budget alert covers it. The project id is
`lendings-killer` (display name "NUmer Staging"): the account was at its project limit, so an
unused project was reused, and an id cannot be renamed.
1. Firebase project `lendings-killer`. Upgrade it to the Blaze plan (functions need it); set a
   5 USD budget alert.
2. Authentication with Email and Password is on; Firestore is in `eur3`, as production.
3. Android app `app.anx.numer` and iOS app `com.maxim.numer` are registered (the real bundle
   id, not the placeholder production's Firebase iOS app still carries, see B-11).
4. Give the executor of P0-15 the project id, the two app ids, the two API keys, the sender
   id and the storage bucket. These are not secrets, but pass them as build defines, not
   committed text.
5. Enable App Check for both apps and register a debug token for your own device. Done except
   the debug token: Play Integrity (the local debug keystore's SHA-1 and SHA-256 are on the
   Android app) and App Attest (team `4Y2RNJH629`) are registered, not enforced. Register the
   token once a staging build with the debug provider prints one.
6. Before the first switch, copy the current `android/app/google-services.json` to
   `google-services.production.json` and `ios/Runner/GoogleService-Info.plist` to
   `GoogleService-Info.production.plist`, and place the staging files beside them as
   `*.staging.*`.
7. Create `env/staging.json` from `env/staging.example.json` and `functions/.env.lendings-killer`
   from `functions/.env.example`.
8. Set the secrets in the staging project
   (`firebase functions:secrets:set MAIL_API_KEY --project lendings-killer`, and the same for
   `AUTH_CODE_SECRET`), then run `./scripts/deploy_staging.sh` yourself.
9. Run the app once against staging on a device and confirm that sign-up works.

### B-11 Console checks that need no task

**Done 2026-11-27:** iOS and Android API keys restricted to the app (bundle ids, package plus app signing, upload and debug SHA-1); the two GitHub secret-scanning alerts closed as won't fix.

**Why:** the security review could not see the console.
1. Authentication, Settings, User actions: turn on "Email enumeration protection".
2. Authentication, Settings, Password policy: minimum length 8, mode "Require enforcement".
3. Google Cloud console, APIs and Services, Credentials: for the Android key restrict to the
   Android app (package name and SHA-1); for the iOS key restrict to the iOS bundle id. For
   both, restrict APIs to Identity Toolkit, Token Service, Cloud Firestore, Firebase
   Installations, Firebase Cloud Messaging, Firebase App Check, Cloud Functions.
4. App Check: confirm both apps are registered (Play Integrity, and App Attest or
   DeviceCheck). Open the metrics for Cloud Functions and note the share of verified
   requests. You will need it for D-1.
5. Check the iOS bundle id in the Firebase project against the real one,
   `com.maxim.numer`. Done: production still carries a placeholder, fixed by R-1.

### B-12 Strip deleted sessions (H-04)
**Why:** older versions pushed a deleted session with its notes, course and seconds, and
co-members can read sessions until P5-04c. 2.0.0 pushes only `uid`, `deleted` and `updatedAt`.
Run it after the functions deploy ([RELEASE.md §3 step 5a](RELEASE.md#step-5a-strip-deleted-sessions-h-04)),
with `GOOGLE_APPLICATION_CREDENTIALS` set.
1. Count, nothing changes:
   `(cd functions && GCLOUD_PROJECT=numer-60744 node scripts/strip_deleted_sessions.js)`.
   Check that it prints `target=project numer-60744`.
2. Strip: the same command with `--apply`. A second run strips 0.
3. Run it again once the versions before 2.0.0 are gone, since they keep pushing full
   tombstones until then.

---

## Phase 1: Auth rework

### C-1 Email provider, domain and DNS (P1-01)
**Why:** codes must arrive, and arrive in the university's inboxes.
1. Choose the sending domain. If NUmer has no domain of its own, use a subdomain of one you
   own, for example `mail.<your domain>`.
2. Create an account with a transactional email provider that has an HTTPS API. The prompt
   implements the Resend API; any other provider needs a 40-line adapter. Confirm the free
   tier covers at least 100 emails a day before relying on it.
3. Add the domain at the provider and create the DNS records it shows: SPF (TXT), DKIM
   (CNAME or TXT), and a DMARC record `v=DMARC1; p=quarantine; rua=mailto:<your address>`.
4. Wait until the provider shows the domain as verified.
5. Store the API key as a function secret:
   `firebase functions:secrets:set MAIL_API_KEY --project lendings-killer`, then the same for
   `numer-60744`.
6. Decide the From name and address, for example `NUmer <no-reply@mail.<your domain>>`.

### C-2 Delivery test to the university (P1-01)
1. With `MAIL_API_KEY`, `MAIL_FROM` and `MAIL_PROVIDER` exported in the shell:
   `(cd functions && npm run build && npm run mail:test -- --to <address> --template verify --locale en)`
2. Send it to your `nu.edu.kz` address and a Gmail address, with `--locale en`, `ru` and `kk`.
3. Check: inbox, not junk; Cyrillic and Kazakh letters render; the code is readable in dark
   mode on a phone, including the iOS Mail app.
4. If the university mail puts it in junk, ask its IT desk to allow the sending domain, and
   do not release until it lands in the inbox.

### C-3 Secrets and TTL policies (P1-02)
1. `openssl rand -base64 32 | firebase functions:secrets:set AUTH_CODE_SECRET --project lendings-killer`
   and again for `numer-60744` with a different value.
2. Firestore console of each project, TTL: add policies on `authCodes.ttlAt` (not
   `expiresAt`: a code's reset ticket outlives its code), `authRateLimits.expiresAt`,
   `mailQueue.expiresAt`, `authAudit.expiresAt`.
3. Deploy to staging first:
   `./scripts/deploy_staging.sh`.

### C-4 Try the flows on staging (P1-04, P1-05)
1. Build with `APP_ENV=staging`. Sign up with a real inbox, enter the code.
2. Enter a wrong code five times; request a new one.
3. Reset the password; confirm other signed-in devices are signed out within an hour.

### C-5 Release 2.0.0+33 and keep Firebase's link emails on
**Why:** installed versions still use the link emails.
1. Do not edit or disable the email templates in Authentication, Templates.
2. Release 2.0.0+33 to both stores (`RELEASE.md` section 4).

### C-6 Delete a test account (P1-07)
1. On staging: create an account, join a group, add sessions and habits, send a nudge.
2. Delete the account in the app.
3. In the console search for the uid: there must be no document under `users`,
   `publicProfiles`, `groupIndex`, `email_index`, `nudges`, or any group.
4. Firestore console, TTL: add a policy on `deletedUsers.expiresAt`.
5. On production, deploy the indexes before the functions:
   `firebase deploy --only firestore:indexes --project numer-60744`. `sweepDeletedUsers` needs
   the `deletedUsers` index on `status`, `sweptAt`, `completedAt`.

### C-6a Audit retention (H-25)
**Why:** account events and the role log keep account ids and must expire.
1. Firestore console of each project, TTL: add policies on `accountEvents.expiresAt` and
   `roleAudit.expiresAt`.
2. After the functions are deployed, count the records without the field, with
   `GOOGLE_APPLICATION_CREDENTIALS` set to a key of the project named. Staging:
   `(cd functions && npm ci && GCLOUD_PROJECT=lendings-killer node scripts/set_audit_expiry.js)`.
   Production:
   `(cd functions && npm ci && GCLOUD_PROJECT=numer-60744 node scripts/set_audit_expiry.js)`.
3. If a count is above zero, run that command again with `--apply`. Records already past their
   period are removed soon after.

### C-7 Adoption check, reminder, then rules stage 2 (P1-08)
**Why:** stage 2 degrades versions older than 2.0.0 (build 33). **Waits:** P1-08, which ships
the stage 2 rules. The two scripts below need `GOOGLE_APPLICATION_CREDENTIALS`, as in B-3,
and change nothing without `--apply`.
1. App Store Connect and Play Console: share of active devices on 2.0.0 or later.
2. Below 90%: send an update reminder, one push to the users whose last seen build
   (`users/{uid}.appBuild`) is older than 33 or was never recorded. Count first:
   `(cd functions && npm ci && GCLOUD_PROJECT=numer-60744 node scripts/send_update_reminder.js --min-build 33 --dry-run)`,
   then the same with `--apply` instead of `--dry-run`. It leaves out the devices of users
   already on 33 or later, and deletes the tokens that messaging reports as dead. A user
   already reminded is skipped on a second run, and one counted as `failed` is tried again.
   The reminder ignores `allowNudges`, because it is a service message and not a nudge; the
   notification permission of the operating system is the opt-out. Wait a week.
3. Stage 2 must also limit the list of `groups` to public ones, which 1.0.3 cannot search by.
   At 90% or more, save the live rules from the console, then
   `firebase deploy --only firestore:rules --project numer-60744`.
4. Only after step 3 has closed `email_index`, or older versions write it again:
   `(cd functions && GCLOUD_PROJECT=numer-60744 node scripts/delete_email_index.js --dry-run)`,
   then the same with `--apply` instead of `--dry-run`. To rebuild the index:
   `(cd functions && GCLOUD_PROJECT=numer-60744 FORCE_BACKFILL=1 npm run backfill:email)`,
   which also rewrites `emailVerified` on every user document.
5. Set `DELETE_REQUIRES_RECENT_AUTH=on`, then
   `firebase deploy --only functions --project numer-60744`.
6. Set `minSupportedBuild` in `config/app` to `33`. To undo, set it back to `0`.

### C-8 App Check enforcement, one callable at a time (P1-09)
1. App Check metrics for Cloud Functions: verified share at least 95% for 7 days.
2. Add the callable's name to `APPCHECK_ENFORCED`, then
   `firebase deploy --only functions --project numer-60744`, and watch errors for a day.
3. Repeat for the next callable.
4. Rollback: remove the name and run the same command.

### C-9 Privacy policy (P1-10)
Read the draft. It must name the email provider, push tokens and, if O-7 is
yes, crash reports. It is published before submission, with G-3.

---

## Phase 2: Identity and infrastructure

Every step here touches the shared server. Nothing is applied without your decision, and you
run the commands.

### D-1 Tag the identity library (P2-01)
1. Review the pull request.
2. `git tag identity-v0.1.0 && git push origin identity-v0.1.0`

### D-2 First admin (P2-02)
1. `(cd functions && GCLOUD_PROJECT=numer-60744 npm run roles:set -- --uid <your uid> --roles numer:admin,numer:editor)`
   (needs `GOOGLE_APPLICATION_CREDENTIALS`, as in B-3).
2. Sign out and in again in the app so the token carries the claim.

### D-3 Redeploy the four module backends (P2-03 to P2-06). Approval needed.
For each module, in the order Gradus, Clavis, Muto, Events:
1. Take a fresh backup with the module's own backup command and copy it off the server.
2. In the module's production env file set `AUTH_ADAPTER=firebase` and
   `FIREBASE_PROJECT_ID=numer-60744` (Events: `FIREBASE_AUTH_ENABLED=true`).
3. Deploy with the module's own deploy workflow.
4. Check `/health/ready` from outside.
5. Rollback: set the adapter back and redeploy the previous tag. The old adapters stay in
   the code for one release.

Before Events: answer O-4. Before Clavis: answer O-5 (run the read-only count the task
provides).

### D-4 One secret per module for account events (P2-07)
1. For each of clavis, muto, events: `openssl rand -hex 32`.
2. Put it in the module's env file as `ACCOUNT_EVENTS_SECRET` and in Firebase with
   `firebase functions:secrets:set ACCOUNT_EVENTS_SECRET_<MODULE> --project numer-60744`,
   pasting the value at the prompt (a piped value keeps its newline and does not match).
3. After review, push the library tag `identity-v0.2.0` (it adds the signature check the
   module handlers use).
4. When the first module handler is deployed, set `ACCOUNT_EVENT_TARGETS` in
   `functions/.env.numer-60744` to a JSON list with that module's name and its
   `/internal/v1/account-events` URL, and
   `firebase deploy --only functions --project numer-60744`. The file is not committed.

### D-5 Install the restore test (P2-08). Approval needed.
1. Copy `infra/backup/` to the server.
2. Run `restore-test.sh` once by hand for each of muto, events_bot, clavis. Read the log
   line: it must say `result=PASS`.
3. Add the weekly timer from `infra/backup/README.md`. Pick an hour when nothing else runs.
4. If a module fails: its backups are not restorable today. That is the most important
   finding of this whole phase; fix it before anything else.

### D-6 Monitor and heartbeat (P2-10). Approval needed.
1. Choose where alerts go (a Telegram bot chat or any webhook that accepts JSON).
2. Create a check at an outside heartbeat service; copy its ping URL.
3. Fill `infra/monitor/monitor.env` on the server (mode 600), start the monitor project,
   stop the old Muto monitor.
4. Test: stop one module API for 4 minutes; an alert and then a recovery message arrive.

### D-7 Host hardening (P2-11). Approval needed.
1. Run `infra/host/audit.sh` and read its report.
2. Run `infra/host/harden.sh` with no arguments: it prints what it would change.
3. Apply one step at a time with `--apply <step>`, keeping a second SSH session open in case
   the first is cut off.
4. The Docker log-rotation step restarts the Docker daemon and with it every project on the
   server. Do it in a quiet hour.

### D-8 Findings on the server that are not part of NUmer
The audit found a few things in projects that are not NUmer modules. They are yours to
handle or ignore, and they are listed only in the private capacity file.

### D-9 If you ever shut down the project that owns the reverse proxy (P2-13)
Do P2-13 first. Every NUmer module is served through that proxy.

---

## Phase 3: Shell

### E-1 Confirm the navigation (O-1). **Waits:** P3-05.
### E-2 Support address and privacy URL for the About section. **Done** 2026-11-27
Support `numer.app.team@gmail.com`; policy at https://anxchywl.github.io/NUmer/privacy/ (branch
`gh-pages`, regenerated from `docs/PRIVACY_POLICY.md` when the policy changes, P6-06).
### E-3 Scheduler and first editor (P3-08)
1. Deploying the scheduled function creates a Cloud Scheduler job. The plan uses three in
   total (feed, account-event retries, the deleted-user sweep), which is the number that is
   free per billing account; check the current allowance before adding a fourth.
2. Give your account `numer:editor` (D-2).
3. Publish a test announcement with the script the task provides; see it on Home.
### E-4 Review the design pass (P3-12)
Look at the before and after screenshots of every changed screen in both modes.
### E-5 Store listing for 2.0.0
New screenshots and a description that mentions the new layout.

---

## Phase 4: Modules

### F-0 Tag `numer_ui` before the first package task (P4-01, P4-06, P4-10, P4-13).
1. On NUmer `main`: `git tag numer-ui-v0.1.0 && git push origin numer-ui-v0.1.0`.
2. Before the first account events handler (P4-07, P4-18, P4-19): `identity-v0.2.0` (D-4
   step 3), if not pushed yet.
3. A later change to `numer_ui` that a module needs gets the next tag (`numer-ui-v0.1.1`).
4. If the NUmer repository is private, give each module repository's CI (and the machine
   that runs the package tasks) read access to it first, for example with a deploy key.
### F-1 Tag each module package when its last package task is reviewed.
Gradus `v0.2.1` (P4-01), Clavis `v0.2.0` (P4-06), EventsBot `v1.1.0` (P4-17), Muto `v0.2.0`
(P4-20): `git tag <tag> && git push origin <tag>` in that repository. If a module repository
is private, give NUmer's CI read access before merging its mount task.
### F-2 Open each flag in three steps
1. `allow: [your uid]`. Use the module for a few days.
2. `rollout: 10`, then 50, then 100, a few days apart, watching crash reports and the
   server's memory (`free -h`, `docker stats --no-stream`) at each step.
3. If memory triggers fire (private capacity file), stop and decide before going on.
### F-3 Redeploy Clavis, Muto and Events with their account events handlers. Approval needed.
In the order Clavis, Muto, Events, for P4-07, P4-19 and P4-18, and for Muto moderation
(P4-12) and the Events link (P4-09):
back up the database, set `ACCOUNT_EVENTS_SECRET` (from D-4) and, for Muto,
`LISTING_BLOCKED_WORDS`, redeploy, then add the module's `/internal/v1/account-events` URL
to `ACCOUNT_EVENT_TARGETS` and
`firebase deploy --only functions --project numer-60744`.
### F-4 Events: link your own Telegram account in the app and confirm your events appear.
### F-5 Muto storage
Confirm the S3-compatible bucket, its credentials and its CORS are in Muto's env file;
production refuses to start without them.
### F-6 Muto before App Review (P4-15)
**When:** before 2.0.0 is submitted (`RELEASE.md` section 4 step 8), because the binary already
contains Marketplace and Events. Muto and Events production must be up for the reviewer.
1. Decide who answers reports and within what time; 24 hours is the usual promise. Write both
   into [`APP_REVIEW.md`](../APP_REVIEW.md#moderation-duty).
2. Publish a contact address for content complaints and check that it is monitored.
3. Set `LISTING_BLOCKED_WORDS` in Muto's production env file and redeploy (F-3).
4. Create the [test account](../APP_REVIEW.md#test-account), add its uid to the `allow` lists,
   and keep a test listing from another account.
5. Paste the [review notes](../APP_REVIEW.md#review-notes) into both stores. They disclose
   every module in the binary (App Store guideline 2.3.1).
6. Answer the age rating questions for user-generated content, as listed in
   [age rating](../APP_REVIEW.md#age-rating).
7. Walk the paths on iOS and Android and tick every box of the
   [sign-off](../APP_REVIEW.md#sign-off).

### F-7 Module base URLs (P4-04, P4-08, P4-11, P4-14)
In `config/app`, staging first, then production, set `modules.<id>.baseUrl` to the module's
`https` API address: `gradus`, `clavis`, `muto`, `events`. A module that needs a backend
stays hidden until its address is set, and staging has none for the last three.

---

## Phase 5 and 6

### G-1 Deletion drill (P5-02)
Run the checklist in `infra/deletion-drill/README.md` on production with a test account,
after F-3, and fill the table in `docs/APP_REVIEW.md`. Its Firebase check is
`(cd functions && GCLOUD_PROJECT=numer-60744 node scripts/deletion_drill.js --uid <uid>)`.
### G-2 Decide O-6 (avatar glyphs). **Done**: keep the glyphs; P5-05 dropped.
### G-3 Approve and publish the privacy policy (P6-06)
Also covers the terms of use (H-22), steps 6 and 7.
**When:** before 2.0.0 is submitted. **Waits on:** `RELEASE.md` section 3 and the module
backends of section 4 step 8, which the policy's statements describe.
1. Fill every placeholder in `docs/PRIVACY_POLICY.md` and set the effective date. This command
   must print nothing:

   ```bash
   grep -nE "owner (fills|confirms)" docs/PRIVACY_POLICY.md
   ```

   The policy is true only once these hold, so check them first:
   - the TTL policies of [INFRASTRUCTURE.md](../INFRASTRUCTURE.md#deploy-order) are on in production
   - the rules and functions of 2.0.0 are deployed there, with the group hand-over on deletion
   - the module servers use the default retention: Marketplace reports 365 days, backups 14 days, copies elsewhere 30 days
   - billing is on for the Google project of the Gemini API key, otherwise Google may train on syllabuses
2. Approve the text and commit it on `main`. A lawyer should read section 12: the personal data law of
   Kazakhstan (94-V, article 12) asks for storage inside the country, and Firebase has none there.
3. Regenerate the page: on the `gh-pages` branch replace the body of `privacy.md` with the new
   text, keeping its front matter (`title`, `permalink: /privacy/`). Mark the title and the
   numbered sections as Markdown headings (the policy already has them), and keep the `delete-your-account` anchor and its
   heading as they are. Push the branch.
4. Open https://anxchywl.github.io/NUmer/privacy/#delete-your-account in a private window. It
   must jump to "Delete your account".
5. Update App Privacy and Data safety (R-4).
6. The terms of use, which the app shows from `docs/TERMS.md`: fill the placeholders, approve
   the text and commit it on `main` before the release build, because the app leaves out a line
   with a placeholder. This command must print nothing:

   ```bash
   grep -nE "owner (fills|confirms)" docs/TERMS.md
   ```

7. On the `gh-pages` branch add `terms.md` with that text and the front matter
   `title: Terms of use` and `permalink: /terms/`, push, and open the page in a private window.
### G-4 Peer stats (P5-04a to P5-04c)
1. Deploy `onStudySessionWrite` and `onCourseWrite` together with P5-04a to staging, check
   that a member's `users/<uid>/aggregates/courseBreakdown` has `courses` and `courseDaily` and
   that `groups/<gid>/aggregates/<uid>` has neither, then production. The command is
   `firebase deploy --only functions:onStudySessionWrite,functions:onCourseWrite --project <project id>`.
   On a rollback, delete the
   `courseBreakdown` documents with `functions/scripts/delete_course_breakdowns.js`
   (`docs/INFRASTRUCTURE.md`).
2. Release the app with P5-04b.
3. When at least 90% of weekly active devices run that release, merge P5-04c and
   `firebase deploy --only firestore:rules --project lendings-killer`, then the same with
   `--project numer-60744` after saving the live rules from the console.
### G-5 Course analysis (P5-07a, P5-07b)
1. Answer O-10: provider and model.
2. Create the key; set it with
   `firebase functions:secrets:set AI_API_KEY --project <project id>` and the model as
   `AI_MODEL` in the functions env file, staging and production.
3. Add a TTL policy on `aiUsage.expiresAt`.
4. Deploy rules, then functions, to staging (`--project lendings-killer`); try it; then
   production (`--project numer-60744`). Release P5-07b only
   after the privacy policy names the provider (G-3).
### G-6 Campus search (P5-03a to P5-03c)
Answer O-9. If yes: after review tag EventsBot `v1.2.0` (P5-03a) and Muto `v0.3.0` (P5-03b).
### G-7 Required checks (P5-06)
Mark `flutter`, `size`, `functions-emulator` and `infra` as required checks on `main`, and
commit the first CI-measured size baseline.

---

## Release 2.0.0 gates

All of them come before submission; `RELEASE.md` section 4 gives the order.

### R-1 Register the production iOS app under the shipped bundle id
**Why:** the app ships as `com.maxim.numer` (`ios/Runner.xcodeproj`), but the Firebase iOS app
in `numer-60744` is registered as `com.example.numerApp`. App Attest is tied to the registered
app, and sign-up requires App Check. A bundle id cannot be edited, so it takes a new Firebase
app. `lib/core/firebase_options.dart` already names `com.maxim.numer`; its `appId` is still the
old app's.
1. Firebase console, `numer-60744`, Project settings, Your apps. If no iOS app has the bundle
   id `com.maxim.numer`, add one, with the App Store ID `6759787785` and the team id. Keep the
   old app: installed versions use it.
2. For the new app: register App Check with App Attest, upload the APNs authentication key
   under Cloud Messaging (nudges stop on iPhone without it), and enable Crashlytics.
3. Google Cloud console, Credentials: the iOS API key in the new plist is restricted to
   `com.maxim.numer` and to the APIs listed in B-11.
4. Download the new `GoogleService-Info.plist` and copy it over both
   `ios/Runner/GoogleService-Info.plist` and
   `ios/Runner/GoogleService-Info.production.plist` (git ignores both, and the switch script
   refuses two different production files).
5. Put the new app id in `lib/core/firebase_options.dart` (`ios`, `appId`) and in both iOS
   entries of `firebase.json`. If the API key changed, build with the new
   `FIREBASE_IOS_API_KEY`. Commit.

Rollback: restore the old plist and revert the commit.

### R-2 Test sign-up on the store builds
**Why:** App Attest and Play Integrity only prove themselves on builds the stores deliver; a
debug or sideloaded build does not test them. **Waits on:** `RELEASE.md` section 3 and R-1.
1. iPhone: install from TestFlight. Android: install from the Play internal testing track.
2. On each, sign up with a new university address, receive the code, verify, finish the profile,
   sign out and sign in, and reset the password.
3. Send a nudge to each phone from another account.
4. Delete the test accounts in the app.
5. An App Check error stops the release; fix the registration and test again.

### R-3 Upload the iOS debug symbols
**Why:** without them Crashlytics cannot name the frames of an iOS crash. No build phase uploads
them, and `uploadDebugSymbols` in `firebase.json` is `false`; it acts only when
`flutterfire configure` rewrites the Xcode project, which would also overwrite the hand-edited
Firebase options. After every archive you upload, run from the repository root, with the path of
that archive (Xcode, Organizer, Show in Finder):

```bash
ios/Pods/FirebaseCrashlytics/upload-symbols -gsp ios/Runner/GoogleService-Info.production.plist -p ios "<archive>.xcarchive/dSYMs"
```

It must report a successful upload, and the Crashlytics dSYMs tab must list nothing missing for
the build. Android needs no step: the Gradle plugin handles its build.

### R-4 App Privacy and Data safety
**Why:** both stores require answers that match the app and the published policy (G-3). The
answers below describe the current code with all four modules. Check them against the final
policy before saving.

**App Store Connect, App Privacy.** Privacy policy URL
`https://anxchywl.github.io/NUmer/privacy/`. "Do you collect data": yes. Nothing is used for
tracking. Every type below is linked to the user, for the purpose App Functionality only.

| Apple data type | What it is in NUmer |
|---|---|
| Contact Info: Name | profile name; sent to module servers |
| Contact Info: Email Address | the account address; Events and Marketplace store it |
| Contact Info: Phone Number | the free text contact field asks for a phone number or Telegram name |
| Contact Info: Other User Contact Info | that contact field; the Telegram name and identifier of a linked account |
| User Content: Photos or Videos | listing photos, event cover images, avatar photos from earlier versions |
| User Content: Other User Content | session notes, courses, grades, habits, goals, groups, listings, event requests, reports, an imported syllabus |
| Identifiers: User ID | account identifier |
| Identifiers: Device ID | push token, Firebase installation id, Crashlytics installation id, the app's random device id |
| Diagnostics: Crash Data | Crashlytics reports, which carry the account identifier |
| Diagnostics: Other Diagnostic Data | device model, system and app version, app state in those reports |

Leave every other type unselected: no location, health, financial information, sensitive
information, contacts, browsing history, search history (recent searches stay on the device),
purchases, usage data, audio, or messages (a nudge is a fixed server text).

Check that `ios/Runner/PrivacyInfo.xcprivacy` declares the same ten types as this table
(`RELEASE.md` section 4 step 3). A type added here is added there before the tag.

**Play Console, App content, Data safety.**

| Question | Answer |
|---|---|
| Collects or shares user data | yes |
| All data encrypted in transit | yes |
| Account creation | username and password (email address, verified by code) |
| Delete account URL | `https://anxchywl.github.io/NUmer/privacy/#delete-your-account` |
| Way to delete some data without deleting the account | no |
| Shared with third parties | no, for every type (see below) |

Why "Shared: no": Firebase, Resend and the hosting providers process data for you, and Events
passes to Telegram the requests a user submits. This answer does not mean that only published
content is visible to others. Group co-members can read a user's session notes and courses, and
until P1-08 any signed-in user who has an account id can read that account record, with the
name and email address. Section 5 of the policy says so.

| Play data type | Collected | Processed ephemerally | Required or optional | Purposes |
|---|---|---|---|---|
| Personal info: Name | yes | no | required | App functionality, Account management |
| Personal info: Email address | yes | no | required | App functionality, Account management, Fraud prevention, security and compliance |
| Personal info: User IDs | yes | no | required | App functionality, Account management, Fraud prevention, security and compliance |
| Personal info: Phone number | yes | no | optional | App functionality |
| Personal info: Other info (major, goal, contact) | yes | no | optional | App functionality |
| Photos and videos: Photos | yes | no | optional | App functionality |
| Files and docs (syllabus import) | yes | yes, only if the model provider keeps nothing, otherwise no | optional | App functionality |
| App activity: Other user-generated content | yes | no | optional | App functionality |
| App info and performance: Crash logs | yes | no | required | App functionality, Analytics |
| App info and performance: Diagnostics | yes | no | required | App functionality, Analytics |
| Device or other IDs | yes | no | required | App functionality, Fraud prevention, security and compliance |

Select no other type (no location, financial info, health, messages, audio, contacts, calendar
or web history; the calendar export is a file the user saves).

Before saving, check the syllabus model provider's terms (the placeholder in section 3 of the
policy). If the provider may use the text for its own purposes, such as training, answer Shared:
yes for Files and docs, and say so in the policy.

### R-5 Delete an account on an email request
**Why:** the published policy offers deletion without the app, and no script does it.
1. Check that the request came from the account's own address.
2. Firebase console, `numer-60744`, Authentication: find the address, copy the uid, disable the
   user.
3. Firestore: create `deletedUsers/<uid>` with `uid` (string, the same uid), `status` (string,
   `pending`), `requestedAt` (timestamp, now) and `emailHash` (null). The purge starts by
   itself.
4. When the document shows `status: done`, answer the sender.

---

## Standing duties after launch

- Handle deletion requests sent by email (R-5) within the time the policy promises.
- Read the monitor's alerts. A restore test older than 8 days is an alert.
- Once a month: restore one backup from the offsite copy with the offline key.
- Watch for the retirement of the AI models: `gemini-3.1-flash-lite` (used by Gradus) is
  listed for shutdown on 2027-05-07.
- Rotate `AUTH_CODE_SECRET` once a year (the code documents store a key version).
