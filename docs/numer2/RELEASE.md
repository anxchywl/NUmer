# NUmer 2.0 release plan

Planned 2026-11-28. Local `main` holds phases 0 to 4 and most of phase 5, so the planned
releases 1.1.0 (phase 0) and 1.2.0 (sign-in by code) can no longer be cut from `main` without
release branches. This plan ships one app release, 2.0.0, and keeps the server steps in the
order `USER_ACTIONS.md` gives them. The step numbers there are the source of truth for the
commands; this file only fixes the order.

Nothing here starts until the owner has reviewed the finished app and the fixes from that
review are merged.

Every module stays hidden until its flag is opened (F-2), so 2.0.0 reaches users as the new
shell with sign-in by code, and the campus modules arrive later without an app update.

## 0. Push `main` to GitHub

About 50 local commits, at most 20 a day, so three days. Each day CI must be green except the
`size` job, which fails until the first baseline is recorded (P5-06). Record the baseline from
the first CI log before marking any check required (G-7).

## 1. Staging (`lendings-killer`)

1. `./scripts/deploy_staging.sh`: functions, rules, indexes, TTL policies (C-3, C-6).
2. Secrets on staging: `MAIL_API_KEY`, `AUTH_CODE_SECRET`, `ACCOUNT_EVENTS_SECRET` (C-1, C-3,
   D-4).
3. `config/app`: `modules` with all four modules `enabled: true, rollout: 0, allow: [your uid]`
   and each staging `baseUrl` (B-8, F-7).
4. Build the app with `APP_ENV=staging` on an Android phone and an iPhone.

## 2. Device check on staging (you)

One pass on both phones; anything that fails stops the release.

| Check | Source |
|---|---|
| Sign up with a code, wrong code five times, reset password | C-4 |
| Two-device sync | B-7 |
| Tabs, Settings behind the avatar, About, every confirm sheet and focus-mode sheet | B-2, E-1, E-4 |
| Notification taps: foreground, background, cold start, for a timer, a nudge, a Clavis booking, an Events reminder | P5-01a |
| Each module opens with the flag on for you, and stays hidden for another account | F-2 |
| Delete a test account; run the deletion drill | C-6, G-1 |
| Startup time and download size on the reference phone | B-9 |

## 3. Production server (`numer-60744`), in this order

1. B-0: delete `analyzeCourseAi`.
2. B-3: membership index and public profiles, then both backfills.
3. B-4: rules stage 1; watch denied requests for 24 hours.
4. B-5: callable hardening and the TTL policies.
5. C-1 to C-3: email domain, delivery test to `nu.edu.kz`, secrets, TTL policies. Do not
   release until codes land in the university inbox.
6. B-6 with G-4 step 1: aggregates in shadow mode for 3 days, then on. Deploy
   `onStudySessionWrite` and `onCourseWrite` together.
7. C-6: deletion indexes before the functions.
8. B-8: `config/app` with `minSupportedBuild: 0` and every module off.

Old installed versions keep working through all of this: stage 1 rules and the link emails
(C-5) are built for them.

## 4. Release 2.0.0

1. Bump `pubspec.yaml` to `2.0.0+33` (a task for the orchestrator, after your go).
2. Store listing for 2.0.0 (E-5); keep Firebase's link email templates on (C-5).
3. Release to both stores with a staged rollout; watch Crashlytics for a few days.

## 5. Campus modules, one at a time

For each module, in the order Gradus, Clavis, Events, Muto:
1. Back up its database, set its secrets, redeploy its backend (D-3, F-3), approval needed.
2. Add it to `ACCOUNT_EVENT_TARGETS`, deploy functions (F-3).
3. Set its production `baseUrl` (F-7), then open its flag in three steps (F-2).
4. Muto only: fill and sign off `docs/APP_REVIEW.md` (F-6) before its flag leaves `allow`.

## 6. After adoption

When at least 90% of active devices run 2.0.0:
1. C-7: rules stage 2, `minSupportedBuild`, delete `email_index`.
2. P5-04b in the next app release, then P5-04c and its rules (G-4).
3. C-8: App Check, one callable at a time.
