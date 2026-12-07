import * as functions from 'firebase-functions/v1';
import * as admin from 'firebase-admin';
import { db } from '../shared/admin';
import { requireAppCheck } from '../shared/app_check';
import { clock, utcDayKey } from '../shared/clock';
import { assertId } from '../shared/validation';

export const publicJoinsPerDay = 10;
const counterTtlMs = 2 * 24 * 3600 * 1000;

// counted in the join transaction so parallel joins cannot pass the limit
export const joinPublicGroup = functions.https.onCall(async (data, context) => {
  requireAppCheck(context, 'joinPublicGroup');
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'The function must be called while authenticated.');
  }

  const groupId = assertId(data?.groupId, 'groupId');
  const uid = context.auth.uid;
  const now = clock.now();
  const groupRef = db.collection('groups').doc(groupId);
  const membershipRef = db.collection('users').doc(uid).collection('groupMemberships').doc(groupId);
  const counterRef = db.collection('joinAttempts').doc(`public_${uid}_${utcDayKey(now)}`);

  await db.runTransaction(async (txn) => {
    const [groupSnap, membershipSnap, counterSnap] = await txn.getAll(groupRef, membershipRef, counterRef);
    if (!groupSnap.exists) {
      throw new functions.https.HttpsError('not-found', 'Group not found');
    }
    const groupData = groupSnap.data() ?? {};
    if ((groupData.visibility ?? 'public') !== 'public') {
      throw new functions.https.HttpsError('failed-precondition', 'This group is private.');
    }
    if (membershipSnap.exists) return;

    const count = (counterSnap.data()?.count ?? 0) as number;
    if (count >= publicJoinsPerDay) {
      throw new functions.https.HttpsError('resource-exhausted', 'Too many groups joined today. Try again tomorrow.');
    }

    const joinedAt = admin.firestore.FieldValue.serverTimestamp();
    txn.set(groupRef.collection('members').doc(uid), { role: 'member', joinedAt });
    txn.set(membershipRef, { groupId, role: 'member', joinedAt });
    txn.set(
      db.collection('users').doc(uid),
      { groupIds: admin.firestore.FieldValue.arrayUnion(groupId) },
      { merge: true },
    );
    txn.update(groupRef, { memberCount: ((groupData.memberCount ?? 0) as number) + 1, updatedAt: joinedAt });
    txn.set(counterRef, {
      count: count + 1,
      expiresAt: admin.firestore.Timestamp.fromMillis(now + counterTtlMs),
    });
  });

  return { success: true };
});
