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

const BREAKDOWN = 'users/owner/aggregates/courseBreakdown';

describe('course breakdown rules', () => {
  let env: RulesTestEnvironment;

  const as = (uid: string): Db => env.authenticatedContext(uid).firestore() as unknown as Db;
  const anon = (): Db => env.unauthenticatedContext().firestore() as unknown as Db;

  beforeAll(async () => {
    env = await initializeTestEnvironment({
      projectId: 'demo-numer-course-breakdown',
      firestore: { rules: fs.readFileSync('../firestore/firestore.rules', 'utf8') },
    });
    await env.withSecurityRulesDisabled(async (context) => {
      const db = context.firestore();
      const seed: [string, Record<string, unknown>][] = [
        ['groups/PUB', { name: 'Pub', visibility: 'public', createdBy: 'owner', memberCount: 2 }],
        ['groups/PUB/members/owner', { role: 'admin' }],
        ['groups/PUB/members/peer', { role: 'member' }],
        ['groups/PUB/aggregates/owner', { totals: { today: 60 } }],
        ['groups/OTHER', { name: 'Other', visibility: 'public', createdBy: 'outsider', memberCount: 1 }],
        ['groupIndex/owner', { groupIds: ['PUB'] }],
        ['groupIndex/peer', { groupIds: ['PUB'] }],
        ['groupIndex/outsider', { groupIds: ['OTHER'] }],
        ['users/owner', { profileName: 'Owner' }],
        [BREAKDOWN, { courses: [{ id: 'c1', name: 'secret course', colorValue: 1 }], courseDaily: [] }],
      ];
      for (const [path, data] of seed) await db.doc(path).set(data);
    });
  });

  afterAll(async () => {
    await env.cleanup();
  });

  it('lets the owner and a co-member read it', async () => {
    await assertSucceeds(as('owner').doc(BREAKDOWN).get());
    await assertSucceeds(as('peer').doc(BREAKDOWN).get());
  });

  it('denies a signed-in non-member and an unauthenticated client', async () => {
    await assertFails(as('outsider').doc(BREAKDOWN).get());
    await assertFails(anon().doc(BREAKDOWN).get());
  });

  it('denies every client write, including the owner', async () => {
    await assertFails(as('owner').doc(BREAKDOWN).set({ courses: [] }));
    await assertFails(as('peer').doc(BREAKDOWN).set({ courses: [] }));
  });

  // any signed-in user reads a public group aggregate, which is why course names never go into it
  it('lets a signed-in non-member read the public group aggregate but not a signed-out client', async () => {
    await assertSucceeds(as('outsider').doc('groups/PUB/aggregates/owner').get());
    await assertFails(anon().doc('groups/PUB/aggregates/owner').get());
  });
});
