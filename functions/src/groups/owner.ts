import * as admin from 'firebase-admin';
import * as functions from 'firebase-functions/v1';
import { db } from '../shared/admin';
import { requireAppCheck } from '../shared/app_check';
import { deletionMarkerRef } from '../shared/user_writes';
import { assertId } from '../shared/validation';
import { membershipRef } from './add_member';

// the owner gives the group to another member and stays an admin
export const makeGroupOwner = functions.https.onCall(async (data, context) => {
  requireAppCheck(context, 'makeGroupOwner');
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'The function must be called while authenticated.');
  }

  const uid = context.auth.uid;
  const groupId = assertId(data?.groupId, 'groupId');
  const memberId = assertId(data?.memberId, 'memberId');
  const groupRef = db.collection('groups').doc(groupId);
  const memberRef = groupRef.collection('members').doc(memberId);

  await db.runTransaction(async (txn) => {
    const [group, member, user, marker] = await txn.getAll(
      groupRef,
      memberRef,
      db.collection('users').doc(memberId),
      deletionMarkerRef(memberId),
    );
    // one answer for a missing group too, so it tells an outsider nothing
    if (group.get('createdBy') !== uid) {
      throw new functions.https.HttpsError('permission-denied', 'Only the owner can do this.');
    }
    if (memberId === uid) return;
    if (!member.exists || !user.exists || marker.exists) {
      throw new functions.https.HttpsError('failed-precondition', 'This member is no longer here.');
    }
    txn.update(memberRef, { role: 'admin' });
    txn.set(membershipRef(memberId, groupId), { groupId, role: 'admin' }, { merge: true });
    txn.update(groupRef, { createdBy: memberId, updatedAt: admin.firestore.FieldValue.serverTimestamp() });
  });

  return { success: true };
});
