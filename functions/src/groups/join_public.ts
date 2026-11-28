import * as functions from 'firebase-functions/v1';
import { db } from '../shared/admin';
import { requireAppCheck } from '../shared/app_check';
import { clock } from '../shared/clock';
import { deletionMarkerRef } from '../shared/user_writes';
import { assertId } from '../shared/validation';
import { addMember, membershipRef, refuseDeleted } from './add_member';
import { runJoin } from './contention';
import { countJoin, joinCounterRef } from './join_limit';

export const joinPublicGroup = functions.https.onCall(async (data, context) => {
  requireAppCheck(context, 'joinPublicGroup');
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'The function must be called while authenticated.');
  }

  const groupId = assertId(data?.groupId, 'groupId');
  const uid = context.auth.uid;
  const now = clock.now();

  await runJoin(async (txn) => {
    const [group, membership, counter, marker] = await txn.getAll(
      db.collection('groups').doc(groupId),
      membershipRef(uid, groupId),
      joinCounterRef(uid, now),
      deletionMarkerRef(uid),
    );
    if (!group.exists) {
      throw new functions.https.HttpsError('not-found', 'Group not found');
    }
    if ((group.data()?.visibility ?? 'public') !== 'public') {
      throw new functions.https.HttpsError('failed-precondition', 'This group is private.');
    }
    if (membership.exists) return;
    refuseDeleted(marker);
    countJoin(txn, counter, now);
    addMember(txn, group, uid);
  });

  return { success: true };
});
