Privacy Policy


Effective date: <effective date, owner fills>


This Privacy Policy explains how we collect, use, and share information when you use the NUmer app and the campus modules inside it: GPA, Events, Marketplace and Piano room. If you do not agree with this policy, do not use the App.

NUmer is operated by <name of the operator responsible for your data, owner fills>.

Some modules are switched on only for some users, and Groups, GPA and the other features collect the information below only when you use them.


<a id="delete-your-account"></a>

## Delete your account

This section applies to the NUmer app, operated by <name of the operator responsible for your data, owner fills>.

- In the app: tap your avatar, open Account & settings, choose Delete account, confirm and enter your password.
- Without the app: email numer.app.team@gmail.com from the address of your NUmer account, with the subject "Delete my account". You do not need to install the app again. We handle the request within <how long a deletion request by email takes, owner fills>.

Your account and the data tied to it are deleted. Section 8 lists what is removed, what is kept and for how long.


1) Information we collect


NUmer stores the information in this section in its Firebase project (Google), in <Firebase data location, owner fills>, and a working copy on your device. Each campus module also has information of its own, described in section 4.


Account information
- Email address and password. The password is handled by Firebase Authentication.
- Display name and account identifier.


Profile information (optional apart from your name)
- Profile name, major, contact information and personal goal.
- Avatar: the selected icon and colour, or a photo saved by an earlier version of the App.


Study, habit and grade data
- Courses, including colour, credits, experience level, weekly goal and whether a course is hidden from leaderboards.
- Study sessions: start and end time, duration, course, type (timer, stopwatch or pomodoro) and the notes you write.
- Goals, habits, habit history and habit categories.
- Grades: semesters, course grades, assignments, weights and scores.


Group data
- Group name, description and visibility. The name and description can be checked against a word list, which replaces matching text. Complaints about a group go to our support address, shown in Settings under About.
- Membership, roles, join times and group study statistics.
- Invite links of groups, with the group and the time they end, and join codes of older private groups.
- Nudges: who sent one, who received it, the group, the message (it contains the sender's name) and its time.


Device, app and security data
- A randomly generated device identifier used to keep one active device per account.
- Whether you are studying now: course identifier, session type, start and expected end time, device identifier and the time you were last active.
- Your time zone offset and app settings.
- The version of the terms of use you accepted and when you accepted it.
- A push notification token, the device platform and the time the token was saved.
- Sign-in and verification records: scrambled (hashed) forms of verification codes, email address and network (IP) address, attempt counts, and a log of sign-in related actions with your account identifier.
- Server logs, which can include your account identifier.
- Versions of the App up to 1.0.3 also store a record that links your email address to your account identifier.
- Crash reports from release builds: the error and where in the App it occurred, device model, operating system and App version, identifiers of the App installation, and your account identifier. We do not add your name or email address to them.


Information that stays on your device
- The Upcoming list (piano bookings and event reminders) and the schedules of local notifications. They are not synced between devices.
- Marketplace listing drafts and recent searches.
- Events data saved for offline viewing, and an unfinished event request draft. A draft older than 7 days is discarded the next time it is read.
- Signing out removes your NUmer study data, Upcoming items and Marketplace drafts from the device. Data that has not synced yet stays for your next sign-in. Saved Events data and an event request draft can remain on the device after you sign out or delete your account.
- Files you export (calendar and habit reports) go wherever you save or send them.
- Other people's devices: when a group co-member opens your member statistics, the App on their device downloads your study sessions, including your notes, and your courses, and keeps a copy on that device.


2) How we use information
We use your information to:
- Create and manage your account.
- Provide courses, timers, sessions, goals, habits, grades, session notes and the campus modules.
- Sync your data across devices.
- Enable groups, leaderboards, study statistics and nudges.
- Send verification codes, password messages and notifications.
- Maintain security, prevent abuse, moderate content, fix crashes and improve the App.

Legal basis for processing: <legal basis for each purpose above, owner fills>.


3) AI services


AI course analysis
Course analysis is paused. The App shows a "coming soon" screen, and no course names, study sessions or notes are sent to any AI model. Records that an earlier version of course analysis may have saved with your account stay until you delete your account.


