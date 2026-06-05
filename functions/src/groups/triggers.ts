import * as functions from 'firebase-functions/v1';
import * as admin from 'firebase-admin';
import { db } from '../shared/admin';
import { isStaleEvent } from '../shared/event_age';

// a retry that arrives after the user joined again finds the member document and leaves it alone
export const onGroupMemberDelete = functions
  .runWith({ failurePolicy: true })
  .firestore.document('groups/{groupId}/members/{memberId}')
  .onDelete(async (_snap, context) => {
    if (isStaleEvent(context, 'onGroupMemberDelete')) return;
    const { groupId, memberId } = context.params;
    const groupRef = db.collection('groups').doc(groupId);
    const userRef = db.collection('users').doc(memberId);

    await db.runTransaction(async (txn) => {
      const [member, user] = await txn.getAll(groupRef.collection('members').doc(memberId), userRef);
      if (member.exists) return;
      txn.delete(userRef.collection('groupMemberships').doc(groupId));
      if (user.exists) txn.update(userRef, { groupIds: admin.firestore.FieldValue.arrayRemove(groupId) });
      txn.delete(groupRef.collection('aggregates').doc(memberId));
    });
  });
