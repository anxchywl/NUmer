import * as functions from 'firebase-functions/v1';
import * as admin from 'firebase-admin';
import { randomInt } from 'crypto';
import { db } from '../shared/admin';
import { requireAppCheck } from '../shared/app_check';
import { clock, utcDayKey } from '../shared/clock';
import { assertId } from '../shared/validation';
import { nudgeData } from './nudge_data';
import { nudgeLanguage, nudgeText } from './nudge_text';
import { PushToken, pushTokens, sendToTokens } from './push_tokens';
import { sanitizeDisplayName } from './sanitize';

const nudgeCooldownMs = 3600 * 1000;
const dailyNudgeLimit = 30;
const nudgeLimitTtlMs = 2 * 24 * 3600 * 1000;
const nudgeTtlMs = 7 * 24 * 3600 * 1000;
const maxNotificationId = 100000;

async function consumeNudgeLimit(senderId: string, targetUserId: string) {
  const limits = db.collection('nudgeLimits');
  const now = clock.now();
  const pairRef = limits.doc(`${senderId}_${targetUserId}`);
  const dayRef = limits.doc(`day_${senderId}_${utcDayKey(now)}`);

  await db.runTransaction(async (txn) => {
    const [pairSnap, daySnap] = await txn.getAll(pairRef, dayRef);
    const lastAt = pairSnap.data()?.lastAt as admin.firestore.Timestamp | undefined;
    if (lastAt && now - lastAt.toMillis() < nudgeCooldownMs) {
      throw new functions.https.HttpsError('resource-exhausted', 'You already nudged this person. Try again later.');
    }
    const count = daySnap.data()?.count ?? 0;
    if (count >= dailyNudgeLimit) {
      throw new functions.https.HttpsError('resource-exhausted', 'Daily nudge limit reached.');
    }
    const expiresAt = admin.firestore.Timestamp.fromMillis(now + nudgeLimitTtlMs);
    txn.set(pairRef, { lastAt: admin.firestore.Timestamp.fromMillis(now), expiresAt });
    txn.set(dayRef, { count: count + 1, expiresAt });
  });
}

// a push that fails is not lost, the app shows the stored copy when it opens
async function push(tokens: PushToken[], uid: string, message: Parameters<typeof sendToTokens>[1]): Promise<number> {
  try {
    const delivered = await sendToTokens(tokens, message);
    if (delivered === 0) functions.logger.info(`0 devices received push. Nudge is saved in Firestore for ${uid}.`);
    return delivered;
  } catch (error) {
    functions.logger.error('nudge_push_failed', error);
    return 0;
  }
}

export const sendNudge = functions.https.onCall(async (data, context) => {
  requireAppCheck(context, 'sendNudge');
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'Must be authenticated.');
  }

  const groupId = assertId(data?.groupId, 'groupId');
  const targetUserId = assertId(data?.targetUserId, 'targetUserId');
  const senderId = context.auth.uid;

  if (targetUserId === senderId) {
    throw new functions.https.HttpsError('failed-precondition', 'You cannot nudge yourself.');
  }

  const groupRef = db.collection('groups').doc(groupId);
  const [groupSnap, senderMembershipSnap, targetMembershipSnap, targetProfileSnap, senderProfileSnap, targetTokensSnap] = await Promise.all([
    groupRef.get(),
    groupRef.collection('members').doc(senderId).get(),
    groupRef.collection('members').doc(targetUserId).get(),
    db.collection('users').doc(targetUserId).get(),
    db.collection('users').doc(senderId).get(),
    db.collection('users').doc(targetUserId).collection('fcmTokens').get(),
  ]);

  if (!groupSnap.exists) {
    throw new functions.https.HttpsError('not-found', 'Group not found.');
  }
  if (!senderMembershipSnap.exists || !targetMembershipSnap.exists) {
    throw new functions.https.HttpsError('permission-denied', 'Both users must be members of this group.');
  }
  if (groupSnap.data()?.nudges === false) {
    throw new functions.https.HttpsError('failed-precondition', 'Nudges are off in this group.');
  }
  if (!targetProfileSnap.exists) {
    throw new functions.https.HttpsError('not-found', 'Target profile not found.');
  }

  const targetData = targetProfileSnap.data() || {};
  const senderData = senderProfileSnap.data() || {};

  const allowsNudges = targetData.allowNudges !== false;
  if (!allowsNudges) {
    throw new functions.https.HttpsError('failed-precondition', 'This member has disabled nudges.');
  }

  const tokens = pushTokens(targetTokensSnap);
  if (tokens.length == 0) {
    throw new functions.https.HttpsError('failed-precondition', 'This member cannot receive nudges right now.');
  }

  const { title, body } = nudgeText(
    nudgeLanguage(targetData.language),
    sanitizeDisplayName(senderData.profileName) || sanitizeDisplayName(senderData.displayName),
  );

  try {
    await consumeNudgeLimit(senderId, targetUserId);

    // the same number on the push and on the stored copy, so a phone never shows both
    const notificationId = randomInt(maxNotificationId);
    const delivered = await push(tokens, targetUserId, {
      notification: { title, body },
      data: { ...nudgeData(groupId, senderId, targetUserId), notificationId: `${notificationId}` },
      android: { notification: { tag: `${notificationId}` } },
      apns: { headers: { 'apns-collapse-id': `${notificationId}` } },
    });

    // stored after the push, so an open app does not show it before it is known to be delivered
    await db.collection('nudges').add({
      senderId,
      receiverId: targetUserId,
      groupId,
      title,
      body,
      notificationId,
      timestamp: admin.firestore.FieldValue.serverTimestamp(),
      expiresAt: admin.firestore.Timestamp.fromMillis(clock.now() + nudgeTtlMs),
      status: delivered > 0 ? 'delivered' : 'pending',
    });

    return { success: true };
  } catch (err) {
    if (err instanceof functions.https.HttpsError) {
      throw err;
    }
    functions.logger.error('Failed to process nudge', err);
    throw new functions.https.HttpsError('internal', 'Failed to send nudge.');
  }
});
