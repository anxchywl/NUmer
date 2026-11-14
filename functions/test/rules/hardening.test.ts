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

const { FieldValue, Timestamp } = firebase.firestore;
const dayMs = 24 * 3600 * 1000;

describe('firestore rules hardening', () => {
  let env: RulesTestEnvironment;

  const as = (uid: string): Db => env.authenticatedContext(uid).firestore() as unknown as Db;
  const anon = (): Db => env.unauthenticatedContext().firestore() as unknown as Db;

  beforeAll(async () => {
    env = await initializeTestEnvironment({
      projectId: 'demo-numer-hardening',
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
      const seed: [string, Record<string, unknown>][] = [
        ['groups/PUB', { name: 'Pub', description: 'd', visibility: 'public', createdBy: 'creator', memberCount: 2 }],
        ['groups/PUB/members/creator', { role: 'admin' }],
        ['groups/PUB/members/mem', { role: 'member' }],
        ['groups/PUB/aggregates/mem', { totals: { today: 60 } }],
        ['groups/PUB/stats/s', { total: 1 }],
        ['groups/PUB/leaderboard/l', { rank: 1 }],
        ['groups/PRIV', { name: 'Priv', description: 'd', visibility: 'private', createdBy: 'creator', memberCount: 2 }],
        ['groups/PRIV/members/creator', { role: 'admin' }],
        ['groups/PRIV/members/mem', { role: 'member' }],
        ['groups/PRIV/secrets/settings', { joinCode: 'OLD123' }],
        ['groupInvites/k7Qm2XpA', { groupId: 'PRIV' }],
        ['groups/PRIV/invites/someone', { invitedBy: 'creator' }],
        ['groups/OTHER', { name: 'Other', visibility: 'public', createdBy: 'outsider', memberCount: 1 }],
        ['users/mem/groupMemberships/PUB', { role: 'member' }],
        ['users/stranger/groupMemberships/PUB', { role: 'member' }],
        ['users/creator/habits/h1', { n: 'run' }],
        ['users/creator/connections/p1', { name: 'friend' }],
        ['users/creator/connectionGroups/g1', { name: 'circle' }],
        ['groupIndex/creator', { groupIds: ['PUB', 'PRIV'] }],
        ['groupIndex/mem', { groupIds: ['PUB', 'PRIV'] }],
      ];
      for (const [path, data] of seed) await db.doc(path).set(data);
    });
  });

  it('lets a member leave but not the owner, who would leave a group without one', async () => {
    await assertSucceeds(as('mem').doc('groups/PUB/members/mem').delete());
    await assertFails(as('creator').doc('groups/PUB/members/creator').delete());
  });

  describe('public group subcollections', () => {
    it('denies a signed-out read of members and aggregates', async () => {
      await assertFails(anon().doc('groups/PUB/members/mem').get());
      await assertFails(anon().collection('groups/PUB/members').get());
      await assertFails(anon().doc('groups/PUB/aggregates/mem').get());
    });

    it('still lets a signed-in user read them', async () => {
      await assertSucceeds(as('outsider').doc('groups/PUB/members/mem').get());
      await assertSucceeds(as('outsider').doc('groups/PUB/aggregates/mem').get());
    });

    it('denies the unused stats and leaderboard to members too', async () => {
      await assertFails(as('mem').doc('groups/PUB/stats/s').get());
      await assertFails(as('mem').doc('groups/PUB/leaderboard/l').get());
    });
  });

  describe('private group subcollections', () => {
    it('denies a non-admin member the join code and invites', async () => {
      await assertFails(as('mem').doc('groups/PRIV/secrets/settings').get());
      await assertFails(as('mem').doc('groups/PRIV/invites/someone').get());
      await assertSucceeds(as('creator').doc('groups/PRIV/secrets/settings').get());
    });

    it('denies every client access to invites, admins included', async () => {
      await assertFails(as('creator').doc('groups/PRIV/invites/victim').set({ invitedBy: 'creator' }));
      await assertFails(as('creator').doc('groups/PRIV/invites/someone').update({ invitedBy: 'x' }));
      await assertFails(as('creator').doc('groups/PRIV/invites/someone').get());
      await assertFails(as('someone').doc('groups/PRIV/invites/someone').get());
    });

    it('answers a search by name among public groups', async () => {
      const found = await assertSucceeds(
        as('stranger').collection('groups').where('visibility', '==', 'public').orderBy('name').startAt('P').get(),
      );
      expect(found.docs.map((doc) => doc.id)).toEqual(['PUB']);
    });

    it('denies every client access to invite links, admins included', async () => {
      const link = as('creator').doc('groupInvites/k7Qm2XpA');
      await assertFails(link.get());
      await assertFails(as('creator').collection('groupInvites').where('groupId', '==', 'PRIV').get());
      await assertFails(link.update({ groupId: 'PUB' }));
      await assertFails(link.delete());
    });

    it('denies a co-member habits, connections and connection groups', async () => {
      const db = as('mem');
      await assertFails(db.doc('users/creator/habits/h1').get());
      await assertFails(db.doc('users/creator/connections/p1').get());
      await assertFails(db.doc('users/creator/connectionGroups/g1').get());
    });
  });

  describe('member count of a private group', () => {
    const leave = (extra: Record<string, unknown>) => {
      const db = as('mem');
      const batch = db.batch();
      batch.delete(db.doc('groups/PRIV/members/mem'));
      batch.update(db.doc('groups/PRIV'), {
        memberCount: 1,
        updatedAt: FieldValue.serverTimestamp(),
        ...extra,
      });
      return batch.commit();
    };

    it('lets a leaving member change the count alone', async () => {
      await assertSucceeds(leave({}));
    });

    it('denies a leaving member opening the group or adding fields', async () => {
      await assertFails(leave({ visibility: FieldValue.delete() }));
      await assertFails(leave({ adminsEdit: true }));
      await assertFails(leave({ visibility: 'public' }));
    });
  });

  describe('group memberships', () => {
    it('lets the creator change the role of a member', async () => {
      await assertSucceeds(as('creator').doc('users/mem/groupMemberships/PUB').update({ role: 'admin' }));
    });

    it('denies the creator other fields or a user who is not a member', async () => {
      await assertFails(as('creator').doc('users/mem/groupMemberships/PUB').update({ groupId: 'OTHER' }));
      await assertFails(as('creator').doc('users/mem/groupMemberships/PUB').update({ role: 'owner' }));
      await assertFails(as('creator').doc('users/stranger/groupMemberships/PUB').update({ role: 'admin' }));
    });
  });

  describe('sessions', () => {
    const oldStart = Date.now() - 100 * dayMs;
    const ref = (db: Db, id = 's1') => db.doc(`users/self/sessions/${id}`);
    const session = (startMs: number, seconds = 3600) => ({
      uid: 'self',
      courseId: 'c1',
      startUtc: Timestamp.fromMillis(startMs),
      endUtc: Timestamp.fromMillis(startMs + seconds * 1000),
      seconds,
      kind: 'timer',
      notes: 'my notes',
      createdAt: Timestamp.fromMillis(startMs + seconds * 1000),
      deleted: false,
      updatedAt: FieldValue.serverTimestamp(),
    });
    const seedOld = async () => {
      await env.withSecurityRulesDisabled(async (context) => {
        await context.firestore().doc('users/self/sessions/old').set({
          ...session(oldStart),
          updatedAt: Timestamp.now(),
        });
      });
    };

    it('accepts a session from today', async () => {
      await assertSucceeds(ref(as('self')).set(session(Date.now() - 3600 * 1000), { merge: true }));
    });

    it('denies a start before 2024 or more than an hour ahead', async () => {
      const db = as('self');
      await assertFails(ref(db).set(session(Date.UTC(2023, 11, 31, 12)), { merge: true }));
      await assertFails(ref(db).set(session(Date.now() + 2 * 3600 * 1000), { merge: true }));
    });

    // local midnight of 2025-01-01 at UTC+5 is the evening before in UTC
    it('accepts a manual entry from the start of the first day', async () => {
      await assertSucceeds(ref(as('self'), 'manual').set({ ...session(Date.UTC(2024, 11, 31, 19)), kind: 'manual' }));
    });

    // the migration places a daily total at local noon, 07:00 UTC at UTC+5
    it('accepts a migrated daily total from the first day', async () => {
      await assertSucceeds(
        ref(as('self'), 'migrated').set({ ...session(Date.UTC(2025, 0, 1, 7)), kind: 'legacy-migrated' }),
      );
    });

    it('does not keep a tombstone start when the session comes back', async () => {
      await env.withSecurityRulesDisabled(async (context) => {
        await context.firestore().doc('users/self/sessions/future').set({
          ...session(Date.now() + 30 * dayMs),
          deleted: true,
          updatedAt: Timestamp.now(),
        });
      });
      await assertFails(ref(as('self'), 'future').update({ deleted: false, updatedAt: FieldValue.serverTimestamp() }));
    });

    it('soft-deletes a stored session that has a stray field', async () => {
      await env.withSecurityRulesDisabled(async (context) => {
        await context.firestore().doc('users/self/sessions/stray').set({
          ...session(oldStart),
          legacyField: 1,
          updatedAt: Timestamp.now(),
        });
      });
      await assertSucceeds(ref(as('self'), 'stray').update({ deleted: true, updatedAt: FieldValue.serverTimestamp() }));
    });

    it('denies a missing or non-timestamp start', async () => {
      const db = as('self');
      const { startUtc: _drop, ...rest } = session(Date.now());
      await assertFails(ref(db).set(rest));
      await assertFails(ref(db).set({ ...session(Date.now()), startUtc: Date.now() }));
    });

    it('denies more than a day of seconds', async () => {
      await assertFails(ref(as('self')).set(session(Date.now() - 3600 * 1000, 86401), { merge: true }));
    });

    it('keeps an older session editable while its start stays the same', async () => {
      await seedOld();
      await assertSucceeds(ref(as('self'), 'old').set({ ...session(oldStart), notes: 'edited' }, { merge: true }));
      await assertFails(ref(as('self'), 'old').update({ startUtc: Timestamp.fromMillis(Date.now() + 2 * dayMs) }));
    });

    it('accepts a minimal tombstone', async () => {
      await seedOld();
      await assertSucceeds(
        ref(as('self'), 'old').set({ uid: 'self', deleted: true, updatedAt: FieldValue.serverTimestamp() }),
      );
    });

    // installed versions push the whole session with deleted set, see H-04
    it('still accepts the full tombstone of an installed version', async () => {
      await seedOld();
      await assertSucceeds(
        ref(as('self'), 'old').set({ ...session(oldStart), deleted: true }, { merge: true }),
      );
    });

    // what 2.0.0 sends: a merge that removes every session field, so a stray field stays
    const strictTombstone = () => ({
      uid: 'self',
      deleted: true,
      updatedAt: FieldValue.serverTimestamp(),
      ...Object.fromEntries(
        ['courseId', 'startUtc', 'endUtc', 'seconds', 'kind', 'notes', 'createdAt'].map((key) => [key, FieldValue.delete()]),
      ),
    });

    it('accepts the stripped tombstone over a live session and leaves no notes', async () => {
      await seedOld();
      await assertSucceeds(ref(as('self'), 'old').set(strictTombstone(), { merge: true }));
      let stored: Record<string, unknown> | undefined;
      await env.withSecurityRulesDisabled(async (context) => {
        stored = (await context.firestore().doc('users/self/sessions/old').get()).data();
      });
      expect(Object.keys(stored ?? {}).sort()).toEqual(['deleted', 'uid', 'updatedAt']);
    });

    it('accepts the stripped tombstone for a session the server never had', async () => {
      await assertSucceeds(ref(as('self'), 'never').set(strictTombstone(), { merge: true }));
    });

    it('accepts the stripped tombstone over a session with a stray field', async () => {
      await env.withSecurityRulesDisabled(async (context) => {
        await context.firestore().doc('users/self/sessions/stray').set({ ...session(oldStart), legacyField: 1 });
      });
      await assertSucceeds(ref(as('self'), 'stray').set(strictTombstone(), { merge: true }));
    });

    it('denies a tombstone that carries fields a session never has', async () => {
      await seedOld();
      await assertFails(
        ref(as('self'), 'old').set({ uid: 'self', deleted: true, updatedAt: FieldValue.serverTimestamp(), extra: 'x' }),
      );
    });
  });

  describe('habit and goal tombstones', () => {
    it('lets the owner keep a deleted habit and goal as deleted', async () => {
      const db = as('creator');
      await assertSucceeds(db.doc('users/creator/habits/h1').set({ deleted: true, updatedAt: FieldValue.serverTimestamp() }, { merge: true }));
      await assertSucceeds(db.doc('users/creator/goals/c1').set({ uid: 'creator', hours: 2, deleted: true, updatedAt: FieldValue.serverTimestamp() }, { merge: true }));
    });

    it('denies a co-member the habit and goal tombstones', async () => {
      await assertFails(as('mem').doc('users/creator/habits/h1').set({ deleted: true }, { merge: true }));
      await assertFails(as('mem').doc('users/creator/goals/c1').get());
    });
  });

  describe('group create', () => {
    const create = (data: Record<string, unknown>, joinCode?: string) => {
      const db = as('newbie');
      const groupRef = db.doc('groups/NEW');
      const batch = db.batch();
      batch.set(groupRef, {
        name: 'New',
        description: 'desc',
        visibility: joinCode ? 'private' : 'public',
        createdBy: 'newbie',
        createdAt: FieldValue.serverTimestamp(),
        updatedAt: FieldValue.serverTimestamp(),
        memberCount: 1,
        ...data,
      });
      if (joinCode) batch.set(groupRef.collection('secrets').doc('settings'), { joinCode });
      batch.set(groupRef.collection('members').doc('newbie'), { role: 'admin', joinedAt: FieldValue.serverTimestamp() });
      return batch.commit();
    };

    it('accepts a valid group', async () => {
      await assertSucceeds(create({}));
    });

    it('denies a bad name, description or visibility', async () => {
      await assertFails(create({ name: '' }));
      await assertFails(create({ name: 'x'.repeat(61) }));
      await assertFails(create({ name: 42 }));
      await assertFails(create({ description: 'x'.repeat(501) }));
      await assertFails(create({ visibility: 'hidden' }));
    });

    it('requires a join code of 8 to 64 letters and digits', async () => {
      await assertSucceeds(create({}, 'ABCDEFG1'));
      await env.clearFirestore();
      await assertFails(create({}, 'ABC123'));
      await assertFails(create({}, 'ABCD-EFGH'));
      await assertFails(create({}, 'A'.repeat(65)));
    });

    it('lets an admin save an older short code unchanged but not set a new short one', async () => {
      const db = as('creator');
      await assertSucceeds(db.doc('groups/PRIV/secrets/settings').set({ joinCode: 'OLD123' }, { merge: true }));
      await assertFails(db.doc('groups/PRIV/secrets/settings').set({ joinCode: 'NEW123' }, { merge: true }));
      await assertSucceeds(db.doc('groups/PRIV/secrets/settings').set({ joinCode: 'NEWCODE12' }, { merge: true }));
    });

    it('validates a name an admin edits', async () => {
      await assertFails(as('creator').doc('groups/PUB').update({ name: '', updatedAt: FieldValue.serverTimestamp() }));
      await assertFails(
        as('creator').doc('groups/PUB').update({ visibility: 'hidden', updatedAt: FieldValue.serverTimestamp() }),
      );
    });
  });
});
