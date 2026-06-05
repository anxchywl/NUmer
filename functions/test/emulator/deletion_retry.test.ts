import functionsTest from 'firebase-functions-test';
import * as admin from 'firebase-admin';
import { auth, db } from '../../src/shared/admin';
import { deleteAccountCallable } from '../../src/account/delete_account';
import { purgeUser, sweepPurgedUsers } from '../../src/account/purge_user';

const test = functionsTest({ projectId: 'demo-numer' });
const callDelete = test.wrap(deleteAccountCallable);
const dayMs = 24 * 3600 * 1000;

let runId = 0;
async function markedUser(name: string): Promise<string> {
  runId += 1;
  const uid = `${name}-${Date.now()}-${runId}`;
  await auth.createUser({ uid });
  await db.doc(`users/${uid}`).set({ profileName: 'Ann' });
  await db.doc(`users/${uid}/sessions/s1`).set({ seconds: 60 });
  const context = { auth: { uid, token: { auth_time: Math.floor(Date.now() / 1000) } } } as never;
  await callDelete({}, context);
  return uid;
}

const marker = (uid: string) => db.doc(`deletedUsers/${uid}`);
const hoursAgo = (hours: number) => admin.firestore.Timestamp.fromMillis(Date.now() - hours * 3600 * 1000);

async function exists(path: string) {
  return (await db.doc(path).get()).exists;
}

afterAll(() => test.cleanup());

describe('a deletion that cannot get stuck', () => {
  it('sets no expiry on a pending marker and 30 days once done', async () => {
    const uid = await markedUser('ttl');
    expect((await marker(uid).get()).get('expiresAt')).toBeUndefined();

    await purgeUser(uid);

    const expiresAt = (await marker(uid).get()).get('expiresAt') as admin.firestore.Timestamp;
    expect(expiresAt.toMillis()).toBeGreaterThan(Date.now() + 29 * dayMs);
    expect(expiresAt.toMillis()).toBeLessThanOrEqual(Date.now() + 30 * dayMs);
  });

  it('runs the purge again for a marker pending for over 2 hours', async () => {
    const stuck = await markedUser('stuck');
    const recent = await markedUser('recent');
    await marker(stuck).update({ requestedAt: hoursAgo(3), expiresAt: admin.firestore.Timestamp.now() });

    await sweepPurgedUsers();

    expect(await exists(`users/${stuck}`)).toBe(false);
    expect(await exists(`users/${stuck}/sessions/s1`)).toBe(false);
    const done = (await marker(stuck).get()).data()!;
    expect(done.status).toBe('done');
    expect(done.expiresAt.toMillis()).toBeGreaterThan(Date.now() + 29 * dayMs);
    expect((await marker(recent).get()).get('status')).toBe('pending');
    expect(await exists(`users/${recent}`)).toBe(true);
    await purgeUser(recent);
  });

  it('keeps sweeping the other markers when one purge fails, then reports the failure', async () => {
    const broken = 'u'.repeat(129);
    const stuck = await markedUser('stuck-beside');
    await marker(broken).set({ uid: broken, status: 'pending', requestedAt: hoursAgo(4) });
    await marker(stuck).update({ requestedAt: hoursAgo(3) });

    await expect(sweepPurgedUsers()).rejects.toMatchObject({ code: 'auth/invalid-uid' });

    expect((await marker(stuck).get()).get('status')).toBe('done');
    expect((await marker(broken).get()).get('status')).toBe('pending');
    await marker(broken).delete();
  });

  it('deletes invites addressed to the user in the groups it belonged to', async () => {
    const uid = await markedUser('invited');
    const group = db.collection('groups').doc(`${uid}-group`);
    await group.set({ createdBy: `${uid}-owner`, memberCount: 1 });
    await group.collection('members').doc(uid).set({ role: 'member' });
    await db.doc(`users/${uid}/groupMemberships/${group.id}`).set({ role: 'member' });
    await group.collection('invites').doc(uid).set({ invitedBy: 'someone' });
    await group.collection('invites').doc(`${uid}-other`).set({ invitedBy: 'someone' });

    await purgeUser(uid);

    expect(await exists(`${group.path}/invites/${uid}`)).toBe(false);
    expect(await exists(`${group.path}/invites/${uid}-other`)).toBe(true);
    await db.recursiveDelete(group);
  });

  it('leaves the rest for the next run once the time budget is spent', async () => {
    const uid = await markedUser('budget');
    await marker(uid).update({ requestedAt: hoursAgo(3) });

    await sweepPurgedUsers(Date.now(), -1);

    expect((await marker(uid).get()).get('status')).toBe('pending');
    await sweepPurgedUsers();
    expect((await marker(uid).get()).get('status')).toBe('done');
  });
});
