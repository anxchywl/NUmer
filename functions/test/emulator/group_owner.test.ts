import * as admin from 'firebase-admin';
import functionsTest from 'firebase-functions-test';
import { db } from '../../src/shared/admin';
import { makeGroupOwner } from '../../src/groups/owner';

const test = functionsTest();
const give = (uid: string, groupId: string, memberId: string) =>
  test.wrap(makeGroupOwner)({ groupId, memberId }, { auth: { uid } });

async function seed(groupId: string) {
  await db.doc(`groups/${groupId}`).set({ visibility: 'private', createdBy: `${groupId}-own`, memberCount: 3 });
  for (const [name, role] of [['own', 'admin'], ['adm', 'admin'], ['mem', 'member']]) {
    const uid = `${groupId}-${name}`;
    await db.doc(`users/${uid}`).set({ groupIds: [groupId] });
    await db.doc(`users/${uid}/groupMemberships/${groupId}`).set({ groupId, role });
    await db.doc(`groups/${groupId}/members/${uid}`).set({ role });
  }
}

const read = async (path: string) => (await db.doc(path).get()).data();

describe('makeGroupOwner', () => {
  afterAll(async () => {
    test.cleanup();
    await admin.app().delete();
  });

  it('gives the group to a member and keeps the old owner as an admin', async () => {
    await seed('give');

    await expect(give('give-own', 'give', 'give-mem')).resolves.toEqual({ success: true });

    expect(await read('groups/give')).toMatchObject({ createdBy: 'give-mem', memberCount: 3 });
    expect((await read('groups/give/members/give-mem'))?.role).toBe('admin');
    expect((await read('users/give-mem/groupMemberships/give'))?.role).toBe('admin');
    expect((await read('groups/give/members/give-own'))?.role).toBe('admin');
  });

  it('is refused to everybody but the owner', async () => {
    await seed('deny');
    for (const uid of ['deny-adm', 'deny-mem', 'outsider']) {
      await expect(give(uid, 'deny', 'deny-mem')).rejects.toMatchObject({ code: 'permission-denied' });
    }
    await expect(give('deny-own', 'missing', 'deny-mem')).rejects.toMatchObject({ code: 'permission-denied' });
    await expect(test.wrap(makeGroupOwner)({ groupId: 'deny', memberId: 'deny-mem' }, {})).rejects.toMatchObject({
      code: 'unauthenticated',
    });
    expect((await read('groups/deny'))?.createdBy).toBe('deny-own');
  });

  it('is refused for somebody outside or whose account goes away', async () => {
    await seed('gone');
    await db.doc('users/gone-adm').delete();
    await db.doc('deletedUsers/gone-mem').set({ status: 'pending' });
    for (const memberId of ['gone-adm', 'gone-mem', 'outsider']) {
      await expect(give('gone-own', 'gone', memberId)).rejects.toMatchObject({ code: 'failed-precondition' });
    }
    expect((await read('groups/gone'))?.createdBy).toBe('gone-own');
  });
});
