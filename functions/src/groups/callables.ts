import * as functions from 'firebase-functions/v1';
import * as admin from 'firebase-admin';
import { timingSafeEqual } from 'crypto';
import { db } from '../shared/admin';
import { requireAppCheck } from '../shared/app_check';
import { clock, utcDayKey } from '../shared/clock';
import { deletionMarkerRef } from '../shared/user_writes';
import { assertId, assertString } from '../shared/validation';
import { addMember, membershipRef, refuseDeleted } from './add_member';
import { deleteGroupCascade } from './cleanup';

const maxUserAttempts = 5;
const maxGroupAttempts = 50;
const attemptWindowMs = 3600 * 1000;
const attemptTtlMs = 2 * 24 * 3600 * 1000;

function attemptRefs(uid: string, groupId: string) {
  const attempts = db.collection('joinAttempts');
  return {
    user: attempts.doc(`${uid}_${groupId}`),
    group: attempts.doc(`group_${groupId}_${utcDayKey(clock.now())}`),
  };
}

type AttemptRefs = ReturnType<typeof attemptRefs>;

function isWindowOpen(data: FirebaseFirestore.DocumentData | undefined, now: number) {
  const start = data?.windowStart as admin.firestore.Timestamp | undefined;
  return !!start && now - start.toMillis() < attemptWindowMs;
}

// counted before the code is checked so parallel guesses cannot pass the limit
async function reserveAttempt(refs: AttemptRefs) {
  await db.runTransaction(async (txn) => {
    const [userSnap, groupSnap] = await txn.getAll(refs.user, refs.group);
    const now = clock.now();
    const userData = userSnap.data();
    const open = isWindowOpen(userData, now);
    const userCount = open ? userData?.count ?? 0 : 0;
    const groupCount = groupSnap.data()?.count ?? 0;
    if (userCount >= maxUserAttempts || groupCount >= maxGroupAttempts) {
      throw new functions.https.HttpsError('resource-exhausted', 'Too many attempts. Try again later.');
    }

    const expiresAt = admin.firestore.Timestamp.fromMillis(now + attemptTtlMs);
    txn.set(refs.user, {
      count: userCount + 1,
      windowStart: open ? userData?.windowStart : admin.firestore.Timestamp.fromMillis(now),
      expiresAt,
    });
    txn.set(refs.group, { count: groupCount + 1, expiresAt });
  });
}

// an emptied counter is deleted so the window starts at the first wrong code
async function releaseAttempt(refs: AttemptRefs) {
  await db.runTransaction(async (txn) => {
    const snaps = await txn.getAll(refs.user, refs.group);
    for (const snap of snaps) {
      const count = snap.data()?.count ?? 0;
      if (count > 1) {
        txn.update(snap.ref, { count: count - 1 });
      } else {
        txn.delete(snap.ref);
      }
    }
  });
}

function codesMatch(stored: unknown, given: string) {
  if (typeof stored !== 'string') return false;
  const expected = Buffer.from(stored, 'utf8');
  const actual = Buffer.from(given, 'utf8');
  return expected.length === actual.length && timingSafeEqual(expected, actual);
}

export const deleteGroupCallable = functions.https.onCall(async (data, context) => {
  requireAppCheck(context, 'deleteGroupCallable');
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'The function must be called while authenticated.');
  }

  const groupId = assertId(data?.groupId, 'groupId');

  const uid = context.auth.uid;
  const groupRef = db.collection('groups').doc(groupId);
  const groupSnap = await groupRef.get();

  if (!groupSnap.exists) {
    throw new functions.https.HttpsError('not-found', 'Group not found');
  }

  if (groupSnap.data()?.createdBy !== uid) {
    throw new functions.https.HttpsError('permission-denied', 'Only the group creator can delete this group');
  }

  await deleteGroupCascade(groupRef);

  return { success: true };
});

// for versions before invite links
export const joinPrivateGroup = functions.https.onCall(async (data, context) => {
  requireAppCheck(context, 'joinPrivateGroup');
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'The function must be called while authenticated.');
  }

  const groupId = assertId(data?.groupId, 'groupId');
  const joinCode = assertString(data?.joinCode, 'joinCode', 64);

  // Validate join code format (alphanumeric only)
  if (!/^[a-zA-Z0-9]+$/.test(joinCode)) {
    throw new functions.https.HttpsError('invalid-argument', 'Invalid join code format.');
  }

  const uid = context.auth.uid;
  const groupRef = db.collection('groups').doc(groupId);
  const attempts = attemptRefs(uid, groupId);

  await reserveAttempt(attempts);

  let accepted: boolean | undefined;
  try {
    accepted = await db.runTransaction(async (txn) => {
      const groupSnap = await txn.get(groupRef);
      if (!groupSnap.exists) {
        throw new functions.https.HttpsError('not-found', 'Group not found');
      }

      const groupData = groupSnap.data();
      const visibility = groupData?.visibility || 'public';

      if (visibility !== 'private') {
        throw new functions.https.HttpsError('failed-precondition', 'This group is not private. You can join it directly.');
      }

      const [membershipSnap, marker] = await txn.getAll(membershipRef(uid, groupId), deletionMarkerRef(uid));
      if (membershipSnap.exists) {
        return true; // already a member, nothing else to do
      }

      const secret = await txn.get(groupRef.collection('secrets').doc('settings'));
      // groups made since invite links have no code, which reads as a wrong one
      if (!codesMatch(secret.data()?.joinCode, joinCode)) {
        return false;
      }
      refuseDeleted(marker);
      addMember(txn, groupSnap, uid);
      return true;
    });
  } finally {
    // only a wrong code keeps its reserved attempt
    if (accepted !== false) {
      await releaseAttempt(attempts);
    }
  }

  if (!accepted) {
    throw new functions.https.HttpsError('permission-denied', 'Incorrect join code.');
  }

  return { success: true };
});
