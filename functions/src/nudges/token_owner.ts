import * as functions from 'firebase-functions/v1';
import { db } from '../shared/admin';
import { isStaleEvent } from '../shared/event_age';

type TokenDoc = FirebaseFirestore.DocumentSnapshot;

// bounds one event, a phone is shared by far fewer accounts
const maxHolders = 20;

function isNewer(a: TokenDoc, b: TokenDoc): boolean {
  return a.updateTime!.valueOf() > b.updateTime!.valueOf();
}

function ownerOf(doc: TokenDoc): string | undefined {
  return doc.ref.parent.parent?.id;
}

// the latest write wins, read from current state, so late and repeated events cannot move a token back
export async function keepOneTokenOwner(ref: FirebaseFirestore.DocumentReference): Promise<void> {
  await db.runTransaction(async (txn) => {
    const written = await txn.get(ref);
    if (!written.exists) return;
    const stored: unknown = written.data()?.token;
    const token = stored ?? written.id;
    if (typeof token !== 'string' || token.length === 0) return;

    const holders = db.collectionGroup('fcmTokens').where('token', '==', token).limit(maxHolders);
    const matches = await txn.get(holders);
    const docs: TokenDoc[] = [written, ...matches.docs.filter((doc) => doc.ref.path !== ref.path)];
    const latest = docs.reduce((newest, doc) => (isNewer(doc, newest) ? doc : newest));
    const stale = docs.filter((doc) => ownerOf(doc) !== ownerOf(latest));
    stale.forEach((doc) => txn.delete(doc.ref));
    // the lookup above finds a document only by this field
    if (stored === undefined && !stale.includes(written)) txn.update(ref, { token });
  });
}

export const onPushTokenWrite = functions
  .runWith({ failurePolicy: true })
  .firestore.document('users/{userId}/fcmTokens/{tokenId}')
  .onWrite(async (change, context) => {
    if (!change.after.exists || isStaleEvent(context, 'onPushTokenWrite')) return;
    await keepOneTokenOwner(change.after.ref);
  });
