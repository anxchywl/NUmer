import * as fs from 'fs';
import firebase from 'firebase/compat/app';
import 'firebase/compat/firestore';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  RulesTestEnvironment,
} from '@firebase/rules-unit-testing';

type Db = firebase.firestore.Firestore;

const { FieldValue } = firebase.firestore;

// the word list runs in onGroupWrite, so the rules must keep accepting direct writes
describe('group name and description rules', () => {
  let env: RulesTestEnvironment;

  const as = (uid: string): Db => env.authenticatedContext(uid).firestore() as unknown as Db;

  beforeAll(async () => {
    env = await initializeTestEnvironment({
      projectId: 'demo-numer-group-text',
      firestore: { rules: fs.readFileSync('../firestore/firestore.rules', 'utf8') },
    });
  });

  afterAll(async () => {
    await env.cleanup();
  });

  beforeEach(async () => {
    await env.clearFirestore();
    await env.withSecurityRulesDisabled(async (context) => {
      const db = context.firestore();
      // as onGroupWrite leaves a group whose text it replaced
      await db.doc('groups/G').set({ name: 'Group', description: '', visibility: 'public', createdBy: 'creator', memberCount: 2 });
      await db.doc('groups/G/members/creator').set({ role: 'admin' });
      await db.doc('groups/G/members/mem').set({ role: 'member' });
    });
  });

  it('still lets an installed version create a group with a direct write', async () => {
    const db = as('creator');
    const group = db.collection('groups').doc('NEW');
    const batch = db.batch();
    batch.set(group, {
      name: 'Any name', description: 'Any text', visibility: 'public', createdBy: 'creator',
      createdAt: FieldValue.serverTimestamp(), updatedAt: FieldValue.serverTimestamp(), memberCount: 1,
    });
    batch.set(group.collection('members').doc('creator'), { role: 'admin', joinedAt: FieldValue.serverTimestamp() });

    await assertSucceeds(batch.commit());
  });

  it('lets an admin rename a group whose text was replaced', async () => {
    await assertSucceeds(
      as('creator').doc('groups/G').update({ name: 'Algorithms', description: '', updatedAt: FieldValue.serverTimestamp() }),
    );
  });

  it('denies a rename or a new description by anyone but an admin', async () => {
    for (const uid of ['mem', 'outsider']) {
      await assertFails(as(uid).doc('groups/G').update({ name: 'Taken over' }));
      await assertFails(as(uid).doc('groups/G').update({ description: 'Taken over' }));
    }
  });

  it('denies text that is not a short string, which the trigger would not check', async () => {
    const group = as('creator').doc('groups/G');

    await assertFails(group.update({ name: ['badword'] }));
    await assertFails(group.update({ description: { text: 'badword' } }));
    await assertFails(group.update({ name: 'a'.repeat(61) }));
  });

  describe('what the owner lets the others do', () => {
    const edit = (uid: string, change: object) =>
      as(uid).doc('groups/G').update({ ...change, updatedAt: FieldValue.serverTimestamp() });

    beforeEach(async () => {
      await env.withSecurityRulesDisabled(async (context) => {
        await context.firestore().doc('groups/G/members/adm').set({ role: 'admin' });
      });
    });

    it('is set by the owner alone and only as yes or no', async () => {
      await assertSucceeds(edit('creator', { adminsEdit: false, membersInvite: true, nudges: false, name: 'New' }));
      await assertFails(edit('creator', { nudges: 'no' }));
      for (const uid of ['adm', 'mem', 'outsider']) {
        await assertFails(edit(uid, { membersInvite: false }));
      }
    });

    it('keeps admins from editing but not from counting a removed member', async () => {
      await assertSucceeds(edit('adm', { name: 'By an admin' }));
      await assertSucceeds(edit('creator', { adminsEdit: false }));
      await assertFails(edit('adm', { name: 'Again' }));
      await assertFails(edit('adm', { visibility: 'private' }));
      await assertSucceeds(edit('adm', { memberCount: 1 }));
      await assertSucceeds(edit('creator', { name: 'By the owner' }));
    });
  });
});
