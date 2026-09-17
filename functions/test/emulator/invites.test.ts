import * as admin from 'firebase-admin';
import functionsTest from 'firebase-functions-test';
import { db } from '../../src/shared/admin';
import { clock } from '../../src/shared/clock';
import { deleteGroupCallable, joinPrivateGroup } from '../../src/groups/callables';
import {
  getGroupInvite,
  joinByInvite,
  missesPerDay,
  previewGroupInvite,
  updateGroupInvite,
} from '../../src/groups/invites';
import { joinsPerDay } from '../../src/groups/join_limit';
import { joinPublicGroup } from '../../src/groups/join_public';

const test = functionsTest();
const noon = Date.UTC(2026, 10, 28, 12);
const day = 24 * 3600 * 1000;
const as = (uid: string) => ({ auth: { uid } });

const get = (uid: string, groupId: string) => test.wrap(getGroupInvite)({ groupId }, as(uid));
const update = (uid: string, groupId: string, change: object) =>
  test.wrap(updateGroupInvite)({ groupId, ...change }, as(uid));
const preview = (uid: string, token: unknown) => test.wrap(previewGroupInvite)({ token }, as(uid));
const join = (uid: string, token: unknown) => test.wrap(joinByInvite)({ token }, as(uid));

const gone = { code: 'not-found' };
const denied = { code: 'permission-denied' };

async function seed(groupId: string, visibility = 'private') {
  const group = db.doc(`groups/${groupId}`);
  await group.set({ name: 'Calculus', description: 'Together', visibility, createdBy: 'own', memberCount: 2 });
  await group.collection('members').doc('own').set({ role: 'admin' });
  await group.collection('members').doc('mem').set({ role: 'member' });
  await db.doc(`users/mem/groupMemberships/${groupId}`).set({ role: 'member' });
}

const count = async (groupId: string) => (await db.doc(`groups/${groupId}`).get()).data()?.memberCount;
const isIn = async (uid: string, groupId: string) =>
  (await db.doc(`groups/${groupId}/members/${uid}`).get()).exists;

