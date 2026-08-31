import * as admin from 'firebase-admin';
import functionsTest from 'firebase-functions-test';
import { db } from '../../src/shared/admin';
import { joinPublicGroup } from '../../src/groups/join_public';
import { leaveGroup } from '../../src/groups/leave';

const test = functionsTest();
const leave = (uid: string, groupId: string) => test.wrap(leaveGroup)({ groupId }, { auth: { uid } });

type Roles = Record<string, 'admin' | 'member'>;

// every user id carries the group id, so tests share nobody
async function seed(groupId: string, roles: Roles, owner = 'own') {
  await db.doc(`groups/${groupId}`).set({
    name: 'Calculus',
    visibility: 'public',
    createdBy: `${groupId}-${owner}`,
    memberCount: Object.keys(roles).length,
  });
  for (const [name, role] of Object.entries(roles)) {
    const uid = `${groupId}-${name}`;
    await db.doc(`users/${uid}`).set({ groupIds: [groupId, 'kept'] });
    await db.doc(`users/${uid}/groupMemberships/${groupId}`).set({ groupId, role });
    await db.doc(`groups/${groupId}/members/${uid}`).set({ role });
    await db.doc(`groups/${groupId}/aggregates/${uid}`).set({ totals: {} });
  }
}

const read = async (path: string) => (await db.doc(path).get()).data();
const groupOf = (groupId: string) => read(`groups/${groupId}`);

async function expectGone(uid: string, groupId: string) {
  expect(await read(`groups/${groupId}/members/${uid}`)).toBeUndefined();
  expect(await read(`groups/${groupId}/aggregates/${uid}`)).toBeUndefined();
  expect(await read(`users/${uid}/groupMemberships/${groupId}`)).toBeUndefined();
  expect((await read(`users/${uid}`))?.groupIds).toEqual(['kept']);
}

describe('leaveGroup', () => {
  afterAll(async () => {
    test.cleanup();
    await admin.app().delete();
  });

  it('lets a member go and keeps the owner', async () => {
    await seed('plain', { own: 'admin', mem: 'member' });

    await expect(leave('plain-mem', 'plain')).resolves.toEqual({ success: true, deleted: false });

    await expectGone('plain-mem', 'plain');
    expect(await groupOf('plain')).toMatchObject({ createdBy: 'plain-own', memberCount: 1 });
  });

  it('hands the group of an owner to an admin before any member', async () => {
    await seed('heir', { own: 'admin', a: 'member', b: 'member', adm: 'admin', c: 'member' });

    await expect(leave('heir-own', 'heir')).resolves.toEqual({ success: true, deleted: false });

    await expectGone('heir-own', 'heir');
    expect(await groupOf('heir')).toMatchObject({ createdBy: 'heir-adm', memberCount: 4 });
    expect((await read('groups/heir/members/heir-a'))?.role).toBe('member');
  });

  it('makes a member the owner and an admin when there is no other admin', async () => {
    await seed('rise', { own: 'admin', a: 'member', b: 'member' });

    await leave('rise-own', 'rise');

    const owner = (await groupOf('rise'))?.createdBy;
    expect(['rise-a', 'rise-b']).toContain(owner);
    expect((await read(`groups/rise/members/${owner}`))?.role).toBe('admin');
    expect((await read(`users/${owner}/groupMemberships/rise`))?.role).toBe('admin');
  });

  it('passes over accounts that are gone or being deleted', async () => {
    await seed('ghost', { own: 'admin', gone: 'admin', going: 'admin', mem: 'member' });
    await db.doc('users/ghost-gone').delete();
    await db.doc('deletedUsers/ghost-going').set({ status: 'pending' });

    await leave('ghost-own', 'ghost');

    expect((await groupOf('ghost'))?.createdBy).toBe('ghost-mem');
  });

  it('deletes a group with nobody left to own it', async () => {
    await seed('alone', { own: 'admin' });
    await db.doc('groupInvites/aloneLnk').set({ groupId: 'alone' });

    await expect(leave('alone-own', 'alone')).resolves.toEqual({ success: true, deleted: true });

    await expectGone('alone-own', 'alone');
    expect(await groupOf('alone')).toBeUndefined();
    expect(await read('groupInvites/aloneLnk')).toBeUndefined();
  });

  it('changes nothing more when it is called again', async () => {
    await seed('twice', { own: 'admin', adm: 'admin' });
    await leave('twice-own', 'twice');

    await expect(leave('twice-own', 'twice')).resolves.toEqual({ success: true, deleted: false });

    expect(await groupOf('twice')).toMatchObject({ createdBy: 'twice-adm', memberCount: 1 });
  });

  it('finishes a deletion that broke off after the group was gone', async () => {
    await seed('broken', { own: 'admin' });
    await db.doc('groups/broken').delete();

    await expect(leave('broken-own', 'broken')).resolves.toEqual({ success: true, deleted: true });

    await expectGone('broken-own', 'broken');
  });

  it('hands on a group whose owner has no member document', async () => {
    await seed('odd', { own: 'admin', adm: 'admin' });
    await db.doc('groups/odd/members/odd-own').delete();
    await db.doc('groups/odd').update({ memberCount: 1 });

    await leave('odd-own', 'odd');

    expect(await groupOf('odd')).toMatchObject({ createdBy: 'odd-adm', memberCount: 1 });
  });

  it('keeps an owner who is still there when everybody else leaves at once', async () => {
    await seed('race', { own: 'admin', a: 'admin', b: 'admin', stay: 'member' });

    await Promise.all(['own', 'a', 'b'].map((name) => leave(`race-${name}`, 'race')));

    expect(await groupOf('race')).toMatchObject({ createdBy: 'race-stay', memberCount: 1 });
    expect((await read('groups/race/members/race-stay'))?.role).toBe('admin');
  });

  it('either keeps somebody who joins at the last moment or refuses them', async () => {
    await seed('late', { own: 'admin' });
    await db.doc('users/late-new').set({ groupIds: [] });

    const joining = test.wrap(joinPublicGroup)({ groupId: 'late' }, { auth: { uid: 'late-new' } });
    const [, joined] = await Promise.allSettled([leave('late-own', 'late'), joining]);

    const group = await groupOf('late');
    if (joined.status === 'fulfilled') expect(group).toMatchObject({ createdBy: 'late-new', memberCount: 1 });
    else expect(group).toBeUndefined();
  });

  it('requires a signed-in caller and a valid id', async () => {
    await expect(test.wrap(leaveGroup)({ groupId: 'x' }, {})).rejects.toMatchObject({ code: 'unauthenticated' });
    await expect(leave('u', 'a/b')).rejects.toMatchObject({ code: 'invalid-argument' });
  });
});