Syllabus import in GPA
This is separate from course analysis and happens only when you choose a PDF or Word file to import. The file is sent to the GPA module server. The server extracts its text and sends the text to a third-party model provided by <syllabus model provider and a link to its data terms, owner fills>. Anything written in the document, including names or contact details, is part of that text. The GPA server does not save the file or the result to a database or disk; it holds the result in memory for a short time so that a repeated upload is not processed twice. Nothing is saved to your account until you save the pre-filled form. How long the model provider keeps the text, and whether it uses it for training: <model provider retention and training use, owner fills>.


4) Campus modules


Events, Marketplace and Piano room run on their own servers and work only online. The App signs you in to them with your NUmer account: each request carries a Firebase sign-in token that contains your account identifier and can contain your email address, whether it is verified, your name and any module roles. The module servers are hosted by <module server hosting provider and country, owner fills>. Whoever administers these servers can technically reach what is stored there. The servers can record requests, including your network (IP) address, in logs kept for <module server log retention, owner fills>.


GPA
- Stores: your grades and semesters are NUmer data, as listed in section 1. The GPA server has no database. It keeps in memory, for a limited time, a count of syllabus imports per account and recent import results (see section 3).
- Who sees it: only you can read your grades through the App. A course you add in GPA becomes a NUmer course, hidden from leaderboards, and is visible like your other courses (see section 5).
- How long: as long as your account exists.


Events
- Stores, on the Events server: your account identifier, name and email address; the event requests you submit (title, description, date, time, place, organizer name, registration link, equipment and materials notes, cover image), their moderation status and moderator comments.
- Cover images are stored through Telegram, and event requests and published events are passed to Telegram, where coordinators review them and the public can see published events.
- Who sees it: you and Events coordinators see requests that are waiting or were rejected. Approved events are visible to Events users, appear in News for signed-in NUmer users, and are public in the Telegram app. Coordinators, and the creator of an event, can see statistics about it.
- Reminders you set in NUmer are kept on your device.
- How long: <Events data retention period, owner fills>. See section 8 for deletion.


Events and Telegram
This applies only if you use Telegram with Events.
- When you first use Events, if your NUmer email address is a verified university address and exactly one existing Events account (for example one from Telegram) has verified the same address, your NUmer sign-in is connected to it automatically.
- You can also link Telegram from the Events menu. We create a one-time link, valid for 10 minutes, that holds your account identifier and email address. The Telegram bot shows your email address in masked form and asks you to confirm.
- The link connects your NUmer account identifier to your Telegram-based Events account, which can hold your Telegram identifier, user name, name and photo and your activity in the Telegram app. Events, favourites and requests from there then show in NUmer.
- The App has no unlink button. Deleting your NUmer account removes the link; the Telegram account and its data remain. To ask for the link to be removed without deleting your account: <how to request unlinking, owner fills>.


Marketplace
- Stores, on the Marketplace server and its image storage (<image storage provider and location, owner fills>): your account identifier, name, email address and whether you are a verified student; your listings and their photos (up to six per listing); saved listings; reports you file; sellers you block; and, for moderators' actions, the action and its written reason.
- Who sees it: listings, photos and the seller's name are visible to signed-in Marketplace users. A listing is public for 30 days and can be relisted. A sold listing still opens from a link. A listing you remove stops being shown.
- Seller contact: your email address is shown on your listing to students with a verified university email, as are a Telegram user name, WhatsApp number or phone number if your Marketplace account has them. Contact happens outside the App.
- Reports: Marketplace administrators see the reported listing, seller, reason and note, but not who reported it. The seller is not told. The server does record who filed each report.
- Community rules apply to listings. Administrators can hide listings and suspend sellers. Listing text can be checked against a word list.
- How long: reports are deleted after 365 days <production report retention, owner confirms>. Unused photo uploads expire and are cleaned up. Listings, including removed ones, otherwise stay until you delete your account.


