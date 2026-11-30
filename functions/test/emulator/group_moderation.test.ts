import functionsTest from 'firebase-functions-test';
import { searchTerms } from '../../src/groups/search_terms';
import { db } from '../../src/shared/admin';

const testEnv = functionsTest();
const previous = process.env.GROUP_BLOCKED_WORDS;
process.env.GROUP_BLOCKED_WORDS = 'badword';
// loaded after the list is set, because the trigger reads it at load time
const { onGroupWrite } = require('../../src/groups/moderation') as typeof import('../../src/groups/moderation');
const wrapped = testEnv.wrap(onGroupWrite);

const groupRef = db.collection('groups').doc('moderated');
const clean = {
  name: 'Algorithms',
  description: 'Weekly practice',
  visibility: 'public',
  memberCount: 1,
  searchTerms: searchTerms('Algorithms'),
};

type Data = Record<string, unknown>;

function snapshot(data: Data | undefined) {
  if (!data) return testEnv.firestore.makeDocumentSnapshot({}, groupRef.path);
  return testEnv.firestore.makeDocumentSnapshot(data, groupRef.path);
}

// stores what a client wrote and runs the trigger for that write
async function write(after: Data, before?: Data, timestamp = new Date().toISOString()) {
  await groupRef.set(after);
  await wrapped(testEnv.makeChange(snapshot(before), snapshot(after)), {
    params: { groupId: groupRef.id },
    timestamp,
  });
  return (await groupRef.get()).data()!;
}

describe('onGroupWrite', () => {
  beforeEach(async () => {
    await groupRef.delete();
  });

  afterAll(() => {
    process.env.GROUP_BLOCKED_WORDS = previous;
    testEnv.cleanup();
  });

  describe('a private group that becomes public', () => {
    const hidden = { ...clean, visibility: 'private' };
    const invite = (token: string) => db.collection('groupInvites').doc(token);
    const code = groupRef.collection('secrets').doc('settings');
    const later = () => new Date(Date.now() + 60_000).toISOString();
    const link = (expiresAt: Date | null) => ({ groupId: groupRef.id, lifetimeDays: 7, wasPublic: false, expiresAt });

    it('makes its link a public one and drops the ended link and the code', async () => {
      await invite('openLnk2').set(link(new Date(Date.now() + 3600_000)));
      await invite('pastLnk2').set(link(new Date(Date.now() - 3600_000)));
      await code.set({ joinCode: 'CALC2026' });

      await write(clean, hidden, later());

      expect((await invite('openLnk2').get()).data()).toMatchObject({
        wasPublic: true,
        lifetimeDays: 0,
        expiresAt: null,
      });
      expect((await invite('pastLnk2').get()).exists).toBe(false);
      expect((await code.get()).data()?.joinCode).toBeUndefined();
    });

    it('leaves a link and a code made after a late event alone', async () => {
      await invite('newLnk22').set(link(null));
      await code.set({ joinCode: 'NEW12026' });

      await write(hidden, hidden);
      await wrapped(testEnv.makeChange(snapshot(hidden), snapshot(clean)), {
        params: { groupId: groupRef.id },
        timestamp: new Date(Date.now() - 60_000).toISOString(),
      });

      expect((await invite('newLnk22').get()).data()?.wasPublic).toBe(false);
      expect((await code.get()).data()?.joinCode).toBe('NEW12026');
    });
  });

  it('leaves a clean group unchanged', async () => {
    await expect(write(clean)).resolves.toEqual(clean);
  });

  it('gives a new or renamed group the words it is found by, whatever version wrote it', async () => {
    const { searchTerms: _, ...old } = clean;
    expect((await write(old)).searchTerms).toEqual(searchTerms('Algorithms'));

    const renamed = await write({ ...clean, name: 'Linear Algebra' }, clean);
    expect(renamed.searchTerms).toEqual(searchTerms('Linear Algebra'));
    expect(renamed.updatedAt).toBeUndefined();
  });

  it('finds public groups by the start of any word', async () => {
    await write({ ...clean, name: 'Linear Algebra' }, clean);
    const find = async (term: string) =>
      (
        await db
          .collection('groups')
          .where('visibility', '==', 'public')
          .where('searchTerms', 'array-contains', term)
          .orderBy('name')
          .get()
      ).size;

    expect(await find('alg')).toBe(1);
    expect(await find('linear alg')).toBe(1);
    expect(await find('gebra')).toBe(0);
  });

  it('replaces a blocked name and clears a blocked description on create', async () => {
    const stored = await write({ ...clean, name: 'The Badword club', description: 'all badword' });

    expect(stored).toMatchObject({ name: 'Group', description: '', visibility: 'public', memberCount: 1 });
    expect(stored.updatedAt).toBeDefined();
  });

  it('restores the earlier name and description after an edit', async () => {
    const stored = await write({ ...clean, name: 'badword', description: 'BADWORD' }, clean);

    expect(stored).toMatchObject({ name: 'Algorithms', description: 'Weekly practice' });
  });

  it('changes only the blocked field', async () => {
    const stored = await write({ ...clean, name: 'New name', description: 'badword' }, clean);

    expect(stored).toMatchObject({ name: 'New name', description: 'Weekly practice' });
  });

  it('cleans a group that was stored before the list was set on its next write', async () => {
    const old = { ...clean, name: 'badword' };

    const stored = await write({ ...old, memberCount: 2 }, old);

    expect(stored).toMatchObject({ name: 'Group', memberCount: 2 });
  });

  it('keeps a newer clean name when the event arrives late', async () => {
    await groupRef.set(clean);

    await wrapped(testEnv.makeChange(snapshot(undefined), snapshot({ ...clean, name: 'badword' })), {
      params: { groupId: groupRef.id },
      timestamp: new Date().toISOString(),
    });

    expect((await groupRef.get()).data()).toEqual(clean);
  });

  it('does not create a group that was deleted meanwhile', async () => {
    await wrapped(testEnv.makeChange(snapshot(undefined), snapshot({ ...clean, name: 'badword' })), {
      params: { groupId: groupRef.id },
      timestamp: new Date().toISOString(),
    });

    expect((await groupRef.get()).exists).toBe(false);
  });

  it('drops a stale event', async () => {
    const stored = await write({ ...clean, name: 'badword' }, undefined, new Date(Date.now() - 2 * 3600 * 1000).toISOString());

    expect(stored.name).toBe('badword');
  });
});
