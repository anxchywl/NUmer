import * as functions from 'firebase-functions/v1';
import * as admin from 'firebase-admin';
import { auth, db } from '../shared/admin';
import { requireAppCheck } from '../shared/app_check';
import { assertId } from '../shared/validation';
import { hasRole, mergeRoles, normalizeRoles, rolesOf } from './roles';

const auditTtlMs = 365 * 24 * 3600 * 1000;

async function targetUser(uid: string) {
  try {
    return await auth.getUser(uid);
  } catch (error) {
    if ((error as { code?: string }).code === 'auth/user-not-found') {
      throw new functions.https.HttpsError('not-found', 'No user has this uid.');
    }
    throw error;
  }
}

export const setUserRoles = functions.https.onCall(async (data, context) => {
  requireAppCheck(context, 'setUserRoles');
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'The function must be called while authenticated.');
  }
  const actor = context.auth.uid;
  // a token issued before a demotion still carries the role, so the current claims decide too
  if (
    !hasRole(context.auth.token, 'numer:admin') ||
    !hasRole((await auth.getUser(actor)).customClaims, 'numer:admin')
  ) {
    throw new functions.https.HttpsError('permission-denied', 'Only an administrator can set roles.');
  }

  const uid = assertId(data?.uid, 'uid');
  const roles = normalizeRoles(data?.roles);
  if (uid === actor && !roles.includes('numer:admin')) {
    throw new functions.https.HttpsError('failed-precondition', 'You cannot remove your own administrator role.');
  }

  const { customClaims } = await targetUser(uid);
  const before = rolesOf(customClaims);
  await auth.setCustomUserClaims(uid, mergeRoles(customClaims, roles));
  // an issued token keeps a removed role until the user is forced to sign in again
  if (before.some((role) => !roles.includes(role))) {
    await auth.revokeRefreshTokens(uid);
  }
  await db.collection('roleAudit').add({
    actor,
    target: uid,
    before,
    after: roles,
    at: admin.firestore.FieldValue.serverTimestamp(),
    expiresAt: admin.firestore.Timestamp.fromMillis(Date.now() + auditTtlMs),
  });

  return { roles };
});