Piano room
- Stores, on the Piano room server: your account identifier with your bookings, their time, status and attendance, your weekly booking limit and records that prevent a repeated booking request.
- Who sees it: you see your bookings. Others see only that a slot is taken. Piano room operators see bookings together with account identifiers.
- Reminders and Upcoming items are kept on your device.
- How long: <Piano room booking retention period, owner fills>.


5) Sharing and disclosure


Who can see your NUmer data
This describes what the server access rules allow, which in places is more than a screen shows. A co-member is anyone who shares at least one group with you.
- Account record (name, email address, major, goal, contact, avatar, studying-now status, settings): any signed-in user who has your account identifier can read it, whether or not you share a group.
- Public profile (name, major, goal, contact, avatar, studying-now course identifier and times, nudge setting): co-members can read it.
- Study sessions and courses: co-members can read them, including your session notes, courses you hid from leaderboards and their sessions, and courses and sessions you deleted that are still stored (see section 7). The App's member view shows only time per course without hidden courses, but the underlying records are readable, and to build that view the App on a co-member's device downloads your sessions, including notes, and your courses, and keeps a copy there.
- Daily study totals per course for the last 35 days, without hidden courses: co-members can read them.
- Group leaderboards, statistics and member lists (name, avatar, time zone and study totals, without hidden courses or course names): members of the group can read them. For a public group, any signed-in user can read them. The name and description of a public group are visible to any signed-in user.
- Private group invite links and join codes: group administrators only. Anyone signed in who has a working link can see the group's name, description, visibility and number of members.
- Grades, semesters, habits, habit history, push tokens, your list of groups and nudges you received: only you can read them through the App.
- News announcements and approved events: any signed-in user.
- NUmer administrators and editors get no extra access to your personal data through the App. Whoever administers the Firebase project can technically reach what is stored there.

<confirmation that the access rules described here are deployed to production, owner confirms>


Service providers
- Google (Firebase Authentication, Firestore, Cloud Functions, Cloud Messaging, App Check, Crashlytics and Google Cloud) hosts and processes NUmer data.
- Resend sends our sign-up verification codes, password reset codes and password change notices. It receives your email address and the email itself, including the code. A reset request for an address with no account sends no email. Versions of the App up to 1.0.3 use link emails sent by Firebase instead. How long Resend keeps email records: <Resend retention, owner fills>.
- Firebase Cloud Messaging delivers nudges to your device, on Apple devices through Apple's push service. It receives your push token and the notification content.
- App Check uses Apple App Attest on Apple devices and Google Play Integrity on Android to confirm that requests come from the App.
- Telegram, for Events as described in section 4.
- The syllabus model provider named in section 3.
- The hosting, image storage and backup providers of the campus modules: <list of module backup storage providers, owner fills>.


Legal and safety
We may disclose information if required by law or to protect users, the App, or our rights.


We do not sell your personal information.


6) Notifications
- Push notifications are used for group nudges. Signing out does not by itself remove your push token from our server, so a signed-out device may still receive a nudge sent to your account.
- In Settings you can switch off three categories: live study session controls, nudges from groups, and campus notifications for piano room bookings and followed events. Session completion and goal notifications stay on. You can also disable notifications in your device settings.


7) Data retention
We keep your information for as long as your account is active or as needed to provide the App, with the periods below. Automatic expiry of server records depends on settings of our database: <confirmation that automatic expiry is switched on, owner confirms>.
- Courses, study sessions (with notes), grades and semesters that you delete in the App are marked as deleted and stay on the server until you delete your account.
- Nudges are kept until the sender or the recipient deletes their account.
- A queued email is removed after it is sent. A failed one has the address and code removed. Queue records expire after one hour.
- Verification codes are valid for 10 minutes. Their records expire about a day later.
- Rate limit counters expire within a few days.
- The log of sign-in related actions expires after 90 days.
- Records of role changes keep account identifiers and expire after one year.
- The deletion message sent to the modules expires 90 days after every connected module has received it. Until then it is kept.
- Records of published announcements keep account identifiers: <announcement record retention, owner fills>.
- Server logs: <NUmer server log retention, owner fills>.
- Crash reports: <crash report retention, owner fills>.
- Backups of NUmer data: <whether NUmer database backups exist and how long they are kept, owner fills>.
- Backups of module databases are made daily. Marketplace and Events keep local copies for 14 days, and Piano room keeps the newest 14 copies <production backup retention, owner confirms>. Offsite copies are kept for <offsite backup retention, owner fills>.


