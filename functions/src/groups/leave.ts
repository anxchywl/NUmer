import * as admin from 'firebase-admin';
import * as functions from 'firebase-functions/v1';
import { randomInt } from 'crypto';
import { db } from '../shared/admin';
import { requireAppCheck } from '../shared/app_check';
import { deletionMarkerRef } from '../shared/user_writes';
import { assertId } from '../shared/validation';
import { membershipRef } from './add_member';
import { deleteGroupCascade } from './cleanup';

const checkedAtOnce = 20;

type Txn = FirebaseFirestore.Transaction;
type Member = FirebaseFirestore.QueryDocumentSnapshot;
type Outcome = 'left' | 'emptied' | 'missing';

function shuffled<T>(items: T[]): T[] {
  const result = [...items];
  for (let i = result.length - 1; i > 0; i--) {
    const j = randomInt(i + 1);
    [result[i], result[j]] = [result[j], result[i]];
  }
  return result;
}

// a random admin, then a random member, and nobody whose account is gone or going
async function findSuccessor(txn: Txn, others: Member[]): Promise<Member | undefined> {
  const isAdmin = (member: Member) => member.get('role') === 'admin';
  const candidates = [
    ...shuffled(others.filter(isAdmin)),
    ...shuffled(others.filter((member) => !isAdmin(member))),
  ];
  for (let i = 0; i < candidates.length; i += checkedAtOnce) {
    const some = candidates.slice(i, i + checkedAtOnce);
    const users = await txn.getAll(...some.map(({ id }) => db.collection('users').doc(id)));
    const markers = await txn.getAll(...some.map(({ id }) => deletionMarkerRef(id)));
    const found = some.find((_, j) => users[j].exists && !markers[j].exists);
    if (found) return found;
  }
  return undefined;
}

// somebody who joined again in the meantime keeps the new membership
async function dropMembership(uid: string, groupRef: FirebaseFirestore.DocumentReference) {
  const groupId = groupRef.id;
  await db.runTransaction(async (txn) => {
    const [member, user] = await txn.getAll(
      groupRef.collection('members').doc(uid),
      db.collection('users').doc(uid),
    );
    if (member.exists) return;
    txn.delete(membershipRef(uid, groupId));
    if (user.exists) txn.update(user.ref, { groupIds: admin.firestore.FieldValue.arrayRemove(groupId) });
  });
}

// the members are read in the transaction, so a successor who leaves at the same moment is seen
async function leave(uid: string, groupRef: FirebaseFirestore.DocumentReference): Promise<Outcome> {
  return db.runTransaction(async (txn) => {
    const memberRef = groupRef.collection('members').doc(uid);
    const [group, member] = await txn.getAll(groupRef, memberRef);
    if (!group.exists) return 'missing';

    const isOwner = group.get('createdBy') === uid;
    let successor: Member | undefined;
    if (isOwner) {
      const members = await txn.get(groupRef.collection('members'));
      successor = await findSuccessor(txn, members.docs.filter(({ id }) => id !== uid));
      if (!successor) {
        // gone at once, so nobody can join while the rest is cleaned up
        txn.delete(groupRef);
        return 'emptied';
      }
    }

    txn.delete(memberRef);
    txn.delete(groupRef.collection('aggregates').doc(uid));
    if (successor) {
      txn.update(successor.ref, { role: 'admin' });
      txn.set(membershipRef(successor.id, groupRef.id), { groupId: groupRef.id, role: 'admin' }, { merge: true });
    }
    if (member.exists || successor) {
      const count = (group.get('memberCount') ?? 1) as number;
      txn.update(groupRef, {
        ...(successor ? { createdBy: successor.id } : {}),
        ...(member.exists ? { memberCount: Math.max(0, count - 1) } : {}),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    }
    return 'left';
  });
}

// for an account that goes away, a repeat finishes whatever broke off
export async function leaveForGood(uid: string, groupId: string) {
  const groupRef = db.collection('groups').doc(groupId);
  if ((await leave(uid, groupRef)) !== 'left') await deleteGroupCascade(groupRef);
  await dropMembership(uid, groupRef);
}

// may be called again after a lost answer, somebody who already left only gets tidied up
export const leaveGroup = functions.https.onCall(async (data, context) => {
  requireAppCheck(context, 'leaveGroup');
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'The function must be called while authenticated.');
  }

  const uid = context.auth.uid;
  const groupId = assertId(data?.groupId, 'groupId');
  const groupRef = db.collection('groups').doc(groupId);

  const outcome = await leave(uid, groupRef);
  // a clean-up that broke off is finished by the next try, while the membership still says so
  const isUnfinished = outcome === 'missing' && (await membershipRef(uid, groupId).get()).exists;
  if (outcome === 'emptied' || isUnfinished) await deleteGroupCascade(groupRef);
  await dropMembership(uid, groupRef);

  return { success: true, deleted: outcome === 'emptied' || isUnfinished };
});
