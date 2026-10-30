# Widgets on the phone's home screen

Plan of 2026-12-27, from reading this repository and the platform documentation. Nothing is built
yet. The widgets inside the app are in [DESIGN.md section 4.1](../DESIGN.md).

## What can be promised

| Widget | While the app is closed |
|--------|-------------------------|
| Today, Habits, Upcoming, Study week, GPA | right for everything done on this phone, also after midnight. Edits from another device arrive when the app next syncs |
| Study group | changes with every member. Shows its age first, stage 4 refreshes it, aiming at 30 to 60 minutes |
| Marketplace | shows its age, hides offers older than a day. A tap loads the real listing |

No app can refresh at will. iOS gives a widget that is often looked at
[about 40 to 70 reloads a day](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date),
Android repeats at most [every 30 minutes](https://developer.android.com/develop/ui/views/appwidgets/advanced).
Reloads asked for by the open app do not count on iOS. A running timer and the change of day need
none: both systems count time themselves.

## Decisions

| Subject | Decision | Why |
|---------|----------|-----|
| Drawing | native: SwiftUI in the existing extension, Jetpack Glance 1.2 on Android | a picture drawn by Flutter turns into [a white block in the tinted and clear modes](https://developer.apple.com/documentation/widgetkit/optimizing-your-widget-for-accented-rendering-mode-and-liquid-glass) and has no live timer, large text or screen reader. Small pictures only for rings and heat maps on Android |
| Data | Dart writes one finished JSON file per widget kind, native code only draws it | the rules for habits, streaks and weeks stay in one place, Hive is never opened twice |
| Bridge | a small channel of our own instead of `home_widget` | that package is still 0.x with breaking releases and brings background Dart, which could damage Hive |
| Tap on a habit | a queue of "set done", applied by the app through `HabitService` | safe to repeat. Other devices see it once the app has run |
| iOS version | 17 and later, the Live Activity stays at 16.1 | [buttons need 17](https://developer.apple.com/documentation/widgetkit/adding-interactivity-to-widgets-and-live-activities) |
| Server access | none from a widget | sign-in tokens stay with `ModuleSession` |

Widgets cannot be swiped on iOS, so Marketplace shows one offer there.

## The snapshot

`{v, kind, uid, generation, writtenAt, dataAt, tz, locale, weekStart, accent, expiresAt, data}`

- Habits hold the next 14 days, computed by Dart. Today, Study week and Upcoming hold days and
  times, native code only picks the current one. After 14 days it says "Open the app".
- A session ends after 3 hours at the latest, as in the app.
- Written 1 s after a change and when the app leaves the screen, only for kinds that are on the
  phone and only when the content changed.
- `lib/core/` gets the files and the channel, `lib/app/` the publisher that reuses the builders of
  the Home widgets. `AppState` stays as it is.
- Sign-out, account deletion and another account clear snapshots, queue and pictures at once, before
  any slow sync. A late write of the old account is refused by `generation`, a queued tap by `uid`.
- No token, email or seller contact is stored. GPA, group and habit names are hidden while the phone
  is locked, GPA and group are not offered for the lock screen.

## Stages

Each stage ends in something usable and is checked on real phones.

| Stage | Content | Done when |
|-------|---------|-----------|
| 0 | iOS and Android trial: one empty widget each, download size measured, R8 decided | the size fits or a new budget is agreed |
| 1 | snapshot, clearing, links into the app, then Today, Study week and Upcoming in three sizes, light, dark, tinted, three languages | right after midnight, a zone change, a restart and a sign-out with the app closed |
| 2 | Habits with checking from the widget, GPA | double taps, a deleted habit, a newer edit elsewhere and another account's queue change nothing wrong |
| 3 | adding from the app: the Add widget sheet gets "Add to phone" (Android asks the system, iOS shows how), previews in the system gallery, small lock screen widgets on iOS | |
| 4 | Study group and Marketplace, with their age. For the group a function that sums up changed groups every 30 minutes and wakes the phones that show it, without data in the message | the owner accepts the cost |

Stage 4 is estimated at 64,000 reads and 12,000 writes a day for 2,000 active students. The
[free quota](https://firebase.google.com/docs/firestore/pricing) is 50,000 reads and 20,000 writes.

Stages 1 and 2 can be split once the snapshot format is fixed: one session for Dart, one for Swift,
one for Kotlin. They share no files.

## What only the owner can do

1. Before stage 1: [register an App Group](https://developer.apple.com/help/account/identifiers/register-an-app-group)
   in the Apple developer portal, give it to both app ids and make both profiles again. The
   simulator does not need it to start.
2. Stage 4: agree to the cost and deploy the function.

## Risks

| Risk | Answer |
|------|--------|
| Glance and Compose may not fit the 1 MB budget of [PERFORMANCE.md](../PERFORMANCE.md), R8 is off | measured in stage 0 before anything else |
| [Samsung](https://dontkillmyapp.com/samsung) and [Xiaomi](https://dontkillmyapp.com/xiaomi) stop apps in the background | days are stored ahead, the widget does not need the app to run |
| iOS stops background messages after the app is swiped away | the age is shown |
| Swift and Kotlin drawings drift from the app | texts come ready from Dart, pictures of all sizes are compared in review |
| CI has no macOS machine | Dart tests for snapshot and queue in CI, Swift tests on this Mac until a macOS job exists |
