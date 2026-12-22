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

describe('firestore rules class plans', () => {
  let env: RulesTestEnvironment;

  const as = (uid: string): Db => env.authenticatedContext(uid).firestore() as unknown as Db;
  const anon = (): Db => env.unauthenticatedContext().firestore() as unknown as Db;
  const own = 'users/owner/classPlans';
  const path = `${own}/826`;

  beforeAll(async () => {
    env = await initializeTestEnvironment({
      projectId: 'demo-numer-class-plans',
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
      await db.doc('groupIndex/owner').set({ groupIds: ['G'] });
      await db.doc('groupIndex/peer').set({ groupIds: ['G'] });
      await db.doc('users/owner/courses/c1').set({ name: 'course' });
      await db.doc(path).set({ picks: [], deleted: false });
    });
  });

  it('lets the owner read and write them', async () => {
    const db = as('owner');
    await assertSucceeds(db.collection(own).get());
    await assertSucceeds(db.doc(path).get());
    await assertSucceeds(db.doc(path).set({ deleted: true }, { merge: true }));
    await assertSucceeds(db.doc(path).delete());
  });

  it('allows suffixed variants only for the owner', async () => {
    const variant = `${path}~2`;
    const db = as('owner');
    await assertSucceeds(db.doc(variant).set({ picks: '[]', deleted: false }));
    await assertSucceeds(db.doc(variant).get());
    await assertSucceeds(db.doc(variant).update({ deleted: true }));
    await assertFails(as('peer').doc(variant).get());
    await assertFails(as('peer').doc(variant).update({ deleted: false }));
  });

  it('denies a group peer who can read the courses', async () => {
    const db = as('peer');
    await assertSucceeds(db.doc('users/owner/courses/c1').get());
    await assertFails(db.collection(own).get());
    await assertFails(db.doc(path).get());
    await assertFails(db.doc(path).set({ picks: [] }));
    await assertFails(db.doc(path).delete());
  });

  it('denies a signed-out client', async () => {
    await assertFails(anon().doc(path).get());
    await assertFails(anon().doc(path).set({ picks: [] }));
  });
});
