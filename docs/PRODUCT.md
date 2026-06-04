# Product

**NUmer** is a collaborative study-group and personal-productivity app for students. It
combines focus timers, habit tracking, course/goal management, and social study groups with
leaderboards into one offline-first dashboard, localized in English,
Russian, and Kazakh.

**Who it's for:** students building structured study routines, and study-group leaders who
want friendly, leaderboard-driven competition.

Each capability below maps to a feature folder under `lib/features/` (see
[AGENTS.md](../AGENTS.md) for the code layout). This file is the single source of truth for
*what the app does*; it deliberately avoids implementation detail (that lives in
[INFRASTRUCTURE.md](INFRASTRUCTURE.md)).

## Navigation
The bottom tabs are Home, Habits, Study, Groups and, only while a campus module is visible
to the user, Campus. Settings is not a tab: it
opens from the user's avatar in the header of every tab. Screens opened from a tab cover the
tab bar.

## Capabilities

### Onboarding & profile — `auth`, `account`
Sign-up/sign-in with email verification and password reset by a 6-digit code, guided onboarding, and a
profile (avatar, name, major, study goals, accent color, preferred language).

### Settings — `account`
Account details with sync now and sign out, the profile, appearance and accent color,
language, display options, notifications, feature switches (such as quick notes and the
Eisenhower matrix), calendar export, About (privacy policy, support contact and app
version) and account deletion. The Notifications section controls live study session
controls, nudges from groups, and campus notifications for piano room bookings and
followed events. Campus reminders default to on for each account on this device.
Turning them off cancels scheduled campus notifications and keeps the items in Upcoming.
Turning them on applies to reminders set afterward. Session completion and goal
notifications stay on.

### Courses & goals — `courses`
Create courses with weekly study-hour goals, credits, experience levels, and custom order.
The course list lives on the Study tab, where courses are reordered, swiped to delete and
given goals.

### Focus timers & sessions — `sessions`
Three timer modes — count-up **stopwatch**, count-down **timer**, and **Pomodoro** (work +
short/long breaks with break pings), opened from a course row on the Study tab or from the
study button on Home. There is no separate timer or alarm screen. Sessions auto-save. A
running session shows a bar on Home and Study, and a live iOS Live Activity / lock-screen
recording notification with elapsed time.

### Habit tracker — `habits`
Custom habits with frequency rules (daily, weekly, specific days), swipe-to-complete
interactions, categories, archiving, an Eisenhower prioritization view, and
streak heatmaps/calendars. The tab switches between Progress and My habits; its header
opens the archive and the calendar.

### Connections — `connections` *(planned, currently hidden)*
Log touchpoints with classmates/friends: interaction dates, notes, custom tags, birthdays,
and follow-up reminders (e.g. nudge after 30 days without contact). The feature is fully
built under `lib/features/connections/` but intentionally not yet exposed in the app's
navigation — see the marker in `lib/app/shell/shell_tabs.dart`.

### Study groups & leaderboards — `groups`
Create/join public or private groups (private groups use secure join codes). Live
leaderboards compare study duration (today / 7-day / monthly) with real-time aggregates,
plus per-member subject breakdowns. Members can **nudge** each other with motivational push
notifications, phrased in the recipient's preferred language.

### AI insights — `ai_analysis`
Paused. The Course analysis row on the Study tab, shown once a course exists, opens a screen
saying it is coming soon.

### Study — `study`
The study tab: the running session, the course list with its timer sheet and the add-course
action in the header, then rows for Statistics, History, Course analysis and any study
modules visible to the user.

### GPA — `gradus`
A study module behind its flag: grades by semester with semester and cumulative GPA, kept
with the user's own courses and usable offline. It lists the courses that have a grade. A
course added there becomes a NUmer course without a timetable, hidden from leaderboards, and
removing it there keeps the course. Syllabus import appears once a module backend is
configured.

### Campus — `campus`
Lists the campus modules visible to the user; hidden while there are none. More than eight
modules add a search over their names and descriptions.

### Events — `events`
A campus module behind its flag, visible once its backend is configured. Students can browse
events, submit and review requests, and optionally link Telegram from the module menu.
Coordinators can also review requests and see analytics. An event reminder appears in Home's
Upcoming. With campus reminders on, a local notification is scheduled one hour before
the start if that time is still ahead.

### Marketplace — `muto`
A campus module behind its flag, visible once its backend is configured. Students can browse
listings, save favorites and manage their own listings. Seller contact details are available
to accounts with a verified university email. Students can block sellers or report listings.

### Piano room — `clavis`
A campus module behind its flag, shown once its backend address is configured: the practice
room's weekly schedule, booking and release. It needs a connection and says so when there is
none. A booking made here appears in Home's Upcoming section. With campus reminders on,
a local notification is scheduled 30 minutes before the start if that time is still ahead.
Releasing the booking removes its Upcoming item and cancels the notification. Bookings
made elsewhere do not appear there.

### Statistics — `stats`
Charts, calendars, and heatmaps visualizing study time and progress, opened from the Study
tab. Habit reports download as `.csv` or `.xlsx` (Excel).

### History & export — `history`
Browse past sessions, from the Study tab or from a day in Statistics. Sessions export to
`.ics` (calendar) from Settings.

### Home dashboard — `home`
The landing tab is the today screen: the study streak, a sync line shown only when offline
or after a failed sync, the running session, and a Today block with the time studied (with
the daily goal when goal bars are on) and the habits done today. One button continues the
last used course, picks a course to start, or adds the first one; it is hidden while a
session runs. The Today rows open the Study and Habits tabs, and the habits row is hidden
when no habit is due today. Pulling down syncs and refreshes the news.
An Upcoming section lists the next three bookings and reminders kept on this device; it is
hidden while there are none, and a row opens its module when that module is visible.
Upcoming and its reminders show device-local time, while the piano room shows Almaty time. The News section below shows the
first five news items.

### News — `news`
Announcements and upcoming campus events, pinned announcements first: five on Home and up to
30 on the News screen behind "All". An announcement opens its text and optional link. An
event opens in Events when the module is visible, or shows its date, time and place in News.
The last news read stays on the device, so it shows at once
and offline, with its age when a refresh fails. With nothing cached, News shows
placeholder rows while loading, a retry action after a failure, and a refresh action when
there is no news.

## Cross-cutting product traits
- **Loading and confirmation:** lists such as news, history and groups show placeholder rows
  while they load, a busy button shows only a spinner, and deleting a course, habit,
  session or group, or leaving a group, asks first.
- **Focus mode:** while the keyboard is up, a sheet or dialog with a text field keeps only
  the field being typed in and one button, Done or the form's own action.
- **Offline-first:** study tools and cached news are available without a connection. Study
  groups, Events, Marketplace and the piano room need a connection to load current data.
- **Localized:** every user-facing string is available in English, Russian, and Kazakh.
- **Notifications:** local reminders, recording notifications, and FCM push nudges. Tapping
  one opens its screen: study notifications open Study, nudges open Groups, and a piano or
  event reminder opens that module or event.
- **Update required:** a build older than the supported minimum shows only a screen that
  links to its store page.

## Platforms
iOS, Android, and macOS. Live on the [App Store](https://apps.apple.com/kz/app/numer-app/id6759787785)
and [Google Play](https://play.google.com/store/apps/details?id=app.anx.numer) (version 1.0.3).
