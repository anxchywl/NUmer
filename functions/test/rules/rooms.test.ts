import * as fs from 'fs';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  RulesTestEnvironment,
} from '@firebase/rules-unit-testing';

describe('firestore rules room schedule', () => {
  let env: RulesTestEnvironment;

  beforeAll(async () => {
    env = await initializeTestEnvironment({
      projectId: 'demo-numer-rooms',
      firestore: { rules: fs.readFileSync('../firestore/firestore.rules', 'utf8') },
    });
    await env.withSecurityRulesDisabled(async (context) => {
      await context.firestore().doc('roomSchedule/current').set({ data: '{}' });
    });
  });

  afterAll(async () => {
    await env.cleanup();
  });

  it('is read by signed-in users only', async () => {
    await assertSucceeds(env.authenticatedContext('u').firestore().doc('roomSchedule/current').get());
    await assertFails(env.unauthenticatedContext().firestore().doc('roomSchedule/current').get());
  });

  it('is listed and written by no client', async () => {
    const db = env.authenticatedContext('u', { numer_roles: ['numer:editor'] }).firestore();
    await assertFails(db.collection('roomSchedule').get());
    await assertFails(db.doc('roomSchedule/current').set({ data: '' }));
    await assertFails(db.doc('roomSchedule/current').delete());
  });
});