describe('group invites', () => {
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

  it('gives a private group one short link for a week', async () => {
    await seed('one');
    const invite = await get('own', 'one');
    expect(invite.token).toMatch(/^[2-9A-HJ-NP-Za-km-z]{8}$/);
    expect(invite).toMatchObject({ lifetimeDays: 7, expiresAtMs: noon + 7 * day });
    expect(await get('own', 'one')).toEqual(invite);
  });

  it('refuses an account that is being deleted', async () => {
    await seed('del');
    await seed('del-pub', 'public');
    await db.doc('groups/del/secrets/settings').set({ joinCode: 'CALC2026' });
    await db.doc('deletedUsers/going').set({ status: 'pending' });
    const { token } = await get('own', 'del');
    const refused = { code: 'failed-precondition' };
    await expect(join('going', token)).rejects.toMatchObject(refused);
    await expect(test.wrap(joinPublicGroup)({ groupId: 'del-pub' }, as('going'))).rejects.toMatchObject(refused);
    await expect(
      test.wrap(joinPrivateGroup)({ groupId: 'del', joinCode: 'CALC2026' }, as('going')),
    ).rejects.toMatchObject(refused);
    expect(await isIn('going', 'del')).toBe(false);
    expect(await count('del')).toBe(2);
  });

  it('lets members share a private group once the owner allows it, and change nothing', async () => {
    await seed('let');
    await db.doc('groups/let').update({ membersInvite: true });
    const invite = await get('own', 'let');
    expect(await get('mem', 'let')).toEqual(invite);
    await expect(get('out', 'let')).rejects.toMatchObject(denied);
    await expect(update('mem', 'let', { reset: true })).rejects.toMatchObject(denied);

    await db.doc('groups/let').update({ membersInvite: false });
    await expect(get('mem', 'let')).rejects.toMatchObject(denied);
  });

  it('lets only admins share a private group and members a public one', async () => {
    await seed('who');
    await seed('who-pub', 'public');
    await expect(get('mem', 'who')).rejects.toMatchObject(denied);
    await expect(get('out', 'who')).rejects.toMatchObject(denied);
    await expect(get('out', 'who-pub')).rejects.toMatchObject(denied);
    await expect(update('mem', 'who-pub', { reset: true })).rejects.toMatchObject(denied);
    await expect(get('own', 'missing')).rejects.toMatchObject(gone);
    await expect(get('mem', 'who-pub')).resolves.toMatchObject({ lifetimeDays: 0, expiresAtMs: null });
  });

  it('shows the group before joining and joins once', async () => {
    await seed('join');
    const { token } = await get('own', 'join');
    expect(await preview('new', token)).toEqual({
      groupId: 'join',
      name: 'Calculus',
      description: 'Together',
      memberCount: 2,
      isPublic: false,
      isMember: false,
    });
    await expect(join('new', token)).resolves.toEqual({ groupId: 'join' });
    await expect(join('new', token)).resolves.toEqual({ groupId: 'join' });
    expect(await count('join')).toBe(3);
    expect((await db.doc('users/new/groupMemberships/join').get()).data()?.role).toBe('member');
    expect((await db.doc('users/new').get()).data()?.groupIds).toEqual(['join']);
    expect(await preview('new', token)).toMatchObject({ isMember: true });
  });

  it('closes the link when its time is over and keeps the choice for the next', async () => {
    await seed('time');
    await get('own', 'time');
    const { token } = await update('own', 'time', { lifetimeDays: 1 });
    now = noon + day - 1;
    await expect(preview('late', token)).resolves.toMatchObject({ groupId: 'time' });
    now = noon + day;
    await expect(preview('late', token)).rejects.toMatchObject(gone);
    await expect(join('late', token)).rejects.toMatchObject(gone);
    expect(await isIn('late', 'time')).toBe(false);
    await expect(preview('mem', token)).resolves.toMatchObject({ isMember: true });
    const next = await get('own', 'time');
    expect(next.token).not.toBe(token);
    expect(next).toMatchObject({ lifetimeDays: 1, expiresAtMs: noon + 2 * day });
    await expect(join('late', token)).rejects.toMatchObject(gone);
  });

  it('changes the time without changing the link', async () => {
    await seed('keep');
    const { token } = await get('own', 'keep');
    await expect(update('own', 'keep', { lifetimeDays: 0 })).resolves.toEqual({
      token,
      lifetimeDays: 0,
      expiresAtMs: null,
    });
    await expect(update('own', 'keep', { lifetimeDays: 3 })).rejects.toMatchObject({ code: 'invalid-argument' });
  });

  it('closes the old link and the old code on a reset', async () => {
    await seed('reset');
    await db.doc('groups/reset/secrets/settings').set({ joinCode: 'OLDCODE1' });
    const { token } = await update('own', 'reset', { lifetimeDays: 30 });
    const next = await update('own', 'reset', { reset: true });
    expect(next.lifetimeDays).toBe(30);
    expect(next.token).not.toBe(token);
    await expect(join('kept', token)).rejects.toMatchObject(gone);
    await expect(
      test.wrap(joinPrivateGroup)({ groupId: 'reset', joinCode: 'OLDCODE1' }, as('kept')),
    ).rejects.toMatchObject(denied);
    await expect(join('kept', next.token)).resolves.toEqual({ groupId: 'reset' });
  });

  it('closes a public link once the group is private', async () => {
    await seed('flip', 'public');
    const { token } = await get('mem', 'flip');
    await db.doc('groups/flip').update({ visibility: 'private' });
    await expect(preview('out', token)).rejects.toMatchObject(gone);
    await expect(join('out', token)).rejects.toMatchObject(gone);
    const next = await get('own', 'flip');
    expect(next).toMatchObject({ lifetimeDays: 7 });
    expect(next.token).not.toBe(token);
  });

  it('closes a private link that members saw while the group was public', async () => {
    await seed('seen');
    const { token } = await get('own', 'seen');
    await db.doc('groups/seen').update({ visibility: 'public' });
    await expect(get('mem', 'seen')).resolves.toMatchObject({ token, expiresAtMs: null });
    await db.doc('groups/seen').update({ visibility: 'private' });
    await expect(join('out', token)).rejects.toMatchObject(gone);
  });

  it('ends with the group', async () => {
    await seed('end');
    const { token } = await get('own', 'end');
    await test.wrap(deleteGroupCallable)({ groupId: 'end' }, as('own'));
    expect((await db.doc(`groupInvites/${token}`).get()).exists).toBe(false);
    await expect(preview('out', token)).rejects.toMatchObject(gone);
  });

  it('makes one link for two admins at the same time', async () => {
    await seed('race');
    const [one, two] = await Promise.all([get('own', 'race'), get('own', 'race')]);
    expect(one.token).toBe(two.token);
    const { size } = await db.collection('groupInvites').where('groupId', '==', 'race').get();
    expect(size).toBe(1);
  });

  it('counts everybody who joins at the same time', async () => {
    await seed('crowd');
    const { token } = await get('own', 'crowd');
    await Promise.all(['a', 'b', 'c', 'd'].map((uid) => join(`crowd-${uid}`, token)));
    expect(await count('crowd')).toBe(6);
  });

  it('stops guessing for the day', async () => {
    await seed('guess');
    const { token } = await get('own', 'guess');
    await db.doc('joinAttempts/invite_bad_20261128').set({ count: missesPerDay - 1 });
    await expect(preview('bad', '22222222')).rejects.toMatchObject(gone);
    await expect(preview('bad', token)).rejects.toMatchObject({ code: 'resource-exhausted' });
    await expect(join('bad', token)).rejects.toMatchObject({ code: 'resource-exhausted' });
    now = noon + day;
    await expect(preview('bad', token)).resolves.toMatchObject({ groupId: 'guess' });
  });

  it('shares the daily limit with public joins', async () => {
    await seed('cap');
    const { token } = await get('own', 'cap');
    await db.doc('joinAttempts/public_capped_20261128').set({ count: joinsPerDay });
    await expect(join('capped', token)).rejects.toMatchObject({ code: 'resource-exhausted' });
    expect(await isIn('capped', 'cap')).toBe(false);
  });

  it.each([undefined, {}, 'a/b', 'short', 'toolongtoken'])('refuses the token %p', async (token) => {
    await expect(preview('u', token)).rejects.toMatchObject({ code: 'invalid-argument' });
    await expect(join('u', token)).rejects.toMatchObject({ code: 'invalid-argument' });
  });

  it('requires a signed-in caller', async () => {
    const code = 'unauthenticated';
    await expect(test.wrap(previewGroupInvite)({ token: '22222222' }, {})).rejects.toMatchObject({ code });
    await expect(test.wrap(getGroupInvite)({ groupId: 'one' }, {})).rejects.toMatchObject({ code });
  });
});
