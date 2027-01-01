# NUmer 2.0 release plan

Planned 2026-11-28. Local `main` holds phases 0 to 4 and most of phase 5, so the two earlier
releases the plan had (after phase 0 and after sign-in by code) can no longer be cut without
release branches. This plan ships one app release, 2.0.0 (build 34). The details of each step
are in [`USER_ACTIONS.md`](USER_ACTIONS.md) under the id given here; this file fixes the order
and says how to undo each step.

Nothing here starts until the owner has reviewed the finished app and the fixes from that
review are merged.

Every module stays hidden until its flag is opened (F-2), so 2.0.0 reaches users as the new
shell with sign-in by code, and the campus modules open later without an app update. App Review
still sees them: the binary contains all four, so the review notes disclose them and the
Marketplace and Events backends are live for the reviewer before submission (section 4).

Commands run from the repository root. Every Firebase command names its project: `.firebaserc`
makes production the default, so a command without one changes production. That includes
`npm run deploy` in `functions/`, which is run as
`npm run deploy -- --project <project id>`.

## 0. Version, push and tags

1. Bump `pubspec.yaml` to `2.0.0+34` (a task for the orchestrator, after your go). Do it
   first, so the build tested on staging is the one that ships.
2. Push `main` to GitHub, at most 20 commits a day. Count what is left:

   ```bash
   git rev-list --count origin/main..main
   ```

   Each day CI must be green except the `size` job, which fails until the first baseline is
   recorded (P5-06). Record the baseline from the first CI log before marking any check
   required (G-7).
3. Check that the tags the module repositories depend on are on the remote:

   ```bash
   git ls-remote --tags origin identity-v0.1.0 identity-v0.2.0 numer-ui-v0.1.0
   ```

   All three were there on 2026-11-28. Push any that the command does not list:

   ```bash
   git push origin identity-v0.1.0 identity-v0.2.0 numer-ui-v0.1.0
   ```

Rollback: nothing here reaches users. Undo a pushed commit with a new revert commit, never a
force push, and never move a pushed tag.

## 1. Staging (`lendings-killer`)

1. Switch the native files, and check that `env/staging.json` and
   `functions/.env.lendings-killer` exist (B-10). Keep `ACCOUNT_EVENT_TARGETS=[]` there:
   staging has no module backends.

   ```bash
   ./scripts/use_firebase_env.sh staging
   ```

2. Set the secrets before the deploy, which fails while a declared one is missing (C-1, C-3).
   Skip one that is already set. Account event secrets, named
   `ACCOUNT_EVENTS_SECRET_<MODULE>`, are needed only for a listed module, so none here.

   ```bash
   firebase functions:secrets:set MAIL_API_KEY --project lendings-killer
   ```

   ```bash
   openssl rand -base64 32 | firebase functions:secrets:set AUTH_CODE_SECRET --project lendings-killer
   ```

3. Install the function dependencies, then deploy functions, rules and indexes:

   ```bash
   (cd functions && npm ci)
   ```

   ```bash
   ./scripts/deploy_staging.sh
   ```

