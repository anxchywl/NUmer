import * as admin from 'firebase-admin';
import functionsTest from 'firebase-functions-test';
import { db } from '../../src/shared/admin';
import { clock } from '../../src/shared/clock';
import { joinPublicGroup } from '../../src/groups/join_public';
import { joinsPerDay } from '../../src/groups/join_limit';

const test = functionsTest();
const join = test.wrap(joinPublicGroup);
const noon = Date.UTC(2026, 10, 28, 12);

function attempt(uid: string, groupId: string) {
  return join({ groupId }, { auth: { uid } });
}

async function seedGroups(prefix: string, count: number, visibility = 'public') {
  for (let i = 0; i < count; i++) {
    await db.doc(`groups/${prefix}${i}`).set({ name: 'G', visibility, createdBy: 'owner', memberCount: 1 });
  }
}

describe('joinPublicGroup', () => {
  let now = noon;

  beforeAll(() => {
    jest.spyOn(clock, 'now').mockImplementation(() => now);
  });

  beforeEach(() => {
    now = noon;
  });

  afterAll(async () => {
    jest.restoreAllMocks();
    test.cleanup();
    await admin.app().delete();
  });

  it('adds the member, the membership, the index and the count', async () => {
    await seedGroups('add-g', 1);
    await db.doc('users/add-u').set({ profileName: 'A' });

    await expect(attempt('add-u', 'add-g0')).resolves.toEqual({ success: true });

    expect((await db.doc('groups/add-g0/members/add-u').get()).data()?.role).toBe('member');
    expect((await db.doc('users/add-u/groupMemberships/add-g0').get()).data()?.role).toBe('member');
    expect((await db.doc('users/add-u').get()).data()?.groupIds).toEqual(['add-g0']);
    expect((await db.doc('groups/add-g0').get()).data()?.memberCount).toBe(2);
  });

  it('does not count a group the user already belongs to', async () => {
    await seedGroups('again-g', 1);
    await attempt('again-u', 'again-g0');

    await expect(attempt('again-u', 'again-g0')).resolves.toEqual({ success: true });

    expect((await db.doc('groups/again-g0').get()).data()?.memberCount).toBe(2);
    expect((await db.doc('joinAttempts/public_again-u_20261128').get()).data()?.count).toBe(1);
  });

  it('refuses joins past the daily limit and allows them the next day', async () => {
    await seedGroups('cap-g', joinsPerDay + 1);
    for (let i = 0; i < joinsPerDay; i++) {
      await expect(attempt('cap-u', `cap-g${i}`)).resolves.toEqual({ success: true });
    }

    await expect(attempt('cap-u', `cap-g${joinsPerDay}`)).rejects.toMatchObject({
      code: 'resource-exhausted',
    });
    expect((await db.doc(`groups/cap-g${joinsPerDay}/members/cap-u`).get()).exists).toBe(false);

    now = noon + 24 * 3600 * 1000;
    await expect(attempt('cap-u', `cap-g${joinsPerDay}`)).resolves.toEqual({ success: true });
  });

  it('refuses a private group and a missing one', async () => {
    await seedGroups('priv-g', 1, 'private');

    await expect(attempt('priv-u', 'priv-g0')).rejects.toMatchObject({ code: 'failed-precondition' });
    await expect(attempt('priv-u', 'missing-g')).rejects.toMatchObject({ code: 'not-found' });
    expect((await db.doc('joinAttempts/public_priv-u_20261128').get()).exists).toBe(false);
  });

  it('requires a signed-in caller and a valid id', async () => {
    await expect(join({ groupId: 'x' }, {})).rejects.toMatchObject({ code: 'unauthenticated' });
    await expect(attempt('id-u', 'a/b')).rejects.toMatchObject({ code: 'invalid-argument' });
  });
});
