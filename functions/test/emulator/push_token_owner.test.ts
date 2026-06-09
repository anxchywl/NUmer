import * as admin from 'firebase-admin';
import functionsTest from 'firebase-functions-test';
import { db } from '../../src/shared/admin';
import { sendNudge } from '../../src/nudges/send_nudge';
import { onPushTokenWrite } from '../../src/nudges/token_owner';

const test = functionsTest();
const nudge = test.wrap(sendNudge);
const written = test.wrap(onPushTokenWrite);

const sentTo: string[][] = [];

function tokenRef(userId: string, tokenId: string) {
  return db.doc(`users/${userId}/fcmTokens/${tokenId}`);
}

// stores the token and then runs the trigger as the platform would
async function register(userId: string, token: string, tokenId = token, data: object = { token }) {
  const ref = tokenRef(userId, tokenId);
  const before = await ref.get();
  await ref.set(data);
  await deliver(userId, tokenId, before, await ref.get());
}

async function deliver(
  userId: string,
  tokenId: string,
  before: FirebaseFirestore.DocumentSnapshot,
  after: FirebaseFirestore.DocumentSnapshot,
) {
  await written(test.makeChange(before, after), { params: { userId, tokenId } });
}

async function tokenIdsOf(userId: string) {
  const snap = await db.collection(`users/${userId}/fcmTokens`).get();
  return snap.docs.map((doc) => doc.id).sort();
}

describe('one owner per push token', () => {
  beforeAll(() => {
    jest.spyOn(admin.messaging(), 'sendEachForMulticast').mockImplementation(async (message) => {
      sentTo.push(message.tokens);
      return {
        successCount: message.tokens.length,
        failureCount: 0,
        responses: message.tokens.map(() => ({ success: true })),
      };
    });
  });

  afterAll(async () => {
    jest.restoreAllMocks();
    test.cleanup();
    await admin.app().delete();
  });

  it('removes the token from the previous user and keeps their other devices', async () => {
    await register('own-a', 'shared-phone');
    await register('own-a', 'own-tablet');

    await register('own-b', 'shared-phone');

    expect(await tokenIdsOf('own-a')).toEqual(['own-tablet']);
    expect(await tokenIdsOf('own-b')).toEqual(['shared-phone']);
  });

  it('leaves the latest owner in place when an older event arrives late', async () => {
    const ref = tokenRef('late-a', 'late-phone');
    const before = await ref.get();
    await ref.set({ token: 'late-phone' });
    const after = await ref.get();
    await register('late-b', 'late-phone');

    await deliver('late-a', 'late-phone', before, after);

    expect(await tokenIdsOf('late-a')).toEqual([]);
    expect(await tokenIdsOf('late-b')).toEqual(['late-phone']);
  });

  it('matches a document of an older app version by its token field', async () => {
    await register('old-a', 'old-phone', 'device-1');

    await register('old-b', 'old-phone');

    expect(await tokenIdsOf('old-a')).toEqual([]);
  });

  it('adds the token field to a document named by its token', async () => {
    await register('bare-a', 'bare-phone');

    await register('bare-b', 'bare-phone', 'bare-phone', { platform: 'iOS' });

    expect((await tokenRef('bare-b', 'bare-phone').get()).data()?.token).toBe('bare-phone');
    expect(await tokenIdsOf('bare-a')).toEqual([]);
  });

  it('ignores the removal of a token document', async () => {
    await register('gone-a', 'gone-phone');
    const ref = tokenRef('gone-a', 'gone-phone');
    const before = await ref.get();
    await ref.delete();

    await deliver('gone-a', 'gone-phone', before, await ref.get());

    expect(await tokenIdsOf('gone-a')).toEqual([]);
  });

  it('looks at no more than 20 holders of a token in one event', async () => {
    const holders = Array.from({ length: 25 }, (_, i) => `many-${String(i).padStart(2, '0')}`);
    await Promise.all(holders.map((userId) => tokenRef(userId, 'busy-phone').set({ token: 'busy-phone' })));

    await register('many-new', 'busy-phone');

    const left = await db.collectionGroup('fcmTokens').get();
    const busy = left.docs.filter((doc) => doc.id === 'busy-phone').map((doc) => doc.ref.parent.parent?.id);
    expect(busy).toContain('many-new');
    expect(busy.length).toBeGreaterThanOrEqual(6);
    expect(busy.length).toBeLessThanOrEqual(7);
  });

  it('delivers a nudge only to the user who holds the phone now', async () => {
    await db.doc('groups/own-g').set({ createdBy: 'nudge-s' });
    for (const userId of ['nudge-s', 'nudge-a', 'nudge-b']) {
      await db.doc(`groups/own-g/members/${userId}`).set({ role: 'member' });
      await db.doc(`users/${userId}`).set({});
    }
    await register('nudge-a', 'nudge-phone');
    await register('nudge-b', 'nudge-phone');
    const send = (targetUserId: string) => nudge({ groupId: 'own-g', targetUserId }, { auth: { uid: 'nudge-s' } });

    await expect(send('nudge-a')).rejects.toMatchObject({ code: 'failed-precondition' });
    await expect(send('nudge-b')).resolves.toEqual({ success: true });

    expect(sentTo).toEqual([['nudge-phone']]);
    const stored = await db.collection('nudges').where('groupId', '==', 'own-g').get();
    expect(stored.docs.map((doc) => doc.data().receiverId)).toEqual(['nudge-b']);
  });
});
