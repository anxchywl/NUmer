import * as fs from 'fs';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  RulesTestEnvironment,
} from '@firebase/rules-unit-testing';

describe.each(['roomSchedule', 'classSchedule'])('firestore rules %s', (name) => {
  let env: RulesTestEnvironment;

  beforeAll(async () => {
    env = await initializeTestEnvironment({
      projectId: `demo-numer-${name.toLowerCase()}`,
      firestore: { rules: fs.readFileSync('../firestore/firestore.rules', 'utf8') },
    });
    await env.withSecurityRulesDisabled(async (context) => {
      await context.firestore().doc(`${name}/current`).set({ data: '{}' });
    });
  });

  afterAll(async () => {
    await env.cleanup();
  });

  it('is read by signed-in users only', async () => {
    await assertSucceeds(env.authenticatedContext('u').firestore().doc(`${name}/current`).get());
    await assertFails(env.unauthenticatedContext().firestore().doc(`${name}/current`).get());
  });

  it('is listed and written by no client', async () => {
    const db = env.authenticatedContext('u', { numer_roles: ['numer:editor'] }).firestore();
    await assertFails(db.collection(name).get());
    await assertFails(db.doc(`${name}/current`).set({ data: '' }));
    await assertFails(db.doc(`${name}/current`).delete());
  });
});
