import * as admin from 'firebase-admin';

const reminder = require('../../scripts/send_update_reminder');
const emailIndex = require('../../scripts/delete_email_index');
const stripSessions = require('../../scripts/strip_deleted_sessions');

const projectId = 'demo-numer-scripts';
// its own project, so the counts see only what this suite seeds
const app = admin.initializeApp({ projectId }, 'owner-scripts');
const db = app.firestore();

interface Message {
  tokens: string[];
  notification: { title: string; body: string };
}

class FakeMessaging {
  readonly sent: Message[] = [];

  // errors maps a token to the code its send fails with, a thrown token fails the whole call
  constructor(
    private readonly errors: Record<string, string> = {},
    private readonly thrown?: string,
  ) {}

  async sendEachForMulticast(message: Message) {
    if (this.thrown !== undefined && message.tokens.includes(this.thrown)) {
      throw Object.assign(new Error('send failed'), { code: 'messaging/internal-error' });
    }
    this.sent.push(message);
    return {
      responses: message.tokens.map((token) => {
        const code = this.errors[token];
        return code === undefined ? { success: true } : { success: false, error: { code } };
      }),
    };
  }

  get tokens() {
    return this.sent.flatMap((message) => message.tokens).sort();
  }
}

async function seedUser(uid: string, data: Record<string, unknown>, tokens: string[]) {
  const user = db.collection('users').doc(uid);
  await user.set(data);
  for (const token of tokens) {
    await user.collection('fcmTokens').doc(token).set({ token });
  }
}

const marker = async (uid: string) => (await db.doc(`users/${uid}`).get()).get('updateReminderBuild');
const storedTokens = async (uid: string) =>
  (await db.collection(`users/${uid}/fcmTokens`).get()).docs.map((doc) => doc.id).sort();
async function seedMany(prefix: string, count: number, appBuild: number) {
  const writer = db.bulkWriter();
  for (let i = 0; i < count; i += 1) {
    const uid = `${prefix}${String(i).padStart(3, '0')}`;
    writer.set(db.doc(`users/${uid}`), { appBuild });
    writer.set(db.doc(`users/${uid}/fcmTokens/token-${uid}`), { token: `token-${uid}` });
  }
  await writer.close();
}
const remaining = async () => (await db.collection('email_index').get()).size;

const previousProject = process.env.GCLOUD_PROJECT;
let log: jest.SpyInstance;
let errorLog: jest.SpyInstance;
const printed = () => log.mock.calls.map((call) => call.join(' ')).join('\n');

beforeEach(async () => {
  process.env.GCLOUD_PROJECT = projectId;
  log = jest.spyOn(console, 'log').mockImplementation(() => {});
  errorLog = jest.spyOn(console, 'error').mockImplementation(() => {});
  for (const name of ['users', 'deletedUsers', 'email_index']) {
    await db.recursiveDelete(db.collection(name));
  }
});

afterEach(() => {
  log.mockRestore();
  errorLog.mockRestore();
});

afterAll(async () => {
  process.env.GCLOUD_PROJECT = previousProject;
  await app.delete();
});

