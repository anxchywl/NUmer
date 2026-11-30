import * as admin from 'firebase-admin';
import functionsTest from 'firebase-functions-test';
import { db } from '../../src/shared/admin';
import { clock } from '../../src/shared/clock';
import { sendNudge } from '../../src/nudges/send_nudge';

const test = functionsTest();
const nudge = test.wrap(sendNudge);
const now = Date.UTC(2026, 10, 28, 12);

const stored = async (receiverId: string) =>
  (await db.collection('nudges').where('receiverId', '==', receiverId).get()).docs.map((doc) => doc.data());

describe('sendNudge delivery', () => {
  let answer: () => boolean;
  let messages: admin.messaging.MulticastMessage[];
  // what was stored at the moment the push went out
  let storedAtPush: number;

  beforeAll(async () => {
    jest.spyOn(clock, 'now').mockReturnValue(now);
    jest.spyOn(admin.messaging(), 'sendEachForMulticast').mockImplementation(async (message) => {
      messages.push(message);
      storedAtPush = (await db.collection('nudges').get()).size;
      const success = answer();
      return {
        successCount: success ? 1 : 0,
        failureCount: success ? 0 : 1,
        responses: [success ? { success } : { success, error: { code: 'messaging/internal-error' } }],
      } as any;
    });
    await db.doc('groups/del-g').set({ createdBy: 'del-s' });
    await db.doc('groups/del-g/members/del-s').set({ role: 'member' });
    await db.doc('users/del-s').set({ profileName: 'Aru' });
    for (const uid of ['del-a', 'del-b', 'del-c']) {
      await db.doc(`groups/del-g/members/${uid}`).set({ role: 'member' });
      await db.doc(`users/${uid}`).set({ language: 'kk' });
      await db.doc(`users/${uid}/fcmTokens/token-${uid}`).set({ token: `token-${uid}` });
    }
  });

  beforeEach(() => {
    messages = [];
  });

  afterAll(async () => {
    jest.restoreAllMocks();
    test.cleanup();
    await admin.app().delete();
  });

  const send = (targetUserId: string) => nudge({ groupId: 'del-g', targetUserId }, { auth: { uid: 'del-s' } });

  it('marks a pushed nudge as delivered and gives both copies one id', async () => {
    answer = () => true;
    await send('del-a');

    const [copy] = await stored('del-a');
    const id = `${copy.notificationId}`;
    expect(storedAtPush).toBe(0);
    expect(copy).toMatchObject({ status: 'delivered', title: 'Ескерту' });
    expect(copy.expiresAt.toMillis()).toBe(now + 7 * 24 * 3600 * 1000);
    expect(messages[0].data).toMatchObject({ notificationId: id, type: 'nudge' });
    expect(messages[0].android?.notification?.tag).toBe(id);
    expect(messages[0].apns?.headers?.['apns-collapse-id']).toBe(id);
  });

  it('leaves a nudge no phone took for the next start of the app', async () => {
    answer = () => false;
    await send('del-b');

    expect(await stored('del-b')).toMatchObject([{ status: 'pending' }]);
  });

  it('keeps the nudge when the push service fails', async () => {
    answer = () => {
      throw new Error('unreachable');
    };
    await expect(send('del-c')).resolves.toEqual({ success: true });

    expect(await stored('del-c')).toMatchObject([{ status: 'pending' }]);
  });
});
