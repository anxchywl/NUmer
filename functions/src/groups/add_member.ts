import * as admin from 'firebase-admin';
import { db } from '../shared/admin';

type Group = FirebaseFirestore.DocumentSnapshot;

export const membershipRef = (uid: string, groupId: string) =>
  db.collection('users').doc(uid).collection('groupMemberships').doc(groupId);

// the caller has read the group in the same transaction and checked it has no such member
export function addMember(txn: FirebaseFirestore.Transaction, group: Group, uid: string) {
  const { arrayUnion, serverTimestamp } = admin.firestore.FieldValue;
  const joinedAt = serverTimestamp();
  txn.set(group.ref.collection('members').doc(uid), { role: 'member', joinedAt });
  txn.set(membershipRef(uid, group.id), { groupId: group.id, role: 'member', joinedAt });
  txn.set(db.collection('users').doc(uid), { groupIds: arrayUnion(group.id) }, { merge: true });
  txn.update(group.ref, { memberCount: ((group.data()?.memberCount ?? 0) as number) + 1, updatedAt: joinedAt });
}