describe('send_update_reminder', () => {
  const run = (messaging: FakeMessaging, ...flags: string[]) =>
    reminder.main(['--min-build', '40', ...flags], { db, messaging });

  beforeEach(async () => {
    await seedUser('old', { appBuild: 10, language: 'ru' }, ['token-old']);
    await seedUser('current', { appBuild: 50 }, ['token-current']);
    await seedUser('unrecorded', {}, ['token-unrecorded']);
  });

  it.each([[[]], [['--dry-run']]])('sends and writes nothing with %j', async (flags) => {
    const messaging = new FakeMessaging();

    await run(messaging, ...flags);

    expect(messaging.sent).toHaveLength(0);
    expect(await marker('old')).toBeUndefined();
    expect(printed()).toContain(`project=${projectId}`);
    expect(printed()).toContain('would remind users=2 tokens=2');
  });

  it('reminds outdated users once, in their language', async () => {
    const messaging = new FakeMessaging();

    await run(messaging, '--apply');
    await run(messaging, '--apply');

    expect(messaging.tokens).toEqual(['token-old', 'token-unrecorded']);
    const russian = messaging.sent.find((message) => message.tokens.includes('token-old'));
    expect(russian?.notification.title).toBe('Обновите NUmer');
    expect(await marker('old')).toBe(40);
    expect(await marker('current')).toBeUndefined();
  });

  it('retries a user whose push failed', async () => {
    const failing = new FakeMessaging({ 'token-old': 'messaging/internal-error' });
    const counts = await run(failing, '--apply');
    const retry = new FakeMessaging();
    await run(retry, '--apply');

    expect(counts.failed).toBe(1);
    expect(retry.tokens).toEqual(['token-old']);
    expect(await storedTokens('old')).toEqual(['token-old']);
  });

  it('continues past a user whose send throws', async () => {
    const failing = new FakeMessaging({}, 'token-old');
    const counts = await run(failing, '--apply');
    const retry = new FakeMessaging();
    await run(retry, '--apply');

    expect(counts).toMatchObject({ users: 1, failed: 1 });
    expect(failing.tokens).toEqual(['token-unrecorded']);
    expect(retry.tokens).toEqual(['token-old']);
  });

  it.each(['messaging/registration-token-not-registered', 'messaging/invalid-registration-token'])(
    'deletes a token rejected with %s and does not count its owner as failed',
    async (code) => {
      const counts = await run(new FakeMessaging({ 'token-old': code }), '--apply');

      expect(counts).toMatchObject({ users: 1, withoutToken: 1, failed: 0 });
      expect(await storedTokens('old')).toEqual([]);
      expect(await marker('old')).toBeUndefined();
    },
  );

  it('deletes a dead token and still reminds through a live one', async () => {
    await db.doc('users/old/fcmTokens/token-dead').set({ token: 'token-dead' });
    const messaging = new FakeMessaging({ 'token-dead': 'messaging/registration-token-not-registered' });

    const counts = await run(messaging, '--apply');

    expect(counts).toMatchObject({ users: 2, withoutToken: 0, failed: 0 });
    expect(await storedTokens('old')).toEqual(['token-old']);
    expect(await marker('old')).toBe(40);
  });

  it('writes in kazakh', async () => {
    await seedUser('kazakh', { appBuild: 10, locale: 'kk_KZ' }, ['token-kazakh']);
    const messaging = new FakeMessaging();

    await run(messaging, '--apply');

    const sent = messaging.sent.find((message) => message.tokens.includes('token-kazakh'));
    expect(sent?.notification.title).toBe('NUmer қолданбасын жаңартыңыз');
  });

  it('leaves out a device an up to date account uses', async () => {
    await seedUser('second', { appBuild: 10 }, ['token-current']);
    const messaging = new FakeMessaging();

    const counts = await run(messaging, '--apply');

    expect(messaging.tokens).toEqual(['token-old', 'token-unrecorded']);
    expect(counts).toMatchObject({ users: 2, withoutToken: 1 });
  });

  it('reads past the first page of users', async () => {
    // more than one page of each kind, the last current user shares a device with an outdated one
    await seedMany('new', 201, 40);
    await seedMany('stale', 201, 10);
    await db.doc('users/old/fcmTokens/token-new200').set({ token: 'token-new200' });
    const messaging = new FakeMessaging();

    const counts = await run(messaging, '--apply');

    expect(counts).toMatchObject({ users: 203, tokens: 203, failed: 0 });
    expect(messaging.tokens).toContain('token-stale200');
    expect(messaging.tokens).not.toContain('token-new200');
  });

  it('refuses to apply from an emulator run', async () => {
    await expect(reminder.main(['--min-build', '40', '--apply'], { db })).rejects.toThrow('emulator');
    expect(await marker('old')).toBeUndefined();
  });

  it('pushes a shared device once and does not repeat it', async () => {
    await seedUser('second', { appBuild: 10 }, ['token-old']);
    const messaging = new FakeMessaging();

    await run(messaging, '--apply');
    await run(messaging, '--apply');

    expect(messaging.tokens).toEqual(['token-old', 'token-unrecorded']);
    expect(await marker('second')).toBe(40);
  });

  it('skips an account being deleted', async () => {
    await db.doc('deletedUsers/old').set({ status: 'pending' });
    const messaging = new FakeMessaging();

    await run(messaging, '--apply');

    expect(messaging.tokens).toEqual(['token-unrecorded']);
  });

  it('refuses to run without a project, a build or one mode', async () => {
    const messaging = new FakeMessaging();
    await expect(reminder.main(['--apply'], { db, messaging })).rejects.toThrow('Usage');
    await expect(run(messaging, '--apply', '--dry-run')).rejects.toThrow('Usage');
    delete process.env.GCLOUD_PROJECT;
    await expect(run(messaging, '--apply')).rejects.toThrow('GCLOUD_PROJECT');
    expect(messaging.sent).toHaveLength(0);
  });
});

