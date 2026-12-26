# NUmer privacy policy

Effective date: <effective date, owner fills>

This policy says what information the NUmer app collects, why, who can see it, how long it is kept
and how you get it deleted. It covers the app and the campus modules inside it: GPA, Events,
Marketplace, Piano room, Classrooms and Schedule.

NUmer is operated by <operator name, owner fills> ("we"). It is an independent student app.
Contact: numer.app.team@gmail.com.

**In short**

- We collect what the app needs to work: your account, your profile, and what you enter or track.
- There are no ads, no advertising or analytics trackers, and we do not sell your information.
- People who share a group with you can see your profile and your study records.
- The NUmer database is in the European Union, and some processing happens in the United States.
- You can delete your account and its data in the app at any time.

<a id="delete-your-account"></a>

## Delete your account

This section applies to the NUmer app, operated by <operator name, owner fills>.

- **In the app:** tap your avatar, choose Delete account, confirm and choose your Google account.
- **Without the app:** email numer.app.team@gmail.com from the address of your NUmer account with
  the subject "Delete my account". You do not need to install the app again. We complete the request
  within 30 days.

Your account and the data tied to it are deleted. [Section 8](#8-deleting-your-account) lists what
is removed, what is kept and for how long.

## 1. Information we collect

You give us most of it yourself. The rest is created while you use the app. You can use NUmer
without the optional items, without groups and without the campus modules.

| What | Details | Why |
|------|---------|-----|
| Account | university email address and name from your Google account, its Google identifier and picture address, a password if you made your account with version 1.0.3 (kept by Firebase Authentication in scrambled form, we cannot read it), account identifier, the version of the terms you accepted and when | to create and protect your account |
| Profile | name, and if you add them: major, contact, personal goal. A generated avatar, or a photo or icon saved by an older version | to show you to people in your groups |
| Study | courses, credits, colours, weekly goals, study sessions with start, end and type. Notes on sessions written in versions before 2.0 | timers, statistics, your goals |
| Grades | semesters, assignments, weights, scores and course grades | your GPA |
| Habits | habits, categories, schedule and history | habit tracking |
| Classes | the courses and sections you choose in Schedule | your week of classes |
| Groups | groups, their name, description and settings, membership and roles, invite links, study totals, nudges (who, to whom, when) | groups and leaderboards |
| Studying now | the course, session type, start and expected end, and when you were last active | to show a running session to your groups and on your other devices |
| Device | a random identifier of the installation, push notification token, platform, time zone and app settings | sync, one active device, notifications |
| Security | hashed forms of verification codes, email and IP address, numbers of attempts, a log of sign-in actions | to stop abuse and account theft |
| Crash reports | the error, device model, system and app version, installation identifiers and your account identifier. Never your name or email. Only from the released app | to fix crashes |
| Server logs | technical records of requests, which can include your account identifier and IP address | to run and secure the service |

Versions before 2.0 could also store reflections, results of the former AI course analysis and a
record that links your email to your account identifier. They are deleted with your account.

The campus modules store some more, described in [section 4](#4-campus-modules).

**The camera and photos** are used only when you add a picture to an event or a listing. NUmer does
not read your location, contacts, calendar, microphone or browsing.

**Only on your device:** the Upcoming list and the reminders your phone schedules, listing drafts,
listings you marked as not interesting, recent Marketplace searches, which kinds of Marketplace
contacts you show (not the contacts), event drafts and saved Events pages. The events you go to are
also kept by the Events server, see [Events](#events). Signing out removes your study data, Upcoming
items and listing drafts from the device. Changes that were not synced yet wait there for your next
sign-in, and saved Events data can remain. A calendar file you export goes wherever you send it.

## 2. How we use information and on what basis

| Purpose | Basis |
|---------|-------|
| Running your account, sync, timers, grades, habits, groups and the modules you use | providing the service you signed up for, and your consent |
| Optional profile details, push notifications, photos, importing a syllabus, linking Telegram | your consent, which you give by using that feature |
| Security, preventing abuse, moderation, fixing crashes | our legitimate interest in a safe and working app |
| Answering lawful requests, keeping records of deletions | legal obligations |

You give consent when you accept the terms and this policy, and when you choose an optional feature.
You can withdraw it at any time by not using the feature, by removing the information, or by
deleting your account. What was done before stays lawful.

We do not use your information for advertising, do not build advertising profiles, and take no
decisions with legal effect about you by automated means alone.

## 3. AI

The only feature that uses AI is **importing a syllabus**, and it runs only when you choose a file.

- The file goes to our GPA server, which takes out the text and sends it to the Gemini API of
  Google. Everything written in the document is part of that text, including names and contact
  details of a teacher. Your name, email and account identifier are not sent with it.
- We do not save the file. The result is held in memory for a short time and is saved to your
  account only when you confirm the assignments.
- Google handles the text under its [terms for the Gemini
  API](https://ai.google.dev/gemini-api/terms) and keeps it for a limited time to detect abuse. On
  the unpaid tier of that service Google may also use the text to improve its products, and people
  may read it. Do not import a document with personal or confidential information.

You can always add assignments by hand instead. No study sessions, grades, habits or profile details
are sent to an AI model.

## 4. Campus modules

Events, Marketplace and Piano room run on their own servers. When you open one, or while the Marketplace widget is on Home, the app signs you in
with a token that holds your account identifier, email address, whether it is verified, your name
and any module role. The servers are
hosted by <hosting provider and country, owner fills>.
If you never open a module, it receives nothing about you.

### GPA

Your grades are part of your NUmer data, and only you can read them in the app. The server keeps no
database, only a short-lived count of imports for each account.

### Classrooms and Schedule

Both read the public timetable of the university, which NUmer keeps a copy of. They do not ask for your university password. The
classes you choose in Schedule are part of your NUmer data, and only you can read them in the app.
Booking a room opens the site of the university, which has its own policy.

### Events

- **Stored:** account identifier, name, email, the events you submit (texts, date, place, organizer,
  link, equipment notes, cover image), their status and comments of moderators, the events you
  go to and where their reminders come from. For moderators, that they moderate.
- **Seen by:** you and the coordinators while a request waits or was rejected. An approved event is
  public, in NUmer and in Telegram. Requests, events and cover images pass through Telegram, where
  coordinators review them.
- **Telegram link, optional:** if you use the Events bot, you can connect it to your NUmer account.
  Then your Telegram identifier, user name, name, photo and activity there belong to the same Events
  account. If your verified university address already belongs to exactly one Events account, the
  two are connected when you first open Events. The bot then tells you
  when an event you go to is moved or cancelled, and reminds you if you choose Telegram for
  reminders. Friends you added in the Events app in Telegram see the events you go to, unless you
  hide them there. You can undo the link in Events or in the bot.
- **Kept:** until you delete your account. Published events stay, see [section
  8](#8-deleting-your-account).

### Marketplace

- **Stored:** account identifier, name, email, whether your university address is verified, the
  Telegram name and phone number you enter, which of your contacts are shown, your listings and photos, saved listings, reports, blocked sellers and actions of moderators. Photos
  are stored by <image storage provider and its country, owner fills>.
- **Seen by:** signed-in users see listings, photos and the name of the seller. Students with a
  verified university address also see your Telegram name if you entered one, your phone number if you
  switched on WhatsApp or calls, and your email if you switched it on. What you agree with a buyer or seller happens outside NUmer.
- **Changing contacts:** in Settings, Marketplace. Clear a field and save to remove it, or turn a
  switch off to hide it.
- **Reports:** moderators see the listing, seller, reason and note, and not who sent it. The server
  does record who did. The seller is not told.
- **Kept:** a listing is public for 30 days. Reports are kept for 365 days. Listings, also removed
  ones, are kept until you delete your account.

### Piano room

- **Stored:** account identifier, bookings with time, status and attendance, and your weekly limit.
- **Seen by:** you and the operators of the room. Others see only that a time is taken.
- **Kept:** until you delete your account. After that past bookings stay without your identity.

## 5. Who can see your information

### Other people in NUmer

This is what our access rules allow, which can be more than a screen shows.

- **People who share a group with you** can read your public profile and studying-now status, your
  courses, your study sessions with their notes, and your totals. This includes courses you hid from
  leaderboards and records you deleted in the app that are not yet erased. Their app can keep a copy
  on their device.
- **Members of a group** see its member list, roles and study totals. In a **public** group every
  signed-in user can see them.
- **Any signed-in user who has your account identifier** can technically read your account record:
  name, email, major, goal, contact, avatar and settings.
- **Anyone signed in with a working invite link** sees the name, description, visibility and number
  of members of that group.
- **Only you** can read your grades, semesters, habits, chosen classes and push tokens in the app.

If you do not want others to see your study records, do not join a group. You can leave one at any
time.

### Us

The few people who administer NUmer and its servers can technically reach what is stored there. They
do so only to run the service, to answer your request, to handle abuse or to follow the law.

### Companies that process information for us

| Company | What for | Where |
|---------|----------|-------|
| Google (Firebase, Google Cloud) | sign-in, database, functions, notifications, crash reports, checking that requests come from the real app | database in the European Union, sign-in and functions in the United States |
| Google (Gemini API) | reading an imported syllabus | see Google's terms |
| Resend | sending verification and password emails, receives your address and the email | United States |
| Apple, Google | delivering push notifications, confirming that the app is genuine | worldwide |
| Telegram | reviewing and showing events | worldwide |
| <hosting provider of the module servers, owner fills> | servers of the campus modules | <country, owner fills> |
| <provider of image and backup storage, owner fills> | listing photos and encrypted backups of the modules | <country, owner fills> |

They may use the information only to provide their service to us, except where this policy says
otherwise.

### Legal requests

We disclose information when the law requires it, or when it is needed to protect people from harm
or to defend our rights. If NUmer passes to another operator, your information passes with it under
this policy, and we tell you before that happens.

**We do not sell your information and do not share it for advertising.**

## 6. Notifications

Push notifications are used for nudges from your groups. Reminders for sessions, bookings and events
are scheduled on the device itself. If you choose Telegram for event reminders, the bot sends them.
You can switch categories off in Settings, and all of them in the settings of your phone. A device you signed out of can still receive a nudge until its token
expires.

## 7. How long we keep information

| What | How long |
|------|----------|
| Account, profile, courses, sessions, grades, habits, chosen classes, groups | until you delete them or your account. Courses, sessions, grades and semesters you delete in the app disappear from it at once and are erased from the server with your account |
| Nudges | until the sender or the receiver deletes the account |
| Verification codes | valid for 10 minutes, erased about a day later |
| Counters that limit attempts | a few days |
| Log of sign-in actions | 90 days |
| Changes of roles | 1 year |
| Emails at Resend | [30 days](https://resend.com/security/gdpr) |
| IP addresses at Firebase Authentication | [a few weeks](https://firebase.google.com/support/privacy) |
| Crash reports | [90 days](https://firebase.google.com/support/privacy) |
| Logs of the NUmer server | 30 days, records of administrator access up to 400 days |
| Logs of the module servers | until newer entries replace them |
| Backups of the NUmer database | 14 days, in the European Union |
| Backups of the module databases | about 14 days on the server, about 30 days in the encrypted copy elsewhere |

Erasing expired records can take a few days after the period ends.

## 8. Deleting your account

In the app tap your avatar and choose Delete account. Your account is closed at once, and our server
then removes the data, normally within minutes. If something fails, it tries again every day.

**Removed:** sign-in, profile, courses, sessions and notes, grades, habits, chosen classes, push tokens, nudges you
sent and received, memberships and your totals in groups, verification codes, and the data on the
device you used.

**Your groups:** a group you own passes to another member, an administrator first. It is deleted
only when nobody else is in it.

**In the modules,** which receive the deletion from us:

- **Marketplace:** your account, listings, photos, saved listings, reports and blocks are removed. A
  record of a moderator's action stays, without a link to you.
- **Events:** your account and unpublished requests are removed. Published events stay with the
  organizer name that was entered, and show "Removed user" as the creator. An account you also use
  through Telegram stays, without the link to NUmer; ask us to delete it too.
- **Piano room:** coming bookings are released. Past ones stay without your identity.

**Kept for a time, because we need proof of what was done and protection from abuse:**

- a record of the deletion with your account identifier and a hashed email, for 30 days
- the message to the modules with your account identifier, for 90 days after all of them received it
- the log of sign-in actions for 90 days, changes of roles for 1 year
- your account identifier on announcements you published
- copies in backups, until these run out

What other people's devices already downloaded, for example your sessions as a member of their
group, stays there until the app on that device removes it.

## 9. Your rights

Wherever you live, you can ask us to:

- tell you what information we have about you and give you a copy, also in a machine-readable form
- correct it. Most of it you can change in the app
- delete it or stop using it
- withdraw your consent, or object to how we use your information
- explain who received it

Email numer.app.team@gmail.com from the address of your account, so that we know it is you. It is
free. We answer within 30 days, or sooner where the law requires it.

If you are not satisfied, you can complain to the data protection authority of your country. In
Kazakhstan this is the Ministry of Artificial Intelligence and Digital Development. You can also go
to court.

## 10. Security

Connections are encrypted. Access rules on the server decide who can read each record, codes are
stored only as hashes, attempts are limited, and copies of module databases outside the server are
encrypted. No system is completely secure. If a breach puts your information at risk, we tell you
and the authority as the law requires.

## 11. Age

NUmer is made for university students. You must be at least 18 to use it. We do not knowingly
collect information from anyone younger. If you think a younger person uses NUmer, email us and we
delete the account.

## 12. Where information is stored

The NUmer database is in the European Union. Sign-in, server functions and emails are processed in
the United States. The module servers are in the country named in section 5. These countries can
protect personal data differently from yours. By accepting this policy you agree to your information
being transferred to and stored in them. We use providers that commit to protect it in their data
processing terms.

## 13. Changes

When this policy changes, we publish the new text here with a new date. If a change is important,
for example a new purpose or a new kind of recipient, we tell you in the app before it applies and
ask for your consent again where the law requires it.

## 14. Contact

NUmer, numer.app.team@gmail.com

Write to this address about your information, this policy, content you want to report or anything
else about the app.
