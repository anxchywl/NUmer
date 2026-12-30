# App review

The owner completes the [sign-off](#sign-off) before 2.0.0 is submitted
([release plan](numer2/RELEASE.md#4-release-200)). Keep Marketplace on the `muto` flag's `allow`
list until then.

## Where to find it

| Control | Path |
|---|---|
| Accept the terms of use | Two ticks in the profile setup of a new account, and once a screen for an existing one |
| Complain about a group | Email numer.app.team@gmail.com, linked under Settings → Contact support |
| Accept the community rules | Campus → Marketplace → My listings → New listing → Accept |
| Read the community rules | Campus → Marketplace → More → Community rules |
| Report a listing | Campus → Marketplace → Browse → open another student's listing → More → Report |
| Block a seller from a listing | Campus → Marketplace → Browse → open another student's listing → More → Block seller |
| Block a seller from their profile | Campus → Marketplace → Browse → open another student's listing → tap the seller's name → More → Block seller |
| See or unblock blocked sellers | Campus → Marketplace → My listings → Blocked sellers |
| Moderate reports | Campus → Marketplace → Reports → choose Hide listing, Suspend seller or Dismiss on a report, with the `muto:admin` role |
| Contact support | Tap your avatar → Settings → Contact support |
| Delete the account | Tap your avatar → Settings → Delete account |

## Review notes

Every account accepts the terms of use, with zero tolerance for objectionable content and abusive users, before it can use the app. They link to the privacy policy. To complain about a group, email numer.app.team@gmail.com.

Sign-in uses the Google account the university gives every student (guideline 4.8, existing education account). Reviewers use the test account in the sign-in information, whose notes say how.

Marketplace is NUmer's campus marketplace for students to sell, swap or give away items. Only signed-in students with a verified university email can post. They accept the community rules before opening the listing editor for the first time after signing in on a device. To report a listing, open Campus → Marketplace → Browse, select another student's listing, and tap More → Report. To block its seller, use More → Block seller on the listing or on the seller's profile. Students can manage blocks under My listings → Blocked sellers. Marketplace operators review reports in the private Reports tab and can hide listings, suspend sellers or dismiss reports. For support or content complaints, go to Settings → Contact support or email numer.app.team@gmail.com. To delete your account, go to Settings → Delete account. Account deletion is sent to the connected modules.

Events coordinators approve event requests before publication.

Study group names and descriptions are filtered on the server against a word list. To report a group, use the support address in Settings, About.

Paste this with the notes above, and edit it if a module's state differs:

NUmer contains four campus modules that the operator switches on remotely, per account, as each module's server is opened to students: GPA (Study → a course → the A+ icon, grades and GPA calculation, optional syllabus import), Events (Campus → Events, browse campus events, set reminders and submit event requests), Marketplace (Campus → Marketplace) and Piano room (Campus → Piano room, hourly booking of the campus practice room). They are switched off for most accounts at release and are opened later without an app update. The test account has GPA, Events and Marketplace switched on. Piano room is not switched on for it; we can enable it on request.

## Age rating

Answer both questionnaires for the app with every module on.

| Store | Question | Answer |
|---|---|---|
| App Store Connect, Age Rating | user-generated content | yes: listings, photos, event requests, group names |
| App Store Connect, Age Rating | messaging or chat | no: nudges are fixed server texts and sellers are contacted outside the app |
| App Store Connect, Age Rating | advertising; unrestricted web access; gambling; social media; shared location | no |
| App Store Connect, Age Rating | contests | infrequent: study groups rank their members |
| App Store Connect, Age Rating | override to a higher rating | 16+, the minimum age in the terms |
| App Store Connect, Age Rating | parental controls; age assurance | no |
| Play Console, Content ratings | users can interact or exchange content | yes |
| Play Console, Content ratings | the app shares the user's location; digital purchases | no |
| Play Console, Content ratings | users can report content and block users | yes, in Marketplace |
| Play Console, Target audience | age groups | the minimum age in the privacy policy and above |

## Test account

1. In the production app, sign in with Google as an owner-controlled `@nu.edu.kz` test account, tick the terms of use and the privacy policy and finish profile setup. Reviewers sign in from another country, so the account must work without a second step or an approval on somebody's phone.
2. The owner adds the reviewer's Firebase uid to the `muto`, `events` and `gradus` `allow` lists in `config/app`, with `enabled: true`; `muto` and `events` also need their production `baseUrl`. Sign in with the test account and confirm Marketplace and Events appear under Campus and GPA under Study. Keep an active test listing from a different account available for the report and block paths.
3. In App Store Connect, enter the Google address and password of the test account in App Review Information under Sign-in Information. Paste the review notes and the test listing title in Notes. In Play Console, enter the same email and password in App access and include the review notes and test listing title in the access instructions.
4. Remove the reviewer's uid from the `allow` lists after both stores have approved.

## Moderation duty

- Response time: `<owner fills>`
- Who answers: `<owner assigns a Marketplace operator with muto:admin>`
- In-app listing reports appear in the operator's Reports tab under Campus → Marketplace.
- The published contact for content complaints is numer.app.team@gmail.com. The owner confirms it is monitored before sign-off.

## Deletion drill

Run the [deletion drill checklist](../infra/deletion-drill/README.md#checklist) with a test
account and record each run here. Do not record the uid or the address.

| Field | Value |
|---|---|
| Date | `<owner fills>` |
| Environment | `<owner fills>` |
| App version | `<owner fills>` |

| Place | Result |
|---|---|
| Firebase Auth | `<ok or what is left>` |
| Firestore | `<ok or what is left>` |
| Gradus (no server data, covered by Firestore) | `<ok or what is left>` |
| Clavis | `<ok or what is left>` |
| Events | `<ok or what is left>` |
| Muto | `<ok or what is left>` |
| Telegram linked (throwaway / skipped) | `<throwaway or skipped>` |
| Account event delivery (`clavis`, `events`, `muto`) | `<delivered or status>` |

## Sign-off

- [ ] Reviewed the paths on iOS.
- [ ] Reviewed the paths on Android.
- [ ] Filled in the moderation response time and assigned an operator.
- [ ] Confirmed the contact address is live and monitored.
- [ ] Updated the age-rating answers for user-generated content in both stores.
- [ ] Set `LISTING_BLOCKED_WORDS` in Muto's production environment (`USER_ACTIONS.md` F-3); while it is empty, listing text is not filtered.
- [ ] Set `GROUP_BLOCKED_WORDS` for NUmer's production functions (`USER_ACTIONS.md` B-5a); while it is empty, group names and descriptions are not filtered.
- [ ] Approved the [terms of use](TERMS.md) every account accepts (App Store guideline 1.2), published them and opened both links on the terms screen ([G-3](numer2/USER_ACTIONS.md#g-3-approve-and-publish-the-privacy-policy-p6-06)).

Once the owner checks every box, the `muto` flag may leave the `allow` list.
