import * as functions from 'firebase-functions/v1';
import * as admin from 'firebase-admin';
import { db } from '../shared/admin';
import { utcDayKey } from '../shared/clock';

export const joinsPerDay = 10;
const counterTtlMs = 2 * 24 * 3600 * 1000;

export const joinCounterRef = (uid: string, now: number) =>
  db.collection('joinAttempts').doc(`public_${uid}_${utcDayKey(now)}`);

// counted in the join transaction so parallel joins cannot pass the limit
export function countJoin(
  txn: FirebaseFirestore.Transaction,
  counter: FirebaseFirestore.DocumentSnapshot,
  now: number,
) {
  const count = (counter.data()?.count ?? 0) as number;
  if (count >= joinsPerDay) {
    throw new functions.https.HttpsError('resource-exhausted', 'Too many groups joined today. Try again tomorrow.');
  }
  txn.set(counter.ref, {
    count: count + 1,
    expiresAt: admin.firestore.Timestamp.fromMillis(now + counterTtlMs),
  });
}
