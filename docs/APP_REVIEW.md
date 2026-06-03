# App review

Keep Marketplace on the `muto` flag's `allow` list until the owner completes sign-off.

## Where to find it

| Control | Path |
|---|---|
| Accept the community rules | Campus → Marketplace → My listings → New listing → Accept |
| Read the community rules | Campus → Marketplace → More → Community rules |
| Report a listing | Campus → Marketplace → Browse → open another student's listing → More → Report |
| Block a seller from a listing | Campus → Marketplace → Browse → open another student's listing → More → Block seller |
| Block a seller from their profile | Campus → Marketplace → Browse → open another student's listing → tap the seller's name → More → Block seller |
| See or unblock blocked sellers | Campus → Marketplace → My listings → Blocked sellers |
| Moderate reports | Campus → Marketplace → Reports → choose Hide listing, Suspend seller or Dismiss on a report, with the `muto:admin` role |
| Contact support | Tap your avatar → Account & settings → About → Contact support |
| Delete the account | Tap your avatar → Account & settings → Delete account |

## Review notes

Marketplace is NUmer's campus marketplace for students to sell, swap or give away items. Only signed-in students with a verified university email can post. They accept the community rules before opening the listing editor for the first time after signing in on a device. To report a listing, open Campus → Marketplace → Browse, select another student's listing, and tap More → Report. To block its seller, use More → Block seller on the listing or on the seller's profile. Students can manage blocks under My listings → Blocked sellers. Marketplace operators review reports in the private Reports tab and can hide listings, suspend sellers or dismiss reports. For support or content complaints, go to Account & settings → About → Contact support or email numer.app.team@gmail.com. To delete your account, go to Account & settings → Delete account. Account deletion is sent to the connected modules.

Events coordinators approve event requests before publication.

## Test account

1. In the production app, sign up with an owner-controlled test university email address. Enter the verification code sent to that address, finish profile setup and confirm the account can sign in with its email and password.
2. The owner adds the reviewer's Firebase uid to both the `muto` and `events` `allow` lists in `config/app`. Sign in with the test account and confirm both modules appear under Campus. Keep an active test listing from a different account available for the report and block paths.
3. In App Store Connect, enter the test account email and password in App Review Information under Sign-in Information. Paste the review notes and the test listing title in Notes. In Play Console, enter the same email and password in App access and include the review notes and test listing title in the access instructions. Use the already verified account for sign-in.
4. Remove the reviewer's uid from both `allow` lists after review.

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
- [ ] Decided whether the community rules, which only sellers accept, are enough or app-wide terms of use are needed for App Store guideline 1.2.

Once the owner checks every box, the `muto` flag may leave the `allow` list.
