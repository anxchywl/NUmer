import * as admin from 'firebase-admin';
import functionsTest from 'firebase-functions-test';
import { db } from '../../src/shared/admin';
import { sendNudge } from '../../src/nudges/send_nudge';

const test = functionsTest();
const nudge = test.wrap(sendNudge);
const tokenCount = 1201;
const deadToken = (i: number) => i % 100 === 0;

describe('sendNudge tokens', () => {
  const batches: number[] = [];

  beforeAll(async () => {
    jest.spyOn(admin.messaging(), 'sendEachForMulticast').mockImplementation(async (message) => {
      if (message.tokens.length > 500) throw new Error('messaging/invalid-argument');
      batches.push(message.tokens.length);
      const responses = message.tokens.map((token) =>
        deadToken(Number(token.split('-')[1]))
          ? { success: false, error: { code: 'messaging/registration-token-not-registered' } }
          : { success: true },
      );
      const failureCount = responses.filter((r) => !r.success).length;
      return { successCount: responses.length - failureCount, failureCount, responses } as any;
    });

    await db.doc('groups/tok-g').set({ createdBy: 'tok-s' });
    await db.doc('groups/tok-g/members/tok-s').set({ role: 'member' });
    await db.doc('groups/tok-g/members/tok-t').set({ role: 'member' });
    await db.doc('users/tok-s').set({ profileName: 'S' });
    await db.doc('users/tok-t').set({ profileName: 'T' });
    const writer = db.bulkWriter();
    for (let i = 0; i < tokenCount; i++) {
      // the document id is not the token, as with an older app version
      writer.set(db.doc(`users/tok-t/fcmTokens/device-${i}`), { token: `token-${i}` });
    }
    await writer.close();
  });

  afterAll(async () => {
    jest.restoreAllMocks();
    test.cleanup();
    await admin.app().delete();
  });

  it('sends to every token in batches of 500 and removes the dead documents', async () => {
    await expect(nudge({ groupId: 'tok-g', targetUserId: 'tok-t' }, { auth: { uid: 'tok-s' } })).resolves.toEqual({
      success: true,
    });

    expect(batches).toEqual([500, 500, 201]);
    const left = await db.collection('users/tok-t/fcmTokens').get();
    const dead = Array.from({ length: tokenCount }, (_, i) => i).filter(deadToken);
    expect(left.size).toBe(tokenCount - dead.length);
    expect(left.docs.map((doc) => doc.id)).not.toContain('device-100');
    expect(left.docs.map((doc) => doc.id)).toContain('device-101');
  });
});
