import * as functions from 'firebase-functions/v1';
import * as admin from 'firebase-admin';
import { db } from '../shared/admin';
import { requireAppCheck } from '../shared/app_check';
import { clock, utcDayKey } from '../shared/clock';
import { deletionMarkerRef } from '../shared/user_writes';
import { assertId } from '../shared/validation';
import { addMember, membershipRef, refuseDeleted } from './add_member';
import {
  defaultLifetime,
  dropJoinCode,
  inviteRef,
  isInviteOpen,
  isPublic,
  lifetimes,
  readInvites,
  toInvite,
  tokenPattern,
  writeInvite,
} from './invite_store';
import { runJoin } from './contention';
import { countJoin, joinCounterRef } from './join_limit';

export const missesPerDay = 30;
const missTtlMs = 2 * 24 * 3600 * 1000;

type Context = functions.https.CallableContext;
type Snapshot = FirebaseFirestore.DocumentSnapshot;

function callerOf(context: Context, name: string): string {
  requireAppCheck(context, name);
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'The function must be called while authenticated.');
  }
  return context.auth.uid;
}

function assertToken(value: unknown): string {
  if (typeof value === 'string' && tokenPattern.test(value)) return value;
  throw new functions.https.HttpsError('invalid-argument', 'token is invalid.');
}

// admins may share any group, members one that anybody can find or whose owner lets them
function assertMayInvite(group: Snapshot, member: Snapshot, uid: string, adminOnly: boolean) {
  if (!group.exists) throw new functions.https.HttpsError('not-found', 'Group not found');
  const isAdmin = group.data()?.createdBy === uid || member.data()?.role === 'admin';
  if (isAdmin || (!adminOnly && member.exists && (isPublic(group) || group.data()?.membersInvite === true))) return;
  throw new functions.https.HttpsError('permission-denied', 'You cannot invite to this group.');
}

// what the admin chose before, a link from the public time of the group had no end
const lastLifetime = (invites: Snapshot[]): number =>
  invites.find((invite) => invite.data()?.wasPublic !== true)?.data()?.lifetimeDays ?? defaultLifetime;

export const getGroupInvite = functions.https.onCall(async (data, context) => {
  const uid = callerOf(context, 'getGroupInvite');
  const groupRef = db.collection('groups').doc(assertId(data?.groupId, 'groupId'));

  return db.runTransaction(async (txn) => {
    const [group, member] = await txn.getAll(groupRef, groupRef.collection('members').doc(uid));
    assertMayInvite(group, member, uid, false);
    const invites = await readInvites(txn, group.id);
    const open = invites.find((invite) => isInviteOpen(invite, group));
    if (isPublic(group)) {
      if (open?.data()?.wasPublic === true) return toInvite(open);
      // members see it from now on, so it counts as public and closes with the group
      return writeInvite(txn, group, 0, invites, open);
    }
    if (open) return toInvite(open);
    return writeInvite(txn, group, lastLifetime(invites), invites);
  });
});

export const updateGroupInvite = functions.https.onCall(async (data, context) => {
  const uid = callerOf(context, 'updateGroupInvite');
  const groupRef = db.collection('groups').doc(assertId(data?.groupId, 'groupId'));
  const wanted = data?.lifetimeDays;
  if (wanted !== undefined && !lifetimes.includes(wanted)) {
    throw new functions.https.HttpsError('invalid-argument', 'lifetimeDays is invalid.');
  }
  const reset = data?.reset === true;

  return db.runTransaction(async (txn) => {
    const [group, member] = await txn.getAll(groupRef, groupRef.collection('members').doc(uid));
    assertMayInvite(group, member, uid, true);
    const invites = await readInvites(txn, group.id);
    const lifetime = isPublic(group) ? 0 : wanted ?? lastLifetime(invites);
    // a closed link is replaced, so nobody who kept it gets in again
    const kept = reset ? undefined : invites.find((invite) => isInviteOpen(invite, group));
    if (reset) dropJoinCode(txn, group.id);
    return writeInvite(txn, group, lifetime, invites, kept);
  });
});

const missRef = (uid: string) =>
  db.collection('joinAttempts').doc(`invite_${uid}_${utcDayKey(clock.now())}`);

async function assertFewMisses(uid: string) {
  if (((await missRef(uid).get()).data()?.count ?? 0) < missesPerDay) return;
  throw new functions.https.HttpsError('resource-exhausted', 'Too many attempts. Try again tomorrow.');
}

// one answer for unknown, ended, replaced and closed links, so it tells nothing about a group
async function refuse(uid: string): Promise<never> {
  await missRef(uid).set(
    {
      count: admin.firestore.FieldValue.increment(1),
      expiresAt: admin.firestore.Timestamp.fromMillis(clock.now() + missTtlMs),
    },
    { merge: true },
  );
  throw new functions.https.HttpsError('not-found', 'This invite no longer works.');
}

export const previewGroupInvite = functions.https.onCall(async (data, context) => {
  const uid = callerOf(context, 'previewGroupInvite');
  const token = assertToken(data?.token);
  await assertFewMisses(uid);

  const invite = await inviteRef(token).get();
  if (!invite.exists) return refuse(uid);
  const groupId = invite.data()?.groupId as string;
  const [group, membership] = await db.getAll(
    db.collection('groups').doc(groupId),
    membershipRef(uid, groupId),
  );
  // a member finds the way to the group even with an old link
  const isMember = group.exists && membership.exists;
  if (!isMember && !isInviteOpen(invite, group)) return refuse(uid);
  const { name = '', description = '', memberCount = 0 } = group.data() ?? {};
  return { groupId, name, description, memberCount, isPublic: isPublic(group), isMember };
});

export const joinByInvite = functions.https.onCall(async (data, context) => {
  const uid = callerOf(context, 'joinByInvite');
  const token = assertToken(data?.token);
  await assertFewMisses(uid);
  const now = clock.now();

  const groupId = await runJoin(async (txn) => {
    const invite = await txn.get(inviteRef(token));
    if (!invite.exists) return undefined;
    const id = invite.data()?.groupId as string;
    const [group, membership, counter, marker] = await txn.getAll(
      db.collection('groups').doc(id),
      membershipRef(uid, id),
      joinCounterRef(uid, now),
      deletionMarkerRef(uid),
    );
    if (group.exists && membership.exists) return id;
    if (!isInviteOpen(invite, group)) return undefined;
    refuseDeleted(marker);
    countJoin(txn, counter, now);
    addMember(txn, group, uid);
    return id;
  });
  return groupId === undefined ? refuse(uid) : { groupId };
});