describe('delete_email_index', () => {
  // more than one batch
  const seeded = 401;

  beforeEach(async () => {
    const writer = db.bulkWriter();
    for (let i = 0; i < seeded; i += 1) {
      writer.set(db.doc(`email_index/user${i}@example.test`), { uid: `user${i}` });
    }
    await writer.close();
  });

  it.each([[[]], [['--dry-run']]])('only counts with %j', async (flags) => {
    expect(await emailIndex.main(flags, { db })).toBe(seeded);

    expect(await remaining()).toBe(seeded);
    expect(printed()).toContain(`would delete documents=${seeded}`);
    expect(printed()).not.toContain('@');
  });

  it('deletes every document and finds nothing the second time', async () => {
    expect(await emailIndex.main(['--apply'], { db })).toBe(seeded);
    expect(await emailIndex.main(['--apply'], { db })).toBe(0);

    expect(await remaining()).toBe(0);
  });

  it('refuses to run without a project', async () => {
    delete process.env.GCLOUD_PROJECT;
    await expect(emailIndex.main(['--apply'], { db })).rejects.toThrow('GCLOUD_PROJECT');
    expect(await remaining()).toBe(seeded);
  });
});

describe('strip_deleted_sessions', () => {
  // more than one page for one user
  const manyTombstones = 301;
  const full = {
    courseId: 'c1',
    startUtc: 1,
    endUtc: 2,
    seconds: 60,
    kind: 'timer',
    notes: 'private',
    createdAt: 1,
  };
  const session = async (path: string) => (await db.doc(path).get()).data();

  beforeEach(async () => {
    const writer = db.bulkWriter();
    writer.set(db.doc('users/u1'), { appBuild: 40 });
    writer.set(db.doc('users/u1/sessions/dead'), { ...full, uid: 'u1', deleted: true, updatedAt: 5, legacyField: 1 });
    writer.set(db.doc('users/u1/sessions/stripped'), { uid: 'u1', deleted: true, updatedAt: 5 });
    writer.set(db.doc('users/u1/sessions/partial'), { uid: 'u1', deleted: true, kind: 'timer' });
    writer.set(db.doc('users/u1/sessions/live'), { ...full, uid: 'u1', deleted: false });
    // no user document, only the subcollection
    writer.set(db.doc('users/ghost/sessions/dead'), { ...full, uid: 'ghost', deleted: true });
    for (let i = 0; i < manyTombstones; i += 1) {
      writer.set(db.doc(`users/many/sessions/s${i}`), { ...full, uid: 'many', deleted: true });
    }
    await writer.close();
  });

  it.each([[[]], [['--dry-run']]])('only counts with %j', async (flags) => {
    const totals = await stripSessions.main(flags, { db });

    expect(totals).toEqual({ users: 3, tombstones: manyTombstones + 4, stripped: manyTombstones + 3 });
    expect((await session('users/u1/sessions/dead'))?.notes).toBe('private');
    expect(printed()).toContain(`project=${projectId}`);
    expect(printed()).toContain(`would strip=${manyTombstones + 3}`);
    expect(printed()).not.toContain('private');
  });

  it('strips every tombstone once and leaves live sessions', async () => {
    expect((await stripSessions.main(['--apply'], { db })).stripped).toBe(manyTombstones + 3);
    expect(await session('users/u1/sessions/partial')).toEqual({ uid: 'u1', deleted: true });
    expect((await stripSessions.main(['--apply'], { db })).stripped).toBe(0);

    // the same fields the app drops, a stray one stays
    expect(await session('users/u1/sessions/dead')).toEqual({ uid: 'u1', deleted: true, updatedAt: 5, legacyField: 1 });
    expect(await session('users/ghost/sessions/dead')).toEqual({ uid: 'ghost', deleted: true });
    expect(await session(`users/many/sessions/s${manyTombstones - 1}`)).toEqual({ uid: 'many', deleted: true });
    expect(await session('users/u1/sessions/live')).toEqual({ ...full, uid: 'u1', deleted: false });
  });

  it('refuses to run without a project or with both modes', async () => {
    await expect(stripSessions.main(['--apply', '--dry-run'], { db })).rejects.toThrow('Usage');
    delete process.env.GCLOUD_PROJECT;
    await expect(stripSessions.main(['--apply'], { db })).rejects.toThrow('GCLOUD_PROJECT');
    expect((await session('users/u1/sessions/dead'))?.notes).toBe('private');
  });
});
