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

describe('group member rules', () => {
  let env: RulesTestEnvironment;

  const as = (uid: string): Db => env.authenticatedContext(uid).firestore() as unknown as Db;

  beforeAll(async () => {
    env = await initializeTestEnvironment({
      projectId: 'demo-numer-group-members',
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
      await db.doc('groups/G').set({
        name: 'Linear Algebra', visibility: 'public', createdBy: 'own', memberCount: 4, searchTerms: ['alg'],
      });
      for (const [uid, role] of [['own', 'admin'], ['adm', 'admin'], ['adm2', 'admin'], ['mem', 'member']]) {
        await db.doc(`groups/G/members/${uid}`).set({ role });
        await db.doc(`users/${uid}/groupMemberships/G`).set({ role });
      }
      await db.doc('users/gone/groupMemberships/G').set({ role: 'admin' });
    });
  });

  // the same writes the app makes
  const remove = (uid: string, memberId: string) => {
    const db = as(uid);
    return db.runTransaction(async (txn) => {
      const group = await txn.get(db.doc('groups/G'));
      await txn.get(db.doc(`groups/G/members/${memberId}`));
      txn.delete(db.doc(`groups/G/members/${memberId}`));
      txn.delete(db.doc(`users/${memberId}/groupMemberships/G`));
      txn.delete(db.doc(`groups/G/aggregates/${memberId}`));
      txn.update(db.doc('groups/G'), {
        memberCount: group.data()?.memberCount - 1,
        updatedAt: FieldValue.serverTimestamp(),
      });
    });
  };

  it('lets an admin remove a member but neither another admin nor the owner', async () => {
    await assertFails(remove('adm', 'adm2'));
    await assertFails(remove('adm', 'own'));
    await assertSucceeds(remove('adm', 'mem'));
  });

  it('lets the owner remove an admin', async () => {
    await assertSucceeds(remove('own', 'adm'));
  });

  it('refuses either half of the removal of an admin on its own', async () => {
    await assertFails(as('adm').doc('groups/G/members/adm2').delete());
    await assertFails(as('adm').doc('users/adm2/groupMemberships/G').delete());
  });

  it('lets an admin leave and tidy up after somebody who left', async () => {
    await assertSucceeds(as('adm').doc('groups/G/members/adm').delete());
    await assertSucceeds(as('adm2').doc('users/gone/groupMemberships/G').delete());
  });

  it('answers a search by word among public groups and keeps the words from clients', async () => {
    const found = await assertSucceeds(
      as('stranger').collection('groups')
        .where('visibility', '==', 'public').where('searchTerms', 'array-contains', 'alg').orderBy('name').get(),
    );
    expect(found.size).toBe(1);
    await assertFails(as('own').doc('groups/G').update({ searchTerms: ['other'] }));
  });

  it('accepts the group the app creates in a transaction and its second try', async () => {
    const db = as('new');
    const group = db.doc('groups/N');
    const create = (name: string) =>
      db.runTransaction(async (txn) => {
        const now = FieldValue.serverTimestamp();
        if ((await txn.get(group)).exists) {
          txn.update(group, { name, description: '', visibility: 'private', updatedAt: now });
          return;
        }
        txn.set(group, {
          name, description: '', visibility: 'private', createdBy: 'new', createdAt: now, updatedAt: now, memberCount: 1,
        });
        txn.set(db.doc('groups/N/members/new'), { role: 'admin', joinedAt: now });
        txn.set(db.doc('users/new/groupMemberships/N'), { role: 'admin', joinedAt: now });
        txn.set(db.doc('users/new'), { groupIds: FieldValue.arrayUnion('N') }, { merge: true });
      });

    await assertSucceeds(create('First'));
    await assertSucceeds(create('Second'));
    expect((await group.get()).data()).toMatchObject({ name: 'Second', memberCount: 1 });
  });
});