8) Deleting your account
You can delete your account in the App: open Settings and choose Delete account, then confirm and enter your password. Your account is disabled at once and our server then removes your data. This needs a connection.

Copies of your sessions, notes and courses that a co-member's device has already downloaded are not removed when you delete your account. They can remain on that device until the App's data there is cleared.

NUmer removes your sign-in, profile, courses, sessions and notes, habits, grades and other personal data, push tokens, nudges you sent and received, group memberships and your group statistics, verification codes, and the Upcoming items and reminders on the device you used. Every group you created is deleted for all its members.

NUmer keeps for a time: a deletion record with your account identifier and a hashed form of your email address, kept until 30 days after the deletion finishes; the sign-in log (90 days) and rate limit counters until they expire; the deletion message sent to the modules, which contains your account identifier, until 90 days after every connected module has received it, and for as long as one has not; role change records, for one year; and your account identifier on announcements you published.

NUmer then sends a signed deletion message to each connected module and retries delivery for up to 72 hours. If a module still has not received it: <what the operator does after failed delivery, owner fills>. Each module keeps a record that it handled the message, which includes your account identifier.
- GPA: there is nothing separate to delete; your grades are removed with your NUmer data.
- Piano room: upcoming bookings are released and the slots reopen; your weekly limit and request records are removed. Past bookings and attendance stay without your identity.
- Events: the link to your NUmer sign-in is removed. If your Events account was created only through NUmer, it is deleted with its favourites, reminders, reviews, friends, privacy settings and requests still in moderation or never approved. Published events stay, with the organizer name that was entered, and show the creator as "Removed user". Moderation, audit and statistics records can remain without your account, some with an internal number that no longer points to it. If your Events account also exists through Telegram or email sign-in, only the link is removed and that account keeps its data.
- Marketplace: your listings and photos, saved listings, reports you filed, reports about your listings, blocks in both directions and your account are removed. Moderators' action records stay with their written reason, no longer linked to your account, listing or report.

For up to an hour after deletion, a device that is still signed in can hold a valid sign-in token. Our server removes NUmer data written this way in a later daily clean-up. Marketplace or Events can create a new profile from such a token, which is not removed automatically; contact us to have it removed.

Deleted data can remain in backups until they age out, and restoring a backup can bring it back: <how deletions are reapplied after a restore, owner fills>.

If you cannot use the App, ask for deletion at the contact address below.


9) Your choices and rights
- Access and update: you can update your profile information in the App.
- Hide a course: hiding removes it from leaderboards and statistics shown to others. It does not currently stop co-members' access to the underlying records (see section 5).
- Notifications: see section 6.
- Delete account: see section 8.
- Right of access, including a copy of your data: <whether this right applies and how to use it, owner fills>.
- Right to data portability: <whether this right applies and how to use it, owner fills>.
- Right to object to processing: <whether this right applies and how to use it, owner fills>.
- Right to complain to an authority: <the authority and how to complain, owner fills>.
- Other requests: <how requests are handled and within what time, owner fills>.


10) Security
We use industry-standard security measures and rely on Firebase security features to protect your data. No method of transmission or storage is 100% secure.


11) Children's privacy
The App is not intended for anyone younger than <minimum age, considering Marketplace user content, owner fills>. We do not knowingly collect personal information from people below that age.


12) International transfers
Your data may be processed and stored in countries where our service providers operate, which may have different data protection laws than your jurisdiction.

Kazakhstan: <whether the Law of the Republic of Kazakhstan on personal data and its protection applies, owner fills>. Data localisation: <whether personal data must be stored in Kazakhstan and how this is met, owner fills>.


13) Changes to this policy
We may update this Privacy Policy from time to time. We will update the effective date and, if changes are material, provide additional notice in the App.


14) Contact us
If you have questions or requests about this Privacy Policy, contact:


NUmer team
numer.app.team@gmail.com
