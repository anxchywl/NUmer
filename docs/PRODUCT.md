# Product

**NUmer** is a campus app for students, in English, Russian and Kazakh. It combines study
timers, courses and goals, a habit tracker and study groups with leaderboards, and hosts
campus modules (GPA, events, a marketplace, piano room booking) behind one NUmer account.
Study tools work offline. It runs on iOS, Android and macOS and is on the
[App Store](https://apps.apple.com/kz/app/numer-app/id6759787785) and
[Google Play](https://play.google.com/store/apps/details?id=app.anx.numer).

This file owns *what the app does*; how it runs is in [INFRASTRUCTURE.md](INFRASTRUCTURE.md)
and how it looks is in [DESIGN.md](DESIGN.md). It describes the current code. The stores still
carry version 1.0.3, so what is described here reaches users only after the next release and
the server deploys that go with it ([status](numer2/STATUS.md),
[release plan](numer2/RELEASE.md)). Modules stay off until their flags are opened.

## Navigation

- Five tabs: **Home, Habits, Study, Groups, Campus**. Campus appears only while at least one
  campus module is visible to the user, so otherwise there are four.
- The settings choose which tabs stand in the bar, from three to five, and in what order. The first
  one opens at the start. The choice is kept on the device. A Home widget, an invite or a notification
  still opens a tab that is not in the bar.
- **Settings** is not a tab. It opens from the user's avatar in the header of every tab.
- A **module** is a row on Study or a panel on Campus that opens a screen above the tab bar. Events,
  Marketplace, Piano room, Classrooms and Schedule can also be chosen as tabs in the settings; until then they are hidden there. GPA is part of Study and of every course. It is shown
  when switched on for you; a module that needs a server also stays hidden until its address
  is configured. None loads before it is opened.
- Screens opened from a tab cover the tab bar. All of them close when the account changes.
- Every start shows a tide in the accent that leaves the liquid N of the icon while the app loads,
  then Home. The first start of a new account, right after its profile setup, plays it slower. Any other first screen, such as sign-in, appears without waiting for it.
- A build older than the supported minimum shows only a screen that links to its store page.
- **Connections** (`connections`), a private log of contacts with classmates and friends, is
  built but has no entry point.

## Home

### Widgets — `home`

- The header shows the date, the weekday and the daily streak. Opening NUmer while signed in
  counts the local day, even offline. A new day also counts if the app is still in front at
  midnight. Days with saved study sessions still count, and a missed day starts the streak over.
  Stars fly around the avatar on every tab and in Settings, and the badge carries the count.
  Both get richer at 3, 7, 14, 30, 50, 100, 200 and 365 days, and Settings, "Streak levels", shows
  them all. The longest streak of 7, 30, 100 and 365 days each give a character for the profile that
  stays after a missed day. The first opening of a day shows the
  streak large for a moment. A sync line appears when offline or after a failed sync. A running
  session shows its bar.
- Below it is a grid of widgets: today's study, habits, upcoming, this week, study group,
  GPA and Marketplace, each in three sizes. A new account starts with the first four. GPA and
  Marketplace are there only while their module is visible, Upcoming while Events or Piano room is,
  or while it still holds something.
- Today with its goal and this week count the courses of the current semester, as Statistics does.
- The Marketplace widget is a loose pile of price tags with the newest listings of others. A swipe
  to the right saves a listing, one to the left hides it from the widget on this device for 30 days; a tap
  opens it. The medium and the large one count both. A listing that could not be saved comes back.
- Holding a widget changes its size, removes it or moves it. "Edit Home" does the same for all of
  them and adds new ones from a sheet. A widget can be on Home more than once.
- The layout is kept per account on this device and does not sync.
- Pulling down syncs.
- After the launch picture on a new account, a guided tour opens Home, Habits, Study,
  Groups and, as far as the account has them, Events, Marketplace, Piano room,
  Classrooms and Schedule, and at the end the settings. The screens use sample data with the courses of a first year and the picture of the account. The tour moves a widget on Home, changes its size and adds another one, fills a habit ring,
  opens a member of the group with their time per course, opens a listing on the ways to write
  to its seller, books a piano hour, turns Classrooms to the whole day, tries two accents in the settings and shows how to change sections and choose another week in
  the schedule builder. "App tour" in Settings plays it again.
- Arrows and swipes go back and forward. Tapping the highlighted area advances the example.
  Finish returns to Home from any stop. The app remembers a finished tour on this device
  per account. Closing the app, switching accounts or opening a tapped notification leaves
  it due for the next eligible start. A running session also puts it off. Other startup
  prompts wait for the tour to finish.

### Upcoming

The next piano bookings and events you go to, kept on this device: the first alone in the small
widget, with the one after it in the medium one, and more of them in the large one. "Nothing planned"
stands there while there are none, and a tap then opens Events, or Piano room without
it. A row opens its module when that module is visible, and an event opens itself. Times are
device-local, while the piano room itself shows Almaty time. A booking made outside this device
appears once the piano room has loaded its week here. An answer to an event made outside this
device does not appear. While Events is open, an event that moved gets its new time and title, and
one that was cancelled or taken down says "Cancelled" until its start and reminds no more.

### News — `news`

Hidden for now: nothing in the app opens it or loads it. When shown:

- Announcements from editors and approved upcoming events: pinned announcements first (at most
  two), then newest first. Ended events drop out. Everyone signed in sees the same list.
- The News screen lists up to 30.
- An announcement opens its text and optional link. An event opens in Events when that module
  is visible, otherwise News shows its date, time and place.
- Editors publish and retract announcements through the server; the app has no publishing
  screen. Announcements carry English, Russian and Kazakh text, event text is shown as written.
- The last list read stays on the device and shows at once, with its age when a refresh fails.

## Habits

### Habit tracker — `habits`

The tab is one screen: a strip of days, and under it the habits due on the chosen day. A habit is
yes or no, a count or a time, with a goal of at least, at most or exactly an amount. It repeats
every day, on chosen days of a week, month or year, a number of times per period, or in a cycle
of work and rest days, between a start date and an optional end date. A month shorter than its
goal is met by every day of it. A yes or no or time habit can follow courses, so studying them
counts for it.

- The ring marks a habit or opens its amounts. A swipe to the right finishes it, one to the left
  takes it back. Days to come take no marks.
- A goal of "exactly" is met or not: a swipe to the left or a tap on a met day takes all of it back.
- A goal of "at most" is a limit. A day that is due and holds nothing keeps it, from the start of
  the habit on: it counts for the run at once and shows as done once the day is over. A day may go
  over the limit and is then not kept. Nothing fills it up by itself: a swipe to the right adds one,
  or five minutes, and a tap in the calendar opens the amount. It stays listed on every day it is due.
- A tap opens the habit with its day and week. The pen turns that sheet into the edit form, which also
  deletes.
- A held habit offers edit and delete. Holding on, or dragging it, edits the list: every
  habit shows, moves by dragging and can be removed, and habits that an older
  version archived are listed below with Restore. Those also show when there is no other. On a day with nothing due, holding
  the empty page edits the list.
- Time studied in a connected course stays counted, whatever total is set. Connecting a course counts
  what was already studied in it today. It counts for the day it
  was studied on, and a session over midnight gives each day its part. Deleting a session takes back
  the mark it made, never one made by hand.
- Deleting a habit asks first and cannot be taken back. A new habit that is not due today says its
  first day.
- A habit is created in steps: name and category, tracking, frequency, dates. A category of one's
  own takes any colour and is there on every device. Names take letters, digits and ordinary
  punctuation, no emoji. The kind of goal is chosen in the edit form.
- Everything about a habit can be edited later. An edit counts from today, and earlier days keep
  the goal and the schedule they had. When today is already logged, another way to track or
  another frequency starts tomorrow, and the form says so.
- The start and the end stay the same days in another time zone. A habit made before 2.0.0 gets this
  with its next edit.
- No logged day falls outside the start and end dates. A habit that was over and begins again does
  not miss the days between. The streak goes on when days turn into weeks or back.
- A cycle of work and rest days can no longer be made, one made before keeps running until
  another frequency is chosen.
- The calendar in the header shows the done days of one habit by month, and marks any earlier
  day. Its line says how many of the asked days were done, and only the days in a month that asked for
  a number of days per period.

A habit deleted on one device disappears on the others. A habit that 1.0.3 deleted is gone from
the server only, so a device that still shows it brings it back when it is edited there.

## Study

The Study tab — `study` — holds the running session, the GPA of the semester and the course list,
with Statistics and an add-course action in the header. GPA appears once there is
something to show. The title names the semester; tapping it opens a line of all semesters,
where one is added or removed, and another one shows its GPA and courses. Removing a semester also
deletes its courses with their grades and study time. A course added while a semester is shown
belongs to it. Other visible study modules are rows at the bottom.

A course opens as a pop-up with its timer and its grades. A new one asks which of the two to start
with, and the other stays one tap away. A course with a final grade is
completed: it takes no timer, no added time and no part of the daily goal until the grade is
removed. Its past sessions stay. A final grade that was chosen wins over the marks, which stay
listed below it, and no later mark changes it. Without one, assignments that all have a score and
together weigh 100% give the final grade, and only taking a score back opens the course again.
Until then the letter of marked work does not complete a course. The
pop-up also edits the course, moves it to another semester with its time and grades, and deletes it, except while it is running, and closes by itself
when the course is deleted on another device.

While GPA is visible, the list leaves out courses of another semester than the current one.
The title leads to them. A course without a semester counts to the current one, and stays there
when a new semester is added. The current semester is the newest one with courses that
has begun by the calendar, and the newest of all while none has begun.

### Courses and goals — `courses`

Courses with a colour, credits, weekly study-hour goal and custom order.
Courses are reordered, swiped to delete and given goals here. A course can be hidden from
leaderboards; see [Who can see what](#who-can-see-what) for what hiding covers.

### Timers and sessions — `sessions`

- Three modes: stopwatch, countdown timer, and Pomodoro with work and break pings, started
  from the pop-up of the course. A Pomodoro stops by itself after four rounds and the long break
  of 15 minutes.
- Sessions save automatically; a stopwatch stops itself after three hours. A session ends by itself
  whichever tab is first or hidden. None is saved longer than three hours, and a timer or a
  round not longer than planned, however late it is stopped.
- Time counts for the day it was studied on, also when the session is closed on a later day.
- A running session shows a bar on Home and Study, plus an iOS Live Activity or a recording
  notification with elapsed time. A Live Activity whose end passes while the app sleeps says
  that it ended instead of a stopped clock.

### Statistics — `stats`

Study time by week, month or year: the total against the period before, bars and time per
course. It opens from the header of Study and counts only the courses of the semester shown there. A touched column shows the time and the courses of that
day, or of that month in a year.

Shared statistics count a session only from its own day, at most 24 hours a day and the newest
2,000 sessions of the last 35 days. A session that spans midnight counts whole on the day it
started in shared statistics and the calendar, and is split at midnight in the statistics bars.
Shared statistics place all 35 days with the time zone offset the device has now, so in a zone
with daylight saving time a session near midnight on the far side of a clock change can count on
the neighbouring day.

### History and export — `history`

Past sessions of the same semester, opened from Statistics. Sessions can be added by
hand or deleted. Notes from earlier versions stay stored with their sessions and are not shown. Adding is gone once every course of the semester is completed. A session whose
course is missing is listed in the current semester and counts in its statistics. Sessions export to an `.ics` calendar file from Settings.

### Course analysis — `ai_analysis`

Paused and without an entry point. Its screen says "coming soon". No session data is sent to an
AI model.

### GPA — `gradus`

Part of Study and of every course, shown when switched on for you.

- Semesters and courses with credits, assignments, weights and scores, and a letter grade on
  the NU scale; semester and cumulative GPA.
- Assignments, their scores and the final grade are set in the pop-up of the course. Each one is
  saved at once, and together they never weigh more than 100%.
- Grades are kept on the device, sync to the user's own account and work offline.
- **Syllabus import** appears once a module server is configured. The chosen PDF or Word file
  goes to that server, which extracts its text and has a third-party model read it. A notice says so
  before a file is chosen. The assignments found are shown for correction and nothing is saved until
  the user saves. Scans without text cannot be read. One account can import 10 files a day.

## Groups

### Study groups and leaderboards — `groups`

- Students create, search and join **public** groups, at most 10 a day, or join **private** ones
  by an invite link. The search takes the start of any word of a name, in capitals or not. With a
  group already, both ways stand on its settings page, and the tab shows the new group first with
  the others under it.
  A group has an owner, admins and members; admins manage it, and leaving or deleting a group
  asks first. An owner can leave too: a random admin, or without one a random member, becomes the
  owner. A group nobody is left in is deleted.
- **Owner:** makes members admins and takes it back, gives the group to another member and stays an
  admin, and decides whether admins can edit the group, whether members can invite into a private
  one and whether nudges are on. Admins edit and nudges are on until the owner changes it.
- **Invite links:** admins share the link of a private group, members too once the owner allows it, any
  member that of a public one. Taking that back replaces the link.
  Opening it shows the group's name, description and member count before joining, and what
  members will see. A private link works for 1, 7 or 30 days or until it is replaced, and
  removing a member replaces it. An invite opened while signed out waits for the sign-in. A link
  can also be pasted into the group search.
- Versions before 2.0.0 join a private group by its older code only, until its link is replaced.
- **Leaderboards** compare study time for today, this week (from Monday) and this month. Hidden
  courses are left out. The first three stand on a podium with a gold cup over the first place,
  the others follow in rows. A green light around a podium circle, or a green dot in a row,
  shows who is studying now. Members with equal time keep one order, with the user first.
  Until the server has counted a new member, their own place there and in the Home widget shows
  the time stored on the phone. The others see them after their next session.
- **Member stats:** tapping a member shows their avatar, major, study goal, contact if they
  filled it in, and time per course for the chosen period, without hidden courses.
  When they cannot be read and none are stored, the sheet offers to try again.
- **Nudges:** a member can send another a push message in the language the recipient's app was last opened in, at most one
  per person per hour and 30 a day. A finger that cannot be
  used says why when it is tapped. Recipients can turn nudges off in Settings. Signing out removes
  the phone's push token, and a token stays only with the account that registered it last.
- A group name or description with a word on the operator's list is replaced by the server
  shortly after it is saved: it returns to its earlier text, or the name becomes "Group" and
  the description is emptied. Complaints go to the support address in Settings, About.

## Campus

### Campus tab — `campus`

Shows the visible campus modules as panels, each with its screen as you last saw it (a sample before
the first time), and a place for
what comes next. The pictures stay on the device and are removed when you sign out. With more than eight, a search over module names and
descriptions appears. There is no search across module content.

### Events — `events`

Shown when switched on for you.

- See approved events day by day, pick a day of the next two weeks, search by name, club or
  place, narrow by category, look at past ones, open the details and the registration page.
- Answer "I'm going" in the details of an event: it appears in Upcoming and under the Going
  filter in the header, which keeps past events for a year. While campus reminders are on, such
  an event reminds three times with a local notification: at 18:00 the evening before, at 9:00 that morning when the start is two hours
  away or more, and an hour before. Times already past are left out. The answers are one list with
  the favourites of the Telegram app: they work offline and reach the server with the next connection.
- Submit an event in three steps and follow it in My events through moderation. An unfinished
  form is kept on the device and can be started over. Your event can be edited and sent again,
  deleted, and an approved one shows its analytics.
- Holders of the events administrator role also review requests and see analytics.
- Link Telegram from My events or Settings and confirm in the bot, or start in the bot and
  confirm the name in NUmer. Neither direction needs a password or a typed code. Both accounts
  then share events, the Going list and requests. Unlink in NUmer or the bot.
- With a linked account the person chooses who reminds of events, NUmer (the default) or Telegram,
  never both. The bot tells about a moved or cancelled event they go to either way.
- Moderators with a linked account also get requests in the bot and can decide there.
- Registration, reviews and friends belong to the Telegram app, not to NUmer.

### Marketplace — `muto`

Shown when switched on for you.

- Listings for sale, swap or free, with up to six photos, in KZT or USD, in a grid of photos.
  Browse, search, filter, save and manage your own listings. A listing is public for 30 days and
  can be relisted.
- A new listing is made in one pop-up. It asks for a contact only while buyers have no way
  to reach the seller, and only for what is not saved yet.
- Contacts live in Settings, Marketplace: a Telegram name, one phone number with switches for
  WhatsApp and calls, and the university email. A phone or email is shown to buyers only when
  switched on. The row says which ways are open, as last seen on this device.
- Publishing and seeing a seller's contact details need a verified university email. Contact
  happens outside the app; there are no payments or in-app messages.
- The community rules must be accepted before the first listing after signing in on a device.
- A student can report a listing or block a seller. Blocked sellers and the community rules are in
  Settings, Marketplace.
- Marketplace administrators get a reports icon in the header, where they hide listings, suspend sellers or
  dismiss reports. Listing text is checked against an operator's word list, which filters
  nothing while it is empty.

### Piano room — `clavis`

Shown when switched on for you.

- The practice room's week in Almaty time on one screen, hourly slots from 09:00 to 22:00, for
  this week and the next. Free hours are picked by a tap, up to what is left of the weekly limit
  (normally two), and booked together within the weekly booking window. When one of two hours was
  just taken by someone else, the other one is still booked. A tap on your own hour releases it
  until ten minutes before the start.
- A bell in the upper right corner reminds you every Sunday at 20:55 Almaty time that booking for
  the next week opens in five minutes, until you turn it off. Turning it on also turns campus reminders on.
- A booking appears in Upcoming. With campus reminders on, local notifications are scheduled
  for 18:00 the evening before and 30 minutes before the start, if those times are still ahead. Releasing the booking removes its
  Upcoming item and cancels them. Every loaded week puts right the bookings of that week: a missing
  one is added with its reminders, a freed one goes. This covers a lost answer, a new phone and a
  new sign-in.
- Attendance and weekly limits are managed by operators on the server; there is no operator
  screen. The room access list is not checked.

### Classrooms — `rooms`

Shown when switched on for you.

- Opens on the block you looked at last and lists its rooms: first those without a class now
  and until when, the ones students can book ahead of the others, then those with a class and when it
  ends. Green text means no class and red a class, and the words say the same. While the timetable is
  over three days old the text has no colour.
- All 112 rooms of the booking portal are listed. Those the timetable does not name are listed
  apart, because only the portal knows when they are free.
- The calendar in the header shows the whole day of a block, and any other day of the term.
- A tap on a room shows the hours of the day without classes that are left and a link to the
  university's portal, which opens in the browser. Whether a room is booked shows only there, and the
  booking is made there.
- "Library" leads to the study rooms for one person and for a group on the library's site.
- The times come from the registrar's timetable. The screen says "no classes" and never "free",
  because bookings are not visible. On a day off every room is listed under the date
  classes begin again, and during exams, when the timetable does not tell which rooms are taken, the
  screen says so.

### Schedule — `schedule`

Shown when switched on for you. It has nothing to do with the courses in Study.

- Opens on the whole week: every class at its hours with its room, and a line at the present minute.
  A swipe turns the week. On a weekend without classes it opens on the week to come.
- The semester chooser stays above the week and goes while you build. Schedule starts on the current semester
  or the next one between semesters. When only past semesters are available, choose one.
  A past semester opens on its last week of classes and is edited like any other.
- Before the term it opens on the first week of classes. A break has no classes, and during exams the
  screen says so, because the timetable does not hold their dates.
- A tap on a class shows its time, room, section and teacher, what the course asks for, course by
  course with the grade, and who registers first.
- The pencil turns the page into the builder in place, and the back arrow turns it back. You find courses in the university's timetable, by code, title or teacher,
  and the app puts together the best week without overlaps, one where every class has seats if there is any,
  then the one with the fewest days and the fewest hours between classes.
- A tap on a class in the builder shows its other times right on the week. A tap on one moves the
  class there and it stays there. The cross beside its parts takes the course out of the week.
- Classes without seats are marked, never hidden. The server reads seats every 15 minutes while students
  register and five times a day otherwise. Their hour stands beside them while a class is moved.
- If courses cannot fit together, the builder names the pair that overlaps. The check saves edits.
- A semester can hold any number of schedules. They stand in the line of semesters as "Spring ’27",
  "Spring ’27 (2)" and so on. The plus asks for a name and a semester,
  copies the displayed week and opens the copy in the builder. The device remembers the chosen
  schedule of each semester. Tap the name in the builder, or hold it in the line, to rename or delete
  a schedule. The numbers of the unnamed ones close the gap.
- A chosen section or course that left the timetable is named with "Choose again". A course that is
  gone waits in the list of courses until it comes back or you remove it.
- When the time or the room of a chosen class changed, a line names the course. A tap shows what it was and
  what it is now, and then the line goes for that schedule. It is told in Schedule, there is no notification.
- When the timetable is over three days old, the screen says its day. A section without numbers
  or with zero capacity shows no seat count. If the requirements list has no entry for a course,
  the course says its requirements are unknown.
- NUmer registers nobody: that happens on the registrar's site.

## Settings

### Settings and profile — `account`

The screen shows who is signed in, sign out in the upper right corner, four groups of rows
(the user, the app, studying, help), and under them the privacy policy, the terms, delete account and the app version:

- Profile, behind the avatar: name, major, contact, study goal and the avatar. One button generates
  a new character; a new account starts with one. An icon or colour chosen earlier stays until then.
- Sounds and vibration: buttons, icons, cards, tabs, pop-ups, choosers, switches, dragging and
  finished actions each answer with a short quiet sound of their own and a vibration, both can be turned
  off for the device.
- Appearance: light, system or dark, and the accent, one of twelve or any colour. Texts and buttons
  stay readable with every colour. The icon on the home screen can take the accent,
  or the nearest of more than seventy colours; it is off at first. Avatar animations can be turned off for the device. Accent colours saved by hand in an older version stay in the
  list; new ones are not saved by name.
- Tabs: which of them stand in the bar and in what order.
- Marketplace, while the module is shown: contacts, blocked sellers and the community rules.
- Telegram, while Events is shown, lets you link or unlink the bot. Returning from the bot
  refreshes the name. An expired link offers to start again from NUmer.
- Language, that of the phone until one is chosen, week start and progress bar.
- Notifications: study sessions, group nudges and campus reminders.
- Calendar export, contact support, the privacy policy and the terms of use.

Sync has no button here: it runs at the start, after changes and when the network returns.

### Notifications

- The Notifications pop-up turns three things on and off: live study session controls, nudges from groups,
  and campus notifications for piano room bookings and followed events. While one is on and the
  phone blocks notifications, a line under them says so and opens the phone's settings.
- Campus reminders default to on for each account on this device, and signing out resets that
  choice. Turning them off cancels scheduled campus notifications, the piano bell among them,
  and keeps the items in Upcoming. Turning them on brings back the reminders of events still ahead,
  and those of piano bookings once the piano room has loaded their week. After a change of language
  the piano notifications already planned are planned again in the new one.
- Session completion, the end of each Pomodoro phase and goal notifications stay on, a goal is
  only told while the progress bar is on. Habits and announcements send none.
- The app never asks for notification permission before sign-in. On the first app screen after
  the terms, a sheet says what notifications are for, and only "Turn on" shows the system prompt.
  After Cancel the sheet comes back once, on a later launch. Turning on any of the three
  shows the system prompt while it has never been answered. On iOS the Settings app shows no
  notification switch for NUmer until that prompt has been answered once.
- Tapping a notification opens its screen: study notifications open Study, nudges open Groups, a
  piano or event reminder opens that module or event.

### Shared behaviour

Lists show placeholder rows while loading, a busy button shows only a spinner, and deleting a
course, habit, session or group asks first. While the keyboard is up, a sheet or dialog with a
text field keeps only the field being typed in and one action.

## Accounts and verification — `auth`

- **Sign-in:** only with Google and only with an `@nu.edu.kz` address, which also makes the account.
  There is no password, code or reset. An account made with a password earlier keeps its data when
  the same address comes back through Google.
- An older account with another address stays signed in on its device, and cannot come back after
  signing out.
- **Profile setup:** three steps, one question each. First the character, which one button generates anew,
  and the name, filled in from Google. Then the major, picked from the programmes of the university while
  typing. Last the contact and the ticks below. Major and contact can stay empty, a swipe or an arrow goes
  between the steps, and an icon in the upper right corner signs out. An account that left it
  in the middle sees it again at the next start. An account made with an older version never does.
- **One device at a time:** signing in on another device signs this one out. A device that
  started offline claims the account when it comes online, which signs out another device that
  was active in the meantime.
- Installed 1.0.3 apps keep their passwords and link emails.
- Module access uses the same account; there is no separate module sign-in.

### Terms of use — `terms`

- Every account accepts the [terms of use](TERMS.md) once: a new one ticks them
  and the privacy policy, each on its own, in its profile setup, which cannot be finished without both.
  An account that is already set up is asked on a screen of its own at the first start or sign-in with
  this version.
- That screen shows one sentence with links to the terms and the privacy policy, one Accept
  button and Sign out. Both words are links in the profile setup too. The terms open in a sheet from the copy in the app, the policy opens in
  the browser. Nothing else of the app opens without accepting.
- The accepted version and time are saved on the account, with the server's time of arrival,
  so accepting works offline and holds on the account's other devices. A new terms version asks
  again.
- Marketplace keeps its own community rules for sellers.

### Deleting the account

Settings asks for a warning confirmation (hold, then type a phrase) and for the Google account once
more, or the password when the session began with one. The
account is disabled at once and its data purged by the server. When the answer of the server is
lost, the app looks whether the account is gone before it reports a failure.

| Where | Removed | Kept |
|---|---|---|
| NUmer | sign-in, profile, courses, sessions and notes, habits, grades and other personal data, push tokens, nudges sent and received, memberships, invites in the user's groups and the user's group statistics, groups the user owned with nobody else in them, verification codes, this device's Upcoming items and reminders | groups the user owned that have other members: a random admin, or without one a random member, becomes the owner; a deletion record (account id and a hash of the email) until 30 days after the purge finishes; sign-in audit entries (90 days) and rate-limit counters until they expire; the deletion event sent to modules (90 days after delivery, kept while undelivered); role change log entries (one year); the author id on announcements the user published |
| GPA | nothing separate: grades are NUmer data and the module server stores none | |
| Piano room | upcoming bookings (the slots reopen), weekly limit, remembered requests | past bookings and attendance, without identity |
| Events | the NUmer sign-in; for a NUmer-only account its favourites, reminders, reviews, friends, privacy settings and submissions still in moderation | published events with the organizer name, creator shown as "Removed user"; a linked Telegram or email account only loses the link and keeps its data |
| Marketplace | listings and photos, favourites, reports filed and reports about the listings, blocks both ways, the account | operator actions with their written reason, no longer naming the account, listing or report |

Signing out removes the account's local data and marketplace drafts from the device; data with
unsynced changes stays for the next sign-in.

Modules receive the deletion after the server deploy that connects them, and delivery is retried
for up to 72 hours. A disabled account changes nothing in the modules.

## Offline and online

| Area | Works offline | Needs a connection | What the user sees offline |
|---|---|---|---|
| Sign-in | an already signed-in device stays signed in | signing in | an error asking to reconnect |
| Home | every widget, with cached group data | sync | the offline sync line |
| Habits | everything | sync | local data |
| Courses, timers, statistics, history, exports | everything | sync | local data |
| GPA | grades and averages | sync, syllabus import | local data; import reports no connection |
| Groups | data already cached on the device | current leaderboards and member data, joining, creating, managing, nudges | cached data, loading placeholders or a load error |
| Events | saved data, events you go to and their reminders | current data, submitting, moderation, Telegram link | "Offline. Showing saved data." or a connection error |
| Marketplace | listing drafts and recent searches stay on the device | browsing, publishing, contacts, reports | a connection error |
| Classrooms | everything, on the last timetable | a newer timetable, booking on the university's sites | the date of the timetable, with a warning when it is over three days old |
| Schedule | everything, on the last timetable; the chosen classes sync later | newer times, rooms and seats | the last timetable, with its day when it is over three days old |
| Piano room | Upcoming rows and reminders for bookings already made | schedule, booking, release | an offline message; availability is not shown as verified |
| Settings | profile and preferences, saved locally and synced later | privacy policy page, Telegram linking | local data and the last known Telegram name |
| Terms of use | accepting | the linked pages | the same screen |
| Delete account | no | yes | a network error, nothing is deleted |

## Who can see what

This is what the app's access rules and the module servers allow, which in places is wider than
what a screen shows. A **co-member** is anyone who shares at least one group with you.
Whoever administers the Firebase project and the module servers can technically reach what is
stored there; the table does not repeat that. The rules below take effect when deployed; until
then production runs older, wider rules.

| Data | You | Group co-members | Module role holders | Editors | Anyone else |
|---|---|---|---|---|---|
| Account record: name, email, major, goal, contact, avatar, current session, settings | read and edit | read | no extra access | no extra access | **any signed-in user who has your account id** can read it |
| Public profile: name, major, goal, contact, avatar, studying now with course id and times, nudge setting | read | read | no | no | no |
| Sessions, **including notes** and sessions of hidden courses | read and edit | **can read** | no | no | no |
| Courses, **including hidden courses** and their names | read and edit | **can read** | no | no | no |
| Course totals per day (last 35 days), without hidden courses | read | read | no | no | no |
| Group statistics and leaderboard: name, avatar, time zone, study totals per period and day, without hidden courses or course names | read | read | no | no | public group: **any signed-in user**; private group: no |
| Group member list | read as member | read | no | no | public group: **any signed-in user**; private group: no |
| Group name and description | read as member | read | no | no | public group: any signed-in user; private group: no |
| Private group invite link and older join code | group admins | admins only; other members: no | no | no | whoever has the link sees the group's name, description and member count |
| Grades and semesters (the course itself is in the courses row) | read and edit | no | no | no | no |
| Habits and habit history | read and edit | no | no | no | no |
| Push tokens, group memberships list, nudge cooldowns | yes | no | no | no | no |
| Nudges received | read | no | no | no | no |
| Published announcements and the news list | read | read | read | publish and retract | any signed-in user can read |
| Marketplace listings that are active or reserved (a sold one still opens from a link) | read | no extra access | no extra access | no | any signed-in marketplace user; seller contact only with a verified university email |
| Marketplace listings that are hidden, expired or hidden by an administrator | your own | no | administrators see reported listings in Reports | no | no |
| Marketplace favourites, blocks, drafts | your own | no | no | no | no |
| Marketplace reports | you only see "Reported" | no | administrators: listing, seller, reason and note, **not the reporter** | no | no, the seller is not told |
| Piano bookings | your own | no | piano operators: bookings with the account id | no | others see only that a slot is taken |
| Event requests not yet approved, or rejected | your own | no | events administrators: all, and moderate them | no | no |
| Approved events | read | read | read | read | module users and, in News, any signed-in user; also public in the Telegram app |
| Event analytics | for events you created | no | events administrators: all, including reviews with reviewer names | no | no |
| Syllabus file (import) | yours | no | no | no | the module server and its model provider process it |
| Kept after account deletion: the deletion record, sign-in audit entries (90 days), role change log entries, the deletion event for modules, the author id on announcements | no | no | no | no | no |

Notes on the wider rows, all tracked in [status](numer2/STATUS.md):

- The member sheet shows only per-course time without hidden courses, read from the totals per
  day. Version 1.0.3 computes it from the sessions and courses of the co-member, notes included,
  so the rules still allow that until P5-04c makes both owner-only.
- The account record is readable by any signed-in user with your id until P1-08, the second
  rules stage, which waits for most users to update.
- Roles only open what the table names. The NUmer administrator role assigns roles and gives no
  other access to user data.

## Open product questions

Unanswered items, tracked in [DECISIONS.md](numer2/DECISIONS.md) and
[USER_ACTIONS.md](numer2/USER_ACTIONS.md):

- Data localization law: no legal advice was sought and the risk stays open
  ([O-3](numer2/DECISIONS.md#g-owner-answers-2026-11-27)).
- Who answers Marketplace reports and how fast, before it opens to everyone
  ([F-6](numer2/USER_ACTIONS.md#phase-4-modules)); the sign-off list is in
  [APP_REVIEW.md](APP_REVIEW.md).
- Approval of the final privacy policy and [terms of use](TERMS.md) ([G-3](numer2/USER_ACTIONS.md#phase-5-and-6)).

Deferred rather than open: course analysis and search across Campus modules
([answers](numer2/DECISIONS.md#open-questions-from-this-expansion)).