4. In the Firestore console for `lendings-killer`, open TTL and set the
   [manual TTL policies](../INFRASTRUCTURE.md#ttl-policies).
5. `config/app`: `minSupportedBuild: 0` and
   `modules: {gradus: {enabled: true, rollout: 0, allow: ["<your uid>"], minBuild: 0}}` (B-8).
   GPA needs no backend. The other modules need one, which staging does not have, so they are
   checked on production in section 5.
6. Run the app on an Android phone and an iPhone. The email code functions require App Check,
   so run with it on and register the debug token the first run prints (B-10 step 5):

   ```bash
   flutter run --dart-define-from-file=env/staging.json --dart-define=ENABLE_APPCHECK=true
   ```

Rollback: staging has no users. Redeploy an earlier commit with the same script.

## 2. Device check on staging (you)

One pass on both phones; anything that fails stops the release.

| Check | Source |
|---|---|
| Sign in with Google: a new NU account, one that had a password, one outside NU is refused | A-1a |
| Two-device sync | B-7 |
| Tabs, Settings behind the avatar, About, every confirm sheet and focus-mode sheet | B-2, E-1, E-4 |
| Notification taps: foreground, background, cold start, for a timer and a nudge | P5-01a |
| GPA opens with the flag on for you, and stays hidden for another account | F-2 |
| Delete a test account and search the console for its uid | C-6 |
| Startup time and download size on the reference phone | B-9 |

Rollback: none needed, nothing changes for users.

## 3. Production server (`numer-60744`), in this order

The order follows the [deploy order](../INFRASTRUCTURE.md#deploy-order). B-0, deleting
`analyzeCourseAi`, was done on 2026-11-27. Old installed versions keep working through all of
this: stage 1 rules and the link emails (C-5) are built for them.

### Before step 1: record what is live

1. Find the commit that is live on production (the date of the last deploy is on the Functions
   page of the console), tag it and push the tag:

   ```bash
   git tag prod-before-2.0.0 <commit>
   ```

   ```bash
   git push origin prod-before-2.0.0
   ```

2. Save the live rules (Firestore, Rules, copy the text to a local file) and the list of live
   functions:

   ```bash
   firebase functions:list --project numer-60744
   ```

### Rolling back to the tag

A rollback deploys the tagged commit from a second checkout. It needs the env file, and a
build, because the tagged `firebase.json` has no build hook:

```bash
git worktree add ../numer-rollback prod-before-2.0.0
```

```bash
cp functions/.env.numer-60744 ../numer-rollback/functions/
```

```bash
(cd ../numer-rollback/functions && npm ci && npm run build)
```

Then deploy only what broke, by name, from `../numer-rollback`. Name only functions that
existed at the tag, and never `analyzeCourseAi`:

```bash
(cd ../numer-rollback && firebase deploy --only functions:<name>,functions:<name> --project numer-60744)
```

Naming the functions keeps the CLI from offering to delete the new ones. While the stage 1
rules are live, `onGroupMemberWrite` and `onUserProfileWrite` must stay.

### Step 1: env file, secrets and TTL policies (C-1 to C-3, D-4)

1. Create the production env file, without overwriting one you already have:

   ```bash
   cp -n functions/.env.example functions/.env.numer-60744
   ```

2. In it, check `MAIL_FROM` (your verified sending address) and `MAIL_PROVIDER=resend`, and
   set `ACCOUNT_EVENT_TARGETS=[]`, `AGG_INCREMENTAL=off`, `AGG_SHADOW_PERCENT=5` and
   `DELETE_REQUIRES_RECENT_AUTH=off`. Leave `APPCHECK_ENFORCED` empty. Set
   `GROUP_BLOCKED_WORDS` to the words that group names and descriptions may not contain:
   single words, comma-separated, each form listed
   ([group text filter](../INFRASTRUCTURE.md#group-text-filter)). While it is empty, group text
   is not filtered.
3. Set the secrets:

   ```bash
   openssl rand -base64 32 | firebase functions:secrets:set AUTH_CODE_SECRET --project numer-60744
   ```

   ```bash
   firebase functions:secrets:set MAIL_API_KEY --project numer-60744
   ```

   For each module run `openssl rand -hex 32` and paste the value at the prompt of its
   command. Do not pipe it: the newline would become part of the secret, and the module's copy
   would not match.

   ```bash
   firebase functions:secrets:set ACCOUNT_EVENTS_SECRET_CLAVIS --project numer-60744
   ```

   ```bash
   firebase functions:secrets:set ACCOUNT_EVENTS_SECRET_MUTO --project numer-60744
   ```

   ```bash
   firebase functions:secrets:set ACCOUNT_EVENTS_SECRET_EVENTS --project numer-60744
   ```

4. In the production Firestore console, open TTL and set the
   [manual TTL policies](../INFRASTRUCTURE.md#ttl-policies).
5. Send a delivery test (C-2) with `MAIL_API_KEY`, `MAIL_FROM` and `MAIL_PROVIDER` exported in
   the shell. Do not release until codes land in the university inbox.

   ```bash
   (cd functions && npm ci && npm run build && npm run mail:test -- --to <address> --template verify --locale en)
   ```

Rollback: nothing reads these until a deploy. Delete a TTL policy in the console (documents it
already removed stay removed), and remove an unused secret with
`firebase functions:secrets:destroy <name> --project numer-60744`.

### Step 2: index functions and backfills (B-3)

1. Deploy the two functions (the deploy builds them, with the dependencies installed in step
   1), answering yes to the retry policy question:

   ```bash
   firebase deploy --only functions:onGroupMemberWrite,functions:onUserProfileWrite --project numer-60744
   ```

2. With `GOOGLE_APPLICATION_CREDENTIALS` set, run each backfill with `--dry-run` and again
   without it:

   ```bash
   (cd functions && GCLOUD_PROJECT=numer-60744 FORCE_BACKFILL=1 node scripts/backfill_group_index.js --dry-run)
   ```

   ```bash
   (cd functions && GCLOUD_PROJECT=numer-60744 FORCE_BACKFILL=1 node scripts/backfill_public_profiles.js --dry-run)
   ```

3. Check in the console that `groupIndex` and `publicProfiles` are full.

Rollback: before step 3 only, delete the two functions. The collections they filled are unread
and can stay.

```bash
firebase functions:delete onGroupMemberWrite onUserProfileWrite --project numer-60744
```

### Step 3: rules stage 1, then 24 hours of watching (B-4)

```bash
firebase deploy --only firestore:rules --project numer-60744
```

Watch Firestore, Usage, "Denied" requests for 24 hours. A jump means an installed version is
being refused something.

Rollback: paste the rules you saved before step 1 into the console and publish.

### Step 4: indexes (C-6)

```bash
firebase deploy --only firestore:indexes --project numer-60744
```

If the CLI offers to delete indexes that are not in the file, answer no. Wait until the console
shows every index as enabled.

Rollback: an extra index changes nothing for installed versions. Delete a new one in the console
if you must.

### Step 5: all functions, aggregates in shadow (B-5, B-6)

Check that the env file still has `AGG_INCREMENTAL=off` and `AGG_SHADOW_PERCENT=5`, then:

```bash
firebase deploy --only functions --project numer-60744
```

Answer yes to deleting `getMemberSubjectStats` and `deleteGroup`, and to the retry policies
of six functions; a deploy without a terminal needs `--force` for those prompts. If the CLI
reports "Cloud Runtime Config is currently experiencing issues", nothing was deployed: wait a
few minutes and run the same command again (seen on staging on 2026-11-30).
This deploys `onStudySessionWrite` and `onCourseWrite` together, which they need.

Then count the records without an expiry, with `GOOGLE_APPLICATION_CREDENTIALS` set. A count
above zero means an earlier deploy wrote them: run the command again with `--apply`
([audit retention](../INFRASTRUCTURE.md#audit-retention)).

```bash
(cd functions && GCLOUD_PROJECT=numer-60744 node scripts/set_audit_expiry.js)
```

Deploy only once step 4 shows the indexes enabled: `onPushTokenWrite` queries the `fcmTokens`
index. A push token that two accounts already share is fixed at its owner's next token write
(the app writes it again at a start more than 7 days after the last write).

Rollback: [deploy the tag](#rolling-back-to-the-tag) for the functions that broke. If that
includes the two aggregate triggers, then delete the `courseBreakdown` documents
([aggregates](../INFRASTRUCTURE.md#aggregates)), with `GOOGLE_APPLICATION_CREDENTIALS` set.
Run it from the main checkout, because the tag does not have the script. It only counts:

```bash
(cd functions && npm ci && GCLOUD_PROJECT=numer-60744 node scripts/delete_course_breakdowns.js)
```

Then delete:

```bash
(cd functions && GCLOUD_PROJECT=numer-60744 node scripts/delete_course_breakdowns.js --apply)
```

### Step 5a: strip deleted sessions (H-04)

Older versions pushed a deleted session with its notes, course and seconds, which co-members
can read. With `GOOGLE_APPLICATION_CREDENTIALS` set, count first (it prints the project and
changes nothing):

```bash
(cd functions && GCLOUD_PROJECT=numer-60744 node scripts/strip_deleted_sessions.js)
```

Then strip, in pages of 300, keeping `updatedAt` so devices do not pull the tombstones again:

```bash
(cd functions && GCLOUD_PROJECT=numer-60744 node scripts/strip_deleted_sessions.js --apply)
```

Each stripped session runs `onStudySessionWrite` once; a deleted session counts for nothing
before or after, so aggregates do not change. A second run strips 0. Run it again in
[§6](#6-after-adoption), since older versions keep sending full tombstones
([B-12](USER_ACTIONS.md#b-12-strip-deleted-sessions-h-04)).

Rollback: none needed, the removed fields belonged to deleted sessions.

### Step 6: after 3 days, incremental aggregates on (B-6)

Search the function logs for `aggregate_shadow_mismatch`. With none, set `AGG_INCREMENTAL=on`
and deploy:

```bash
firebase deploy --only functions:onStudySessionWrite,functions:onCourseWrite --project numer-60744
```

Rollback: set `AGG_INCREMENTAL=off` and run the same command.

### Step 7: the flags document (B-8, D-2)

1. Firestore console: `config/app` with `minSupportedBuild: 0` (number) and `modules: {}`
   (map).
2. Give your account its roles, then sign out and in again in the app:

   ```bash
   (cd functions && GCLOUD_PROJECT=numer-60744 npm run roles:set -- --uid <your uid> --roles numer:admin,numer:editor)
   ```

Rollback: delete `config/app`; without it every module is off and no build is blocked. Remove
the roles by running the command with `--roles ""`.

## 4. Release 2.0.0

Every function from §3 must be live before the 2.0.0 build ships: without `joinPublicGroup`, a
2.0.0 build answers every public group join with `not-found`.

Steps 1 to 8 come before anything is submitted for review. Any of them failing stops the
release.

1. Register the production iOS app under the shipped bundle id (R-1), commit the new app id and
   push it. The Firebase iOS app production uses today carries a placeholder bundle id, so
   sign-up on iPhone cannot be trusted until this is done.
2. Check the production console. The email code functions require App Check unless
   `AUTH_ENFORCE_APPCHECK=off`, and it is on by default, so an incomplete registration breaks
   sign-up.
   - App Check (B-11 step 4): both production apps are registered, Android with Play Integrity
     and the SHA-256 of the Play app signing key (Play Console, App signing), iOS with App
     Attest, on the app from step 1.
   - Crashlytics (B-9 step 1): enabled for the Android app and the iOS app from step 1.
3. Check the privacy manifest. It must be valid, and the count must be 10, the Apple types of
   R-4. It is compiled into the build, so a change is a code task merged before the tag.

   ```bash
   plutil -lint ios/Runner/PrivacyInfo.xcprivacy
   ```

   ```bash
   grep -c "<key>NSPrivacyCollectedDataType</key>" ios/Runner/PrivacyInfo.xcprivacy
   ```

4. Tag the commit you build, which must show `version: 2.0.0+34`, and push the tag:

   ```bash
   git tag v2.0.0
   ```

   ```bash
   git push origin v2.0.0
   ```

5. Google sign-in is on in production ([A-1a](USER_ACTIONS.md)) and its new native files are
   saved. Switch to them:

   ```bash
   ./scripts/use_firebase_env.sh production
   ```

6. Build with the production keys. A release build without its key refuses to start.

   ```bash
   flutter build appbundle --dart-define=FIREBASE_ANDROID_API_KEY=<key>
   ```

   ```bash
   flutter build ios --dart-define=FIREBASE_IOS_API_KEY=<key>
   ```

7. Archive the iOS build in Xcode, upload it to TestFlight and the app bundle to the Play
   internal testing track, upload the iOS debug symbols (R-3), and test sign-up on both (R-2).
8. Prepare the review:
   - Back up, deploy and connect the Marketplace and Events backends: steps 1 to 4 of section 5
     for each, approval needed.
   - Complete [F-6](USER_ACTIONS.md#f-6-muto-before-app-review-p4-15) and the sign-off in
     [`APP_REVIEW.md`](../APP_REVIEW.md#sign-off), including the age-rating answers in both
     stores.
   - Allow-list the reviewer account and enter the review notes, which disclose the modules
     ([test account](../APP_REVIEW.md#test-account)).
   - Fill, approve and publish the privacy policy and the terms of use (G-3), then update App
     Privacy and Data safety, with the account deletion link (R-4).
9. Store listing for 2.0.0 (E-5); keep Firebase's link email templates on (C-5). Submit the
   builds you tested for review. Keep the module backends up and the reviewer allow-listed
   until both stores have approved, then remove the reviewer from the `allow` lists.
10. Release to both stores, as a staged rollout on Google Play and a phased release on the App
    Store; watch Crashlytics for a few days.

11. As soon as both stores offer 2.0.0 to everyone (Play rollout at 100%), close the account
    records, sessions and courses to others (owner's decision of 2026-12-29, no wait for
    adoption). Merge the branch `rules/owner-only`, save the live rules from the console, then
    `firebase deploy --only firestore:rules --project numer-60744`. In 1.0.3 the leaderboard then
    keeps old names and avatars, the member card does not load and a sign-up reports a false
    error. Rollback: publish the saved rules.
12. After every later release close the older versions (owner's decision of 2026-12-29): once the
    App Store offers the build to everyone set `minSupportedBuildIos` in `config/app` to its
    number, once Google Play does set `minSupportedBuildAndroid`. Never earlier, or people are
    locked out without an update to install. 1.0.3 has no such check and keeps working.

A store accepts a build number once. If an uploaded build needs a fix, raise it (`2.0.0+35`),
move on to a new tag and repeat from step 4; `minSupportedBuild: 33` in section 6 still holds.

Rollback: a store cannot take an installed version back.

- Google Play: Play Console, Production, the release, "Halt rollout".
- App Store: App Store Connect, the version, "Pause phased release". It pauses automatic
  updates only (30 days in total); a manual download still gets 2.0.0.
- Ship the fix as a new version with a higher build number, for example `2.0.1` with the next
  number.
- If sign-up fails with an App Check error, set `AUTH_ENFORCE_APPCHECK=off` in
  `functions/.env.numer-60744`, run
  `firebase deploy --only functions --project numer-60744`, and turn it back on once fixed.
- Undo the module work of step 8 with the rollback table in section 5.

## 5. Campus modules, one at a time

On production, in this order, the same as D-3: Gradus, Clavis, Muto, Events. Section 4 step 8
has already done steps 1 to 4 for Muto and Events, ahead of this order; check them and go on
from step 5. For each module:

1. Back up its database and copy the backup off the server (Gradus has none).
2. Set its production env file and redeploy its backend (D-3, F-3), approval needed. For
   Clavis, Muto and Events, `ACCOUNT_EVENTS_SECRET` is the value of its Firebase secret:

   ```bash
   firebase functions:secrets:access ACCOUNT_EVENTS_SECRET_<MODULE> --project numer-60744
   ```

3. Clavis, Muto and Events only: add it to `ACCOUNT_EVENT_TARGETS` and deploy functions (F-3).
   Gradus stores no data and is not a target.

   ```bash
   firebase deploy --only functions --project numer-60744
   ```

4. Set its production `baseUrl` (F-7) and add it to `config/app` with
   `enabled: true, rollout: 0, allow: ["<your uid>"]` (F-2).
5. On your phones: it opens for you and stays hidden for another account. For Clavis tap a
   booking notification, and for Events a reminder, in the foreground, in the background and
   from a cold start (P5-01a).

When Clavis, Muto and Events have passed, run the deletion drill (G-1). Then open each flag to
`rollout` 10, 50 and 100 (F-2), one module at a time. Gradus, which stores nothing, need not
wait for the drill. The `docs/APP_REVIEW.md` sign-off (F-6) was completed in section 4.

Rollback, per step:

| Step | Undo |
|---|---|
| Flag (F-2) | set `modules.<id>.enabled: false`. An app reads it at its next start, or on resume once an hour has passed since its last read |
| Base URL | restore the earlier value, or remove it; Clavis, Muto and Events are hidden without one |
| Account events target | close the flag first. Keep the target listed while the module holds user data, and fix the handler within 72 hours, after which an event is no longer retried |
| Backend | redeploy the previous tag with its previous env file (D-3); restore the backup only if the data is damaged |

## 6. After adoption

When at least 90% of active devices run 2.0.0:

1. C-7: rules stage 2, delete `email_index`, `DELETE_REQUIRES_RECENT_AUTH=on`,
   `minSupportedBuild: 33`. Stage 2 also closes the direct public join, the only path 1.0.3
   has; until then the daily join limit binds 2.0.0 and later only.
2. P5-04b is in 2.0.0, and section 4 step 11 closes what P5-04c and the first part of P1-08 named.
3. C-8: App Check, one callable at a time.
4. Run [step 5a](#step-5a-strip-deleted-sessions-h-04) once more, then narrow
   `validSessionTombstone` to the three tombstone keys ([data model](../INFRASTRUCTURE.md#data-model)).

Rollback:

| Step | Undo |
|---|---|
| Rules stage 2, P5-04c rules | paste the rules saved before that deploy into the console and publish |
| `email_index` deleted | rebuild it with the command in C-7 |
| `DELETE_REQUIRES_RECENT_AUTH` | set `off`, `firebase deploy --only functions --project numer-60744` |
| `minSupportedBuild` (C-7) | set it back to `0` in the console. A value above the newest build in the stores locks every install behind the update screen; that screen reads the document again every minute and on resume, so a corrected value frees it |
| App Check (C-8) | remove the callable's name from `APPCHECK_ENFORCED`, `firebase deploy --only functions --project numer-60744` |
